import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/features/focus_session/audio/ambient_audio_backend.dart';
import 'package:focustrail_flutter/features/focus_session/audio/ambient_audio_service.dart';
import 'package:focustrail_flutter/features/focus_session/audio/ambient_audio_synth.dart';

void main() {
  group('AmbientAudioSynth', () {
    const AmbientAudioSynth synth = AmbientAudioSynth();

    test('合成 4 通道循环与两种铃音，WAV 头合法', () {
      final AmbientPcmBundle pcm = synth.build();

      expect(pcm.loops.length, 4);
      expect(pcm.loops.keys.toSet(), AmbientSoundChannel.values.toSet());

      for (final Uint8List wav in <Uint8List>[
        ...pcm.loops.values,
        pcm.completionChime,
        pcm.milestoneChime,
      ]) {
        expect(_ascii(wav, 0, 4), 'RIFF');
        expect(_ascii(wav, 8, 4), 'WAVE');
        expect(_ascii(wav, 12, 4), 'fmt ');
        expect(_u32(wav, 24), 44100, reason: '采样率');
        expect(_u16(wav, 22), 1, reason: '单声道');
        expect(_u16(wav, 34), 16, reason: '16-bit');
        expect(_u32(wav, 40), wav.length - 44, reason: 'data 长度');
      }

      for (final Uint8List wav in pcm.loops.values) {
        expect(_u32(wav, 40), 44100 * 4 * 2, reason: '4 秒循环');
      }
      // 结算铃 2.35s，里程碑铃 1.05s。
      expect(_u32(pcm.completionChime, 40), closeTo(2.35 * 44100 * 2, 4));
      expect(_u32(pcm.milestoneChime, 40), closeTo(1.05 * 44100 * 2, 4));
    });

    test('合成确定性：相同种子输出逐字节一致', () {
      final AmbientPcmBundle a = synth.build();
      final AmbientPcmBundle b = synth.build();
      for (final AmbientSoundChannel channel in AmbientSoundChannel.values) {
        expect(a.loops[channel], b.loops[channel]);
      }
      expect(a.completionChime, b.completionChime);
      expect(a.milestoneChime, b.milestoneChime);
    });

    test('四通道均有能量且循环接缝连续', () {
      final AmbientPcmBundle pcm = synth.build();
      for (final MapEntry<AmbientSoundChannel, Uint8List> entry
          in pcm.loops.entries) {
        final Int16List samples = _samples(entry.value);
        final double rms = _rms(samples);
        expect(rms, greaterThan(0.01), reason: entry.key.wire);
        // 循环点：末尾样本与首样本应按原始连续噪声衔接。
        final double seam = (samples.first - samples.last).abs() / 32768;
        expect(seam, lessThan(0.08), reason: '${entry.key.wire} 接缝');
      }
    });

    test('铃音峰值符合 Web 幅度且无削波', () {
      final AmbientPcmBundle pcm = synth.build();
      for (final Uint8List wav in <Uint8List>[
        pcm.completionChime,
        pcm.milestoneChime,
      ]) {
        final Int16List samples = _samples(wav);
        final int peak = samples.fold<int>(
          0,
          (int acc, int value) => value.abs() > acc ? value.abs() : acc,
        );
        expect(peak, greaterThan(0));
        expect(peak, lessThan(32767 * 0.2));
      }
    });
  });

  group('通道增益', () {
    test('档位 × 0.45 × 0.28，并夹取 0..1', () {
      expect(ambientChannelVolume(1), closeTo(0.126, 1e-9));
      expect(ambientChannelVolume(0.75), closeTo(0.0945, 1e-9));
      expect(ambientChannelVolume(2), closeTo(0.126, 1e-9));
      expect(ambientChannelVolume(-1), 0);
    });
  });

  group('AmbientAudioService', () {
    late _RecordingBackend backend;
    late AmbientAudioService service;

    AmbientAudioSynth fastSynth() => const AmbientAudioSynth(
      sampleRate: 8000,
      loopSeconds: 0.2,
      loopCrossfadeSeconds: 0.01,
    );

    setUp(() {
      backend = _RecordingBackend();
      service = AmbientAudioService(backend: backend, synth: fastSynth());
    });

    tearDown(() async {
      await service.dispose();
    });

    test('有音量时加载 PCM 并应用通道增益', () async {
      service.setMix(const AmbientMixLevels(wind: 0.75, rain: 1));
      await service.pendingWork;

      expect(backend.starts, 1);
      expect(
        backend.lastVolumes![AmbientSoundChannel.wind],
        closeTo(0.0945, 1e-9),
      );
      expect(
        backend.lastVolumes![AmbientSoundChannel.rain],
        closeTo(0.126, 1e-9),
      );
      expect(backend.lastVolumes![AmbientSoundChannel.stream], 0);
    });

    test('全零混音不加载 PCM，只把声部降到 0', () async {
      service.setMix(const AmbientMixLevels());
      await service.pendingWork;

      expect(backend.starts, 0);
      expect(backend.lastVolumes!.values.every((double v) => v == 0), isTrue);
    });

    test('stop 复位混音并停止声部', () async {
      service.setMix(const AmbientMixLevels(campfire: 1));
      await service.pendingWork;
      service.stop();
      await service.pendingWork;

      expect(service.mix, const AmbientMixLevels());
      expect(backend.stops, 1);
    });

    test('铃音不依赖混音即可播放', () async {
      service.playCompletionChime();
      await service.pendingWork;
      service.playMilestoneChime();
      await service.pendingWork;

      expect(backend.chimes, <AmbientChime>[
        AmbientChime.completion,
        AmbientChime.milestone,
      ]);
    });

    test('resume 重新应用当前混音', () async {
      service.setMix(const AmbientMixLevels(wind: 0.5));
      await service.pendingWork;
      service.resume();
      await service.pendingWork;

      expect(backend.resumes, 1);
      expect(
        backend.lastVolumes![AmbientSoundChannel.wind],
        closeTo(0.063, 1e-9),
      );
    });

    test('后端异常被吞掉，不阻断后续操作', () async {
      backend.failNextStart = true;
      service.setMix(const AmbientMixLevels(wind: 1));
      await service.pendingWork;
      service.setMix(const AmbientMixLevels(rain: 0.5));
      await service.pendingWork;

      expect(backend.starts, 2);
      expect(
        backend.lastVolumes![AmbientSoundChannel.rain],
        closeTo(0.063, 1e-9),
      );
    });

    test('enabled=false 时不触碰后端', () async {
      final _RecordingBackend silentBackend = _RecordingBackend();
      final AmbientAudioService disabled = AmbientAudioService(
        backend: silentBackend,
        synth: fastSynth(),
        enabled: false,
      );
      disabled.setMix(const AmbientMixLevels(wind: 1));
      disabled.playMilestoneChime();
      disabled.stop();
      await disabled.pendingWork;
      await disabled.dispose();

      expect(silentBackend.starts, 0);
      expect(silentBackend.chimes, isEmpty);
      expect(silentBackend.stops, 0);
    });
  });
}

