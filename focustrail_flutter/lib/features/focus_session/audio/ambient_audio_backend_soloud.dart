import 'dart:typed_data';

import 'package:flutter_soloud/flutter_soloud.dart';

import '../../../domain/models/enums.dart';
import 'ambient_audio_backend.dart';
import 'ambient_audio_synth.dart';

/// flutter_soloud 后端：4 个循环声部 + 2 个一次性铃音声部。
class SoloudAmbientAudioBackend implements AmbientAudioBackend {
  SoloudAmbientAudioBackend({SoLoud? soloud})
    : _soloud = soloud ?? SoLoud.instance;

  final SoLoud _soloud;

  final Map<AmbientSoundChannel, AudioSource> _loopSources =
      <AmbientSoundChannel, AudioSource>{};
  final Map<AmbientSoundChannel, SoundHandle> _loopHandles =
      <AmbientSoundChannel, SoundHandle>{};
  final List<SoundHandle> _oneShots = <SoundHandle>[];

  AudioSource? _completionSource;
  AudioSource? _milestoneSource;
  bool _initialized = false;
  bool _disposed = false;

  @override
  Future<void> start(AmbientPcmBundle pcm) async {
    if (_disposed) return;
    await _ensureInitialized(pcm);
    _ensureLoops();
  }

  Future<void> _ensureInitialized(AmbientPcmBundle pcm) async {
    if (_initialized) return;
    if (!_soloud.isInitialized) {
      await _soloud.init(
        sampleRate: 44100,
        channels: Channels.stereo,
        bufferSize: 2048,
        lowLatency: true,
      );
    }
    _soloud.setGlobalVolume(1);
    for (final MapEntry<AmbientSoundChannel, Uint8List> entry
        in pcm.loops.entries) {
      _loopSources[entry.key] = await _soloud.loadMem(
        'ambient_${entry.key.wire}.wav',
        entry.value,
        mode: LoadMode.memory,
      );
    }
    _completionSource = await _soloud.loadMem(
      'ambient_chime_completion.wav',
      pcm.completionChime,
      mode: LoadMode.memory,
    );
    _milestoneSource = await _soloud.loadMem(
      'ambient_chime_milestone.wav',
      pcm.milestoneChime,
      mode: LoadMode.memory,
    );
    _initialized = true;
  }

  /// 循环声部始终存在（0 音量静音播放），避免频繁 start/stop 产生断点。
  void _ensureLoops() {
    if (!_initialized) return;
    for (final MapEntry<AmbientSoundChannel, AudioSource> entry
        in _loopSources.entries) {
      final SoundHandle? handle = _loopHandles[entry.key];
      if (handle != null && _isValid(handle)) continue;
      _loopHandles[entry.key] = _soloud.play(
        entry.value,
        looping: true,
        volume: 0,
      );
    }
  }

  @override
  Future<void> setVolumes(
    Map<AmbientSoundChannel, double> volumes, {
    Duration fade = const Duration(milliseconds: 120),
  }) async {
    if (!_initialized || _disposed) return;
    _ensureLoops();
    for (final MapEntry<AmbientSoundChannel, double> entry in volumes.entries) {
      final SoundHandle? handle = _loopHandles[entry.key];
      if (handle == null || !_isValid(handle)) continue;
      _soloud.fadeVolume(handle, entry.value.clamp(0.0, 1.0), fade);
    }
  }

  @override
  Future<void> playChime(AmbientPcmBundle pcm, AmbientChime chime) async {
    if (_disposed) return;
    await _ensureInitialized(pcm);
    final AudioSource? source = switch (chime) {
      AmbientChime.completion => _completionSource,
      AmbientChime.milestone => _milestoneSource,
    };
    if (source == null) return;
    final SoundHandle handle = _soloud.play(source);
    _oneShots.add(handle);
    if (_oneShots.length > 8) {
      _oneShots.removeWhere((SoundHandle h) => !_isValid(h));
    }
  }

  @override
  Future<void> resume() async {
    if (!_initialized || _disposed) return;
    _ensureLoops();
  }

  @override
  Future<void> stop() async {
    if (!_initialized) return;
    for (final SoundHandle handle in _loopHandles.values.toList()) {
      if (_isValid(handle)) {
        await _soloud.stop(handle);
      }
    }
    for (final SoundHandle handle in _oneShots) {
      if (_isValid(handle)) {
        await _soloud.stop(handle);
      }
    }
    _loopHandles.clear();
    _oneShots.clear();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await stop();
    if (_soloud.isInitialized) {
      await _soloud.deinitAsync();
    }
  }

  bool _isValid(SoundHandle handle) {
    if (!_soloud.isInitialized) return false;
    return _soloud.getIsValidVoiceHandle(handle);
  }
}
