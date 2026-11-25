import 'dart:math' as math;
import 'dart:typed_data';

import '../../../domain/models/enums.dart';

/// 一次合成产物：4 通道循环 WAV + 两种铃音 WAV。
///
/// 全部为 16-bit 单声道 44.1kHz PCM（附带 RIFF 头），可直接交给
/// `flutter_soloud` 的 `loadMem`。
class AmbientPcmBundle {
  const AmbientPcmBundle({
    required this.loops,
    required this.completionChime,
    required this.milestoneChime,
  });

  final Map<AmbientSoundChannel, Uint8List> loops;
  final Uint8List completionChime;
  final Uint8List milestoneChime;
}

/// 离线 PCM 合成器（Web `utils/ambientAudio.ts` 的 Dart 直译）。
///
/// 与 Web 的差异仅在实现位置：Web 用 Web Audio 实时滤波 + LFO，
/// 移动端把同样的噪声 / 滤波 / LFO 预烘焙进 4 秒循环缓冲，再交给
/// SoLoud 循环播放（见附录 A Phase 8 条）。
class AmbientAudioSynth {
  const AmbientAudioSynth({
    this.sampleRate = 44100,
    this.loopSeconds = 4,
    this.loopCrossfadeSeconds = 0.06,
    this.seed = 20261123,
  });

  /// 与 SoLoud 初始化的采样率保持一致。
  final int sampleRate;

  /// 循环长度（Web 为 4 秒）。
  final double loopSeconds;

  /// 循环接缝交叉淡化长度，避免 PCM 边界爆音。
  final double loopCrossfadeSeconds;

  /// 固定随机种子，保证每次启动与测试结果一致。
  final int seed;

  /// 通道相对增益（对齐 Web 的噪声源幅度，再统一归一化）。
  static const double _brownNoiseScale = 3.2;
  static const double _whiteNoiseScale = 0.45;

  /// 主输出归一化峰值，留出余量给四通道叠加。
  static const double _normalizedPeak = 0.9;

