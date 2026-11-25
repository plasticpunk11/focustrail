import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/departure_config.dart';
import 'ambient_audio_backend.dart';
import 'ambient_audio_backend_soloud.dart';
import 'ambient_audio_platform_stub.dart'
    if (dart.library.io) 'ambient_audio_platform_io.dart';
import 'ambient_audio_synth.dart';
import 'ambient_audio_synth_runner.dart';

/// App 级环境音服务（Web `ambientAudio.ts` 的移动端等价物）。
///
/// - 合成与播放解耦：PCM 在后台 isolate 预烘焙，SoLoud 只负责播放；
/// - 通道增益 `0..1 × 0.45`、主增益 `0.28`，切换常数约 0.12s；
/// - 配置页试听 → 会话沿用（同一个 App 级单例）；离开会话即 [stop]。
class AmbientAudioService {
  AmbientAudioService({
    AmbientAudioBackend? backend,
    AmbientAudioSynth synth = const AmbientAudioSynth(),
    bool enabled = true,
  }) : _enabled = enabled,
       _synth = synth,
       _backend =
           backend ??
           (enabled && !kIsWeb
               ? SoloudAmbientAudioBackend()
               : const SilentAmbientAudioBackend());

  final bool _enabled;
  final AmbientAudioSynth _synth;
  final AmbientAudioBackend _backend;

  AmbientMixLevels _mix = const AmbientMixLevels();
  AmbientMixLevels get mix => _mix;

  Future<AmbientPcmBundle>? _pcmFuture;
  Future<void> _queue = Future<void>.value();
  bool _disposed = false;
  Object? _lastReportedError;

  bool get isEnabled => _enabled;

  /// 静默后端（Web 预览 / 测试环境）无需合成 PCM。
  bool get _silentBackend => _backend is SilentAmbientAudioBackend;

  /// 预烘焙 PCM（App 启动空闲时调用）；不初始化音频设备。
  Future<void> warmUp() async {
    if (!_enabled || _disposed || _silentBackend) return;
    try {
      await _ensurePcm();
    } on Object catch (error) {
      _report(error);
    }
  }

  void setMix(AmbientMixLevels mix) {
    _mix = mix;
    _enqueue(_applyLatestMix);
  }

  /// 进入前台 / 系统打断结束：确保循环声部仍在播放并重新应用当前混音。
  void resume() {
    _enqueue(() async {
      if (!_enabled || _disposed || _silentBackend) return;
      await _backend.resume();
      await _backend.setVolumes(volumesForMix(_mix));
    });
  }

  void stop() {
    _mix = const AmbientMixLevels();
    _enqueue(() async {
      if (!_enabled || _disposed || _silentBackend) return;
      await _backend.stop();
    });
  }

  void playMilestoneChime() => _playChime(AmbientChime.milestone);

  void playCompletionChime() => _playChime(AmbientChime.completion);

  void _playChime(AmbientChime chime) {
    _enqueue(() async {
      if (!_enabled || _disposed || _silentBackend) return;
      final AmbientPcmBundle pcm = await _ensurePcm();
      await _backend.playChime(pcm, chime);
    });
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _queue;
    if (!_enabled) return;
    try {
      await _backend.stop();
      await _backend.dispose();
    } on Object catch (error) {
      _report(error);
    }
  }

  /// 等待队列内所有音频副作用完成（测试用）。
  @visibleForTesting
  Future<void> get pendingWork => _queue;

  Future<void> _applyLatestMix() async {
    if (!_enabled || _disposed || _silentBackend) return;
    final AmbientMixLevels mix = _mix;
    if (!_hasAnyLevel(mix)) {
      // 只把已有声部降到 0，不销毁，避免再次打开时的启动断点。
      await _backend.setVolumes(volumesForMix(mix));
      return;
    }
    final AmbientPcmBundle pcm = await _ensurePcm();
    await _backend.start(pcm);
    await _backend.setVolumes(volumesForMix(mix));
  }

  Future<AmbientPcmBundle> _ensurePcm() async {
    final Future<AmbientPcmBundle>? existing = _pcmFuture;
    if (existing != null) return existing;
    final Future<AmbientPcmBundle> future = synthesizeAmbientPcmAsync(
      synth: _synth,
    );
    _pcmFuture = future;
    try {
      return await future;
    } on Object {
      _pcmFuture = null;
      rethrow;
    }
  }

  bool _hasAnyLevel(AmbientMixLevels mix) =>
      mix.wind > 0.01 ||
      mix.stream > 0.01 ||
      mix.campfire > 0.01 ||
      mix.rain > 0.01;

  void _enqueue(Future<void> Function() action) {
    _queue = _queue.then((_) => action()).catchError((
      Object error,
      StackTrace _,
    ) {
      _report(error);
    });
  }

  void _report(Object error) {
    if (identical(error, _lastReportedError)) return;
    _lastReportedError = error;
    debugPrint('AmbientAudioService: $error');
  }
}

final Provider<AmbientAudioService> ambientAudioProvider =
    Provider<AmbientAudioService>((ref) {
      final AmbientAudioService service = AmbientAudioService(
        enabled: !isFlutterTestEnvironment,
      );
      ref.onDispose(() => unawaited(service.dispose()));
      return service;
    });

/// 让调用点显式标注「不等待」的音频副作用。
void fireAndForget(FutureOr<void> Function() action) {
  unawaited(Future<void>.sync(action).catchError((Object _) {}));
}
