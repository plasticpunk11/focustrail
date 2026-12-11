import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/active_focus_snapshot.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/focus_timer_engine.dart';

import '../helpers/catalog_fixture.dart';

DepartureConfig config({
  TimerMode timerMode = TimerMode.countdown,
  int durationMinutes = 25,
  int speed = 1,
}) => DepartureConfig(
  durationMinutes: durationMinutes,
  timerMode: timerMode,
  tagId: 'tag-work',
  ambientSound: AmbientSoundType.none,
  ambientMix: const AmbientMixLevels(),
  focusModeSync: true,
  demoSpeedMultiplier: speed,
);

void main() {
  final DateTime t0 = DateTime(2026, 11, 21, 10, 0);

  group('FocusTimerEngine tick / pause', () {
    test('1x 两个 500ms tick 累计 1 秒', () {
      final FocusTimerEngine engine = FocusTimerEngine(
        config: config(),
        startedAt: t0,
        wallNow: t0,
      );
      engine.tick(t0.add(const Duration(milliseconds: 500)));
      expect(engine.effectiveSeconds, 0);
      engine.tick(t0.add(const Duration(seconds: 1)));
      expect(engine.effectiveSeconds, 1);
    });

    test('60x 时 250ms tick 折算 15 秒', () {
      final FocusTimerEngine engine = FocusTimerEngine(
        config: config(speed: 60),
        startedAt: t0,
        wallNow: t0,
      );
      engine.tick(t0.add(const Duration(milliseconds: 250)));
      expect(engine.effectiveSeconds, 15);
    });

    test('新增里程固定为每专注分钟 100 米', () {
      final FocusTimerEngine engine = FocusTimerEngine(
        config: config(),
        startedAt: t0,
        wallNow: t0,
      );
      engine.effectiveSeconds = 1500;
      expect(engine.sessionMeters(), 2500);
    });

    test('恢复旧档位快照不重算历史里程，只按新规则增加', () {
      final ActiveFocusSnapshot snapshot = ActiveFocusSnapshot.fromJson(
        <String, dynamic>{
          'routeId': 'wugongshan-classic',
          'config': <String, dynamic>{
            'durationMinutes': 25,
            'timerMode': 'countdown',
            'tagId': 'tag-work',
            'convertRate': 50,
            'ambientSound': 'none',
            'ambientMix': <String, double>{
              'wind': 0,
              'stream': 0,
              'campfire': 0,
              'rain': 0,
            },
            'focusModeSync': true,
            'demoSpeedMultiplier': 1,
          },
          'sessionStartedAtIso': '2026-11-21T09:50:00.000Z',
          'effectiveSeconds': 600,
          'pauseSeconds': 0,
          'distractSeconds': 0,
          'distractCount': 0,
          'savedAtMs': 1763700000000,
        },
      );
      final FocusTimerEngine engine = FocusTimerEngine.restore(
        snapshot,
        wallNow: t0,
      );
      expect(engine.sessionMeters(), 500);
      engine.effectiveSeconds = 660;
      expect(engine.sessionMeters(), 600);
    });

    test('暂停只累计 pauseSeconds，恢复后继续累计 effective', () {
      final FocusTimerEngine engine = FocusTimerEngine(
        config: config(),
        startedAt: t0,
        wallNow: t0,
      );
      engine.tick(t0.add(const Duration(seconds: 1)));
      engine.pause(t0.add(const Duration(seconds: 1)));
      engine.tick(t0.add(const Duration(seconds: 2)));
      engine.tick(t0.add(const Duration(milliseconds: 3500)));
      expect(engine.effectiveSeconds, 1);
      expect(engine.pauseSeconds, 2);

      engine.resume(t0.add(const Duration(milliseconds: 3500)));
      engine.tick(t0.add(const Duration(milliseconds: 4500)));
      expect(engine.effectiveSeconds, 2);
    });

    test('countdown 达目标置 targetReached 且提示待处理', () {
      final FocusTimerEngine engine = FocusTimerEngine(
        config: config(durationMinutes: 1),
        startedAt: t0,
        wallNow: t0,
      );
      engine.tick(t0.add(const Duration(seconds: 60)));
      expect(engine.targetReached, isTrue);
      expect(engine.targetPromptPending, isTrue);
      engine.acceptOvertime();
      expect(engine.targetPromptPending, isFalse);
      expect(engine.isOvertime, isFalse);
    });
  });

  group('FocusTimerEngine 生命周期语义（附录 C.2）', () {
    test('离开 ≤ 宽限按倍速计入有效时长，不分心', () {
      final FocusTimerEngine engine = FocusTimerEngine(
        config: config(speed: 60),
        startedAt: t0,
        wallNow: t0,
      );
      engine.onLeave(t0);
      final AwayOutcome outcome = engine.onReturn(
        wallNow: t0.add(const Duration(seconds: 5)),
        graceSeconds: 10,
        focusModeSync: true,
      );
      expect(outcome.awaySeconds, 5);
      expect(outcome.counted, isTrue);
      expect(outcome.triggeredPause, isFalse);
      expect(engine.effectiveSeconds, 300);
      expect(engine.distractCount, 0);
    });

    test('离开 > 宽限不补、暂停并记分心（文案由 UI 层 l10n 拼）', () {
      final FocusTimerEngine engine = FocusTimerEngine(
        config: config(speed: 60),
        startedAt: t0,
        wallNow: t0,
      );
      engine.onLeave(t0);
      final AwayOutcome outcome = engine.onReturn(
        wallNow: t0.add(const Duration(seconds: 40)),
        graceSeconds: 20,
        focusModeSync: true,
      );
      expect(outcome.triggeredPause, isTrue);
      expect(outcome.awaySeconds, 40);
      expect(engine.effectiveSeconds, 0);
      expect(engine.isPaused, isTrue);
      expect(engine.distractCount, 1);
      expect(engine.distractSeconds, 40);
    });

    test('宽限 0 或关闭同步时不做分心判定', () {
      for (final ({int grace, bool sync}) input in <({int grace, bool sync})>[
        (grace: 0, sync: true),
        (grace: 20, sync: false),
      ]) {
        final FocusTimerEngine engine = FocusTimerEngine(
          config: config(speed: 60),
          startedAt: t0,
          wallNow: t0,
        );
        engine.onLeave(t0);
        final AwayOutcome outcome = engine.onReturn(
          wallNow: t0.add(const Duration(seconds: 40)),
          graceSeconds: input.grace,
          focusModeSync: input.sync,
        );
        expect(outcome.triggeredPause, isFalse);
        expect(engine.distractCount, 0);
        expect(engine.effectiveSeconds, 0);
      }
    });

    test('countup 240 分钟自动结算阈值', () {
      final FocusTimerEngine engine = FocusTimerEngine(
        config: config(timerMode: TimerMode.countup),
        startedAt: t0,
        wallNow: t0,
      );
      // tick 单次结算上限 2 分钟（A3-focus-09），按分钟逐次推进。
      for (int i = 1; i <= 239; i += 1) {
        engine.tick(t0.add(Duration(minutes: i)));
      }
      expect(engine.countupLimitReached, isFalse);
      engine.tick(t0.add(const Duration(minutes: 240)));
      expect(engine.countupLimitReached, isTrue);
    });
  });

  group('FocusTimerEngine 快照与里程碑', () {
    test('每 5 秒桶只触发一次保存', () {
      final FocusTimerEngine engine = FocusTimerEngine(
        config: config(),
        startedAt: t0,
        wallNow: t0,
      );
      engine.tick(t0.add(const Duration(seconds: 5)));
      expect(engine.shouldSaveSnapshot(), isTrue);
      expect(engine.shouldSaveSnapshot(), isFalse);
      engine.tick(t0.add(const Duration(seconds: 10)));
      expect(engine.shouldSaveSnapshot(), isTrue);
    });

    test('里程碑只播报一次且 base 已越过则不播报', () {
      final FocusTimerEngine engine = FocusTimerEngine(
        config: config(),
        startedAt: t0,
        wallNow: t0,
      );
      final Route route = loadCatalogFromDisk().requireRoute(
        'wugongshan-classic',
      );
      final double threshold = route.milestones[1].thresholdMeters;
      expect(
        engine.milestoneToAnnounce(
          route: route,
          baseWalkedMeters: 0,
          currentWalkedMeters: threshold + 10,
        ),
        1,
      );
      expect(
        engine.milestoneToAnnounce(
          route: route,
          baseWalkedMeters: 0,
          currentWalkedMeters: threshold + 20,
        ),
        isNull,
      );
      expect(
        engine.milestoneToAnnounce(
          route: route,
          baseWalkedMeters: threshold + 1,
          currentWalkedMeters: threshold + 100,
        ),
        isNull,
      );
    });

    test('快照包含进度与待定 moment', () {
      final FocusTimerEngine engine = FocusTimerEngine(
        config: config(),
        startedAt: t0,
        wallNow: t0,
      );
      for (int i = 1; i <= 10; i += 1) {
        engine.tick(t0.add(Duration(minutes: i)));
      }
      final snapshot = engine.buildSnapshot(
        routeId: 'wugongshan-classic',
        now: t0.add(const Duration(minutes: 10)),
      );
      expect(snapshot.effectiveSeconds, 600);
      expect(snapshot.routeId, 'wugongshan-classic');
      expect(snapshot.savedAtMs, t0.millisecondsSinceEpoch + 600000);
    });
  });
}
