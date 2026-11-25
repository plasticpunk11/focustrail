import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/active_focus_snapshot.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/milestone.dart';
import 'package:focustrail_flutter/domain/models/pending_moment.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  final TrailCatalog catalog = loadCatalogFromDisk();

  group('enum wire 值', () {
    test('camelCase / 拼接值可双向映射', () {
      expect(MapStyle.fromWire('carto_dark'), MapStyle.cartoDark);
      expect(MapStyle.cartoDark.wire, 'carto_dark');
      expect(
        CabinPropKey.fromWire('marmot_figurine'),
        CabinPropKey.marmotFigurine,
      );
      expect(WildlifeMotif.fromWire('snowleopard'), WildlifeMotif.snowleopard);
      expect(WildlifeMotif.fromWire('muskdeer'), WildlifeMotif.muskdeer);
      expect(AmbientSoundType.fromWire('none'), AmbientSoundType.none);
      expect(AmbientSoundType.campfire.channel, AmbientSoundChannel.campfire);
      expect(ConvertRate.fromWire(200), ConvertRate.rate200);
      expect(() => MapStyle.fromWire('bad'), throwsFormatException);
    });
  });

  group('模型 JSON round-trip', () {
    test('Route 与资产数据一致', () {
      final Route route = catalog.requireRoute('wugongshan-classic');
      final Route parsed = Route.fromJson(route.toJson());
      expect(parsed, route);
      expect(parsed.hashCode, route.hashCode);
      expect(parsed.totalMeters, 24600);
    });

    test('FocusSession 可选字段往返', () {
      const FocusSession session = FocusSession(
        id: 's1',
        trekId: 't1',
        routeId: 'wugongshan-classic',
        startedAt: '2026-11-21T09:00:00.000Z',
        endedAt: '2026-11-21T09:25:00.000Z',
        effectiveSeconds: 1500,
        metersEarned: 2500,
        pauseSeconds: 10,
        distractSeconds: 24,
        distractCount: 1,
        convertRate: ConvertRate.rate100,
        tagId: 'tag-work',
        timerMode: TimerMode.countdown,
        plannedSeconds: 1500,
      );
      expect(FocusSession.fromJson(session.toJson()), session);
      expect(session.copyWith(distractCount: 2).distractCount, 2);
    });

    test('ActiveFocusSnapshot 含 DepartureConfig / PendingMoment', () {
      final Route route = catalog.requireRoute('wugongshan-classic');
      final ActiveFocusSnapshot snapshot = ActiveFocusSnapshot(
        routeId: route.id,
        config: const DepartureConfig(
          durationMinutes: 25,
          timerMode: TimerMode.countdown,
          tagId: 'tag-work',
          convertRate: ConvertRate.rate100,
          ambientSound: AmbientSoundType.stream,
          ambientMix: AmbientMixLevels(wind: 0.4, stream: 0.7),
          focusModeSync: true,
          demoSpeedMultiplier: 60,
        ),
        sessionStartedAtIso: '2026-11-21T09:00:00.000Z',
        effectiveSeconds: 600,
        pauseSeconds: 12,
        distractSeconds: 40,
        distractCount: 1,
        savedAtMs: 1763700000000,
        pendingMoments: <PendingMoment>[
          const PendingMoment(
            id: 'm1',
            kind: MomentKind.photo,
            triggerMeters: 1000,
            milestoneName: '龙山村',
            elevationM: 480,
            weather: '晨雾微润',
            briefHint: '提示',
            segmentIndex: 0,
            triggeredAtIso: '2026-11-21T09:03:00.000Z',
          ),
        ],
      );
      expect(ActiveFocusSnapshot.fromJson(snapshot.toJson()), snapshot);
      expect(snapshot.config.ambientMix.stream, 0.7);
      expect(snapshot.config.plannedSeconds, 1500);
    });

    test('UserSettings 默认值往返（含移动端新增字段）', () {
      final UserSettings defaults = UserSettings.defaults();
      expect(UserSettings.fromJson(defaults.toJson()), defaults);
      expect(defaults.screenAlwaysOn, isTrue);
      expect(
        defaults.copyWith(theme: AppThemeMode.light).theme,
        AppThemeMode.light,
      );
    });

    test('Trek / Milestone 相等与 copyWith', () {
      const Trek trek = Trek(
        id: 't',
        routeId: 'r',
        status: TrekStatus.active,
        walkedMeters: 100,
        focusSecondsTotal: 60,
        distractionCount: 0,
        abandonCount: 0,
        startedAt: 'a',
        updatedAt: 'b',
        hitMilestoneIndices: <int>[0],
      );
      expect(Trek.fromJson(trek.toJson()), trek);
      expect(
        trek.copyWith(status: TrekStatus.paused).status,
        TrekStatus.paused,
      );
      expect(trek.copyWith(clearFinishedAt: true).finishedAt, isNull);

      final Milestone milestone = catalog.routes.first.milestones.first;
      expect(Milestone.fromJson(milestone.toJson()), milestone);
      expect(milestone.thresholdMeters, -1);
    });

    test('AppStateData copyWith 可清除快照', () {
      final AppStateData data = AppStateData.initial().copyWith(
        hasSeenOnboarding: true,
        lastActiveDate: '2026-11-21',
      );
      expect(data.hasSeenOnboarding, isTrue);
      expect(
        data.copyWith(clearActiveFocusSnapshot: true).activeFocusSnapshot,
        isNull,
      );
    });
  });
}