class _RecordingBackend implements AmbientAudioBackend {
  int starts = 0;
  int stops = 0;
  int resumes = 0;
  int disposes = 0;
  bool failNextStart = false;
  AmbientPcmBundle? lastPcm;
  Map<AmbientSoundChannel, double>? lastVolumes;
  final List<AmbientChime> chimes = <AmbientChime>[];

  @override
  Future<void> start(AmbientPcmBundle pcm) async {
    starts += 1;
    if (failNextStart) {
      failNextStart = false;
      throw StateError('start failed');
    }
    lastPcm = pcm;
  }

  @override
  Future<void> setVolumes(
    Map<AmbientSoundChannel, double> volumes, {
    Duration fade = const Duration(milliseconds: 120),
  }) async {
    lastVolumes = volumes;
  }

  @override
  Future<void> playChime(AmbientPcmBundle pcm, AmbientChime chime) async {
    chimes.add(chime);
  }

  @override
  Future<void> resume() async {
    resumes += 1;
  }

  @override
  Future<void> stop() async {
    stops += 1;
  }

  @override
  Future<void> dispose() async {
    disposes += 1;
  }
}

String _ascii(Uint8List bytes, int offset, int length) =>
    String.fromCharCodes(bytes.sublist(offset, offset + length));

int _u16(Uint8List bytes, int offset) =>
    ByteData.sublistView(bytes).getUint16(offset, Endian.little);

int _u32(Uint8List bytes, int offset) =>
    ByteData.sublistView(bytes).getUint32(offset, Endian.little);

Int16List _samples(Uint8List wav) {
  final ByteData data = ByteData.sublistView(wav, 44);
  final Int16List samples = Int16List((wav.length - 44) ~/ 2);
  for (int i = 0; i < samples.length; i += 1) {
    samples[i] = data.getInt16(i * 2, Endian.little);
  }
  return samples;
}

double _rms(Int16List samples) {
  double sum = 0;
  for (final int sample in samples) {
    final double value = sample / 32768;
    sum += value * value;
  }
  return samples.isEmpty ? 0 : math.sqrt(sum / samples.length);
}
