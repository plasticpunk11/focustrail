import '../../../domain/models/departure_config.dart';
import '../../../domain/models/enums.dart';

/// 铃音类型。
enum AmbientChime { completion, milestone }

/// 音频后端抽象：把「素材加载」与「播放」解耦，便于在测试与 Web 预览替换。
abstract interface class AmbientAudioBackend {
  /// 从 assets 加载素材并以 0 音量循环播放各声部（幂等）。
  Future<void> start();

  /// 应用通道音量；[fade] 为线性过渡时长。
  Future<void> setVolumes(
    Map<AmbientSoundChannel, double> volumes, {
    Duration fade = const Duration(milliseconds: 120),
  });

  /// 播放一次性铃音（可与循环音叠加）。
  Future<void> playChime(AmbientChime chime);

  /// 前台恢复 / 系统打断后：若循环声部已被系统终止则重新播放。
  Future<void> resume();

  /// 停止循环与铃音（保留已加载素材，便于再次开始）。
  Future<void> stop();

  /// 释放引擎资源。
  Future<void> dispose();
}

/// 静默后端：测试、Web 预览与非目标平台使用。
class SilentAmbientAudioBackend implements AmbientAudioBackend {
  const SilentAmbientAudioBackend();

  @override
  Future<void> start() async {}

  @override
  Future<void> setVolumes(
    Map<AmbientSoundChannel, double> volumes, {
    Duration fade = const Duration(milliseconds: 120),
  }) async {}

  @override
  Future<void> playChime(AmbientChime chime) async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

/// 通道增益 = 混音档位 0..1 × 0.45（Web 通道增益）。
const double kAmbientChannelGain = 0.45;

/// 主增益 0.28（Web masterGain）。
///
/// 未直接使用 SoLoud 的全局音量，而是把主增益折进每个循环声部，
/// 这样铃音仍保持 Web 的原始幅度。
const double kAmbientMasterGain = 0.28;

/// 混音档位 → 单通道实际音量。
double ambientChannelVolume(double level) {
  final double clamped = level.clamp(0.0, 1.0);
  return clamped * kAmbientChannelGain * kAmbientMasterGain;
}

Map<AmbientSoundChannel, double> volumesForMix(AmbientMixLevels mix) =>
    <AmbientSoundChannel, double>{
      for (final AmbientSoundChannel channel in AmbientSoundChannel.values)
        channel: ambientChannelVolume(mix.levelFor(channel)),
    };