  AmbientPcmBundle build() {
    final int fade = (loopCrossfadeSeconds * sampleRate).round();
    final int frames = (loopSeconds * sampleRate).round();

    final Map<AmbientSoundChannel, Float64List> raw =
        <AmbientSoundChannel, Float64List>{
          AmbientSoundChannel.wind: _renderWind(frames + fade),
          AmbientSoundChannel.stream: _renderStream(frames + fade),
          AmbientSoundChannel.campfire: _renderCampfire(frames + fade),
          AmbientSoundChannel.rain: _renderRain(frames + fade),
        };

    double peak = 0;
    for (final Float64List samples in raw.values) {
      for (final double sample in samples) {
        peak = math.max(peak, sample.abs());
      }
    }
    final double scale = peak <= 0 ? 1 : _normalizedPeak / peak;

    final Map<AmbientSoundChannel, Uint8List> loops =
        <AmbientSoundChannel, Uint8List>{};
    for (final MapEntry<AmbientSoundChannel, Float64List> entry
        in raw.entries) {
      final Float64List looped = _crossfadeLoop(entry.value, frames, fade);
      loops[entry.key] = encodeWavPcm16(
        _applyGain(looped, scale),
        sampleRate: sampleRate,
      );
    }

    return AmbientPcmBundle(
      loops: loops,
      completionChime: encodeWavPcm16(
        _renderCompletionChime(),
        sampleRate: sampleRate,
      ),
      milestoneChime: encodeWavPcm16(
        _renderMilestoneChime(),
        sampleRate: sampleRate,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4 通道噪声
  // ---------------------------------------------------------------------------

  Float64List _renderWind(int frames) {
    final math.Random random = math.Random(seed + 1);
    final _BrownNoise noise = _BrownNoise(random);
    final _Biquad filter = _Biquad.bandPass(
      frequency: 340,
      q: 1.4,
      sampleRate: sampleRate,
    );
    final Float64List out = Float64List(frames);
    const double lfoRate = 0.11;
    const double lfoDepth = 180;
    const int controlInterval = 32;
    for (int i = 0; i < frames; i += 1) {
      if (i % controlInterval == 0) {
        final double lfo = math.sin(2 * math.pi * lfoRate * i / sampleRate);
        filter.updateBandPass(340 + lfoDepth * lfo, 1.4, sampleRate);
      }
      out[i] = filter.process(noise.next(_brownNoiseScale));
    }
    return out;
  }

  Float64List _renderStream(int frames) {
    final math.Random random = math.Random(seed + 2);
    final _BrownNoise noise = _BrownNoise(random);
    final _Biquad highPass = _Biquad.highPass(
      frequency: 500,
      q: 1 / math.sqrt2,
      sampleRate: sampleRate,
    );
    final _Biquad lowPass = _Biquad.lowPass(
      frequency: 2400,
      q: 1 / math.sqrt2,
      sampleRate: sampleRate,
    );
    final Float64List out = Float64List(frames);
    const double lfoRate = 0.35;
    const double lfoDepth = 350;
    const int controlInterval = 32;
    for (int i = 0; i < frames; i += 1) {
      if (i % controlInterval == 0) {
        final double lfo = math.sin(2 * math.pi * lfoRate * i / sampleRate);
        lowPass.updateLowPass(
          2400 + lfoDepth * lfo,
          1 / math.sqrt2,
          sampleRate,
        );
      }
      final double hp = highPass.process(noise.next(_brownNoiseScale));
      out[i] = lowPass.process(hp);
    }
    return out;
  }

  Float64List _renderCampfire(int frames) {
    final math.Random random = math.Random(seed + 3);
    final _BrownNoise noise = _BrownNoise(random);
    final _Biquad lowPass = _Biquad.lowPass(
      frequency: 260,
      q: 1 / math.sqrt2,
      sampleRate: sampleRate,
    );
    final Float64List out = Float64List(frames);
    for (int i = 0; i < frames; i += 1) {
      out[i] = lowPass.process(noise.next(_brownNoiseScale));
    }
    _addCrackles(out, random);
    return out;
  }

  /// Web 每 380ms 掷骰（45% 概率跳过），爆裂音为 35ms 指数衰减的三角波。
  void _addCrackles(Float64List out, math.Random random) {
    final int step = (0.38 * sampleRate).round();
    final int burst = (0.035 * sampleRate).round();
    for (int start = 0; start < out.length; start += step) {
      if (random.nextDouble() > 0.45) continue;
      final double frequency = 900 + random.nextDouble() * 1400;
      const double peak = 0.12;
      for (int j = 0; j < burst; j += 1) {
        final int index = start + j;
        if (index >= out.length) break;
        final double t = j / sampleRate;
        final double envelope = math.exp(
          math.log(0.001 / peak) * (t / (burst / sampleRate)),
        );
        final double phase = 2 * math.pi * frequency * t;
        final double tri = 2 / math.pi * math.asin(math.sin(phase));
        out[index] += peak * envelope * tri;
      }
    }
  }

  Float64List _renderRain(int frames) {
    final math.Random random = math.Random(seed + 4);
    final _Biquad highPass = _Biquad.highPass(
      frequency: 950,
      q: 1 / math.sqrt2,
      sampleRate: sampleRate,
    );
    final _Biquad lowPass = _Biquad.lowPass(
      frequency: 4200,
      q: 1 / math.sqrt2,
      sampleRate: sampleRate,
    );
    final Float64List out = Float64List(frames);
    for (int i = 0; i < frames; i += 1) {
      final double white = (random.nextDouble() * 2 - 1) * _whiteNoiseScale;
      out[i] = lowPass.process(highPass.process(white));
    }
    return out;
  }

  /// 循环尾部 raw[N..N+F) 与开头 raw[0..F) 交叉淡化：
  /// 循环结束的 raw[N-1] 与起始的 raw[N] 自然连续。
  Float64List _crossfadeLoop(Float64List raw, int frames, int fade) {
    final Float64List out = Float64List(frames);
    for (int i = 0; i < frames; i += 1) {
      out[i] = raw[i];
    }
    if (fade <= 0 || fade >= frames) return out;
    for (int i = 0; i < fade; i += 1) {
      final double t = i / fade;
      out[i] = raw[i] * t + raw[frames + i] * (1 - t);
    }
    return out;
  }

  Float64List _applyGain(Float64List samples, double gain) {
    final Float64List out = Float64List(samples.length);
    for (int i = 0; i < samples.length; i += 1) {
      out[i] = samples[i] * gain;
    }
    return out;
  }

  // ---------------------------------------------------------------------------
  // 铃音
  // ---------------------------------------------------------------------------

  /// 结算铃：sine 528 / 792 / 1056，间隔 0.14s（Web `playCompletionChime`）。
  Float64List _renderCompletionChime() {
    const List<double> frequencies = <double>[528, 792, 1056];
    return _renderChime(
      frequencies: frequencies,
      spacingSeconds: 0.14,
      peakForIndex: (int index) => 0.14 / (index + 1),
      attackSeconds: 0.04,
      decaySeconds: 2.1,
      totalSeconds: 2.35,
      triangle: false,
    );
  }

  /// 里程碑铃：triangle 660 / 880，间隔 0.09s（Web `playMilestoneChime`）。
  Float64List _renderMilestoneChime() => _renderChime(
    frequencies: const <double>[660, 880],
    spacingSeconds: 0.09,
    peakForIndex: (int index) => 0.09,
    attackSeconds: 0.02,
    decaySeconds: 0.9,
    totalSeconds: 1.05,
    triangle: true,
  );

  Float64List _renderChime({
    required List<double> frequencies,
    required double spacingSeconds,
    required double Function(int index) peakForIndex,
    required double attackSeconds,
    required double decaySeconds,
    required double totalSeconds,
    required bool triangle,
  }) {
    final int frames = (totalSeconds * sampleRate).ceil();
    final Float64List out = Float64List(frames);
    for (int index = 0; index < frequencies.length; index += 1) {
      final int start = (spacingSeconds * index * sampleRate).round();
      final int startLength = (attackSeconds * sampleRate).round();
      final int releaseLength = (decaySeconds * sampleRate).round();
      final double peak = peakForIndex(index);
      for (int j = 0; j < startLength + releaseLength; j += 1) {
        final int position = start + j;
        if (position >= frames) break;
        final double t = j / sampleRate;
        final double envelope;
        if (j < startLength) {
          envelope = peak * (j / startLength);
        } else {
          final double releaseT = (j - startLength) / sampleRate;
          envelope = math.max(
            0,
            peak *
                math.exp(math.log(0.0005 / peak) * (releaseT / decaySeconds)),
          );
        }
        final double phase = 2 * math.pi * frequencies[index] * t;
        final double wave = triangle
            ? 2 / math.pi * math.asin(math.sin(phase))
            : math.sin(phase);
        out[position] += envelope * wave;
      }
    }
    // 末尾 10ms 线性淡出，避免硬切。
    final int tail = (0.01 * sampleRate).round();
    for (int i = 0; i < tail && i < frames; i += 1) {
      out[frames - 1 - i] *= i / tail;
    }
    return out;
  }
}

/// 16-bit PCM 单声道 WAV 编码（RIFF/WAVE/fmt/data）。
Uint8List encodeWavPcm16(Float64List samples, {required int sampleRate}) {
  const int headerSize = 44;
  final int dataSize = samples.length * 2;
  final ByteData header = ByteData(headerSize)
    ..setUint32(0, 0x52494646, Endian.big) // RIFF
    ..setUint32(4, 36 + dataSize, Endian.little)
    ..setUint32(8, 0x57415645, Endian.big) // WAVE
    ..setUint32(12, 0x666d7420, Endian.big) // "fmt "
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // mono
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, sampleRate * 2, Endian.little) // byte rate
    ..setUint16(32, 2, Endian.little) // block align
    ..setUint16(34, 16, Endian.little) // bits
    ..setUint32(36, 0x64617461, Endian.big) // data
    ..setUint32(40, dataSize, Endian.little);

  final Uint8List bytes = Uint8List(headerSize + dataSize);
  bytes.setRange(0, headerSize, header.buffer.asUint8List());
  final ByteData data = ByteData.sublistView(bytes, headerSize);
  for (int i = 0; i < samples.length; i += 1) {
    final double value = samples[i].clamp(-1.0, 1.0);
    final int pcm = (value * 32767).round();
    data.setInt16(i * 2, pcm, Endian.little);
  }
  return bytes;
}

/// 一阶 brown 噪声（Web `createBrownPinkNoiseBuffer` 的逐样本版本）。
class _BrownNoise {
  _BrownNoise(this._random);

  final math.Random _random;
  double _last = 0;

  double next(double scale) {
    final double white = _random.nextDouble() * 2 - 1;
    _last = (_last + 0.02 * white) / 1.02;
    return _last * scale;
  }
}

/// RBJ cookbook biquad，支持带通 / 低通 / 高通与逐控制周期改频。
class _Biquad {
  _Biquad._();

  factory _Biquad.lowPass({
    required double frequency,
    required double q,
    required int sampleRate,
  }) {
    final _Biquad filter = _Biquad._();
    filter.updateLowPass(frequency, q, sampleRate);
    return filter;
  }

  factory _Biquad.highPass({
    required double frequency,
    required double q,
    required int sampleRate,
  }) {
    final _Biquad filter = _Biquad._();
    filter.updateHighPass(frequency, q, sampleRate);
    return filter;
  }

  factory _Biquad.bandPass({
    required double frequency,
    required double q,
    required int sampleRate,
  }) {
    final _Biquad filter = _Biquad._();
    filter.updateBandPass(frequency, q, sampleRate);
    return filter;
  }

  double _b0 = 0;
  double _b1 = 0;
  double _b2 = 0;
  double _a1 = 0;
  double _a2 = 0;
  double _x1 = 0;
  double _x2 = 0;
  double _y1 = 0;
  double _y2 = 0;

  void updateLowPass(double frequency, double q, int sampleRate) {
    final double omega =
        2 * math.pi * _clampFrequency(frequency, sampleRate) / sampleRate;
    final double alpha = math.sin(omega) / (2 * q);
    final double cos = math.cos(omega);
    final double a0 = 1 + alpha;
    _b0 = (1 - cos) / 2 / a0;
    _b1 = (1 - cos) / a0;
    _b2 = _b0;
    _a1 = -2 * cos / a0;
    _a2 = (1 - alpha) / a0;
  }

  void updateHighPass(double frequency, double q, int sampleRate) {
    final double omega =
        2 * math.pi * _clampFrequency(frequency, sampleRate) / sampleRate;
    final double alpha = math.sin(omega) / (2 * q);
    final double cos = math.cos(omega);
    final double a0 = 1 + alpha;
    _b0 = (1 + cos) / 2 / a0;
    _b1 = -(1 + cos) / a0;
    _b2 = _b0;
    _a1 = -2 * cos / a0;
    _a2 = (1 - alpha) / a0;
  }

  /// 常数 0dB 峰值增益带通（与 Web Audio `bandpass` 一致）。
  void updateBandPass(double frequency, double q, int sampleRate) {
    final double omega =
        2 * math.pi * _clampFrequency(frequency, sampleRate) / sampleRate;
    final double alpha = math.sin(omega) / (2 * q);
    final double cos = math.cos(omega);
    final double a0 = 1 + alpha;
    _b0 = alpha / a0;
    _b1 = 0;
    _b2 = -alpha / a0;
    _a1 = -2 * cos / a0;
    _a2 = (1 - alpha) / a0;
  }

  double _clampFrequency(double frequency, int sampleRate) {
    final double max = sampleRate / 2 - 50;
    if (frequency < 20) return 20;
    if (frequency > max) return max;
    return frequency;
  }

  double process(double input) {
    final double output =
        _b0 * input + _b1 * _x1 + _b2 * _x2 - _a1 * _y1 - _a2 * _y2;
    _x2 = _x1;
    _x1 = input;
    _y2 = _y1;
    _y1 = output;
    return output;
  }
}
