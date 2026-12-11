import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/features/focus_session/audio/ambient_audio_backend.dart';
import 'package:focustrail_flutter/features/focus_session/audio/ambient_audio_service.dart';

void main() {
  group('通道增益', () {
    test('档位 × 0.45 × 0.28，并夹取 0..1', () {
      expect(ambientChannelVolume(1), closeTo(0.126, 1e-9));
      expect(ambientChannelVolume(0.75), closeTo(0.0945, 1e-9));
      expect(ambientChannelVolume(2), closeTo(0.126, 1e-9));
      expect(ambientChannelVolume(-1), 0);
    });
  });

  group('AmbientMixLevels 7 声部', () {
    test('levelFor / withChannel 覆盖新声部', () {
      const AmbientMixLevels mix = AmbientMixLevels(birds: 0.4);
      expect(mix.levelFor(AmbientSoundChannel.birds), 0.4);
      final AmbientMixLevels updated = mix.withChannel(
        AmbientSoundChannel.leaves,
        0.7,
      );
      expect(updated.leaves, 0.7);
      expect(updated.birds, 0.4);
    });

    test('旧 4 键 JSON 兼容，新键默认 0', () {
      final AmbientMixLevels mix = AmbientMixLevels.fromJson(<String, dynamic>{
        'wind': 0.5,
        'rain': 1.0,
      });
      expect(mix.wind, 0.5);
      expect(mix.rain, 1.0);
      expect(mix.birds, 0);
      expect(mix.footsteps, 0);
      expect(mix.leaves, 0);
    });

    test('toJson 输出全部 7 个通道键', () {
      final Set<String> keys = const AmbientMixLevels().toJson().keys.toSet();
      expect(
        keys,
        AmbientSoundChannel.values
            .map((AmbientSoundChannel c) => c.wire)
            .toSet(),
      );
    });

    test('volumesForMix 返回 7 个通道', () {
      final Map<AmbientSoundChannel, double> volumes = volumesForMix(
        const AmbientMixLevels(),
      );
      expect(volumes.keys.toSet(), AmbientSoundChannel.values.toSet());
    });
  });

  group('AmbientAudioService', () {
    late _RecordingBackend backend;
    late AmbientAudioService service;

    setUp(() {
      backend = _RecordingBackend();
      service = AmbientAudioService(backend: backend);
    });

    tearDown(() async {
      await service.dispose();
    });

    test('有音量时加载素材并应用通道增益', () async {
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

    test('全零混音不加载素材，只把声部降到 0', () async {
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
  Map<AmbientSoundChannel, double>? lastVolumes;
  final List<AmbientChime> chimes = <AmbientChime>[];

  @override
  Future<void> start() async {
    starts += 1;
    if (failNextStart) {
      failNextStart = false;
      throw StateError('start failed');
    }
  }

  @override
  Future<void> setVolumes(
    Map<AmbientSoundChannel, double> volumes, {
    Duration fade = const Duration(milliseconds: 120),
  }) async {
    lastVolumes = volumes;
  }

  @override
  Future<void> playChime(AmbientChime chime) async {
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
