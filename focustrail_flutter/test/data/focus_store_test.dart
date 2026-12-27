import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/repositories/app_state_repository.dart';
import 'package:focustrail_flutter/data/repositories/focus_tag_repository.dart';
import 'package:focustrail_flutter/data/repositories/settings_repository.dart';

import 'package:focustrail_flutter/data/store/io_focus_store.dart';
import 'package:focustrail_flutter/domain/models/active_focus_snapshot.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/roam_session_spec.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/domain/services/focus_store.dart';
import 'package:focustrail_flutter/domain/services/roam_session_planner.dart';

import '../helpers/catalog_fixture.dart';
import '../helpers/sqlite_native.dart';
import '../support/roam_fixtures.dart';

DepartureConfig _config({TimerMode mode = TimerMode.countdown}) =>
    DepartureConfig(
      durationMinutes: 25,
      timerMode: mode,
      tagId: 'tag-work',
      ambientSound: AmbientSoundType.none,
      ambientMix: const AmbientMixLevels(),
      focusModeSync: true,
      demoSpeedMultiplier: 1,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  late AppDatabase db;
  late TrailCatalog catalog;
  late IoFocusStore store;
  late Route route;

  setUp(() async {
    db = AppDatabase.memory();
    catalog = loadCatalogFromDisk();
    store = IoFocusStore(db: db, catalog: () async => catalog);
    route = catalog.requireRoute('wugongshan-classic');
    await db.ensureSingletonRows();
  });

  tearDown(() async {
    await db.close();
  });

  test('结算落库：会话 / trek / streak / 快照清理', () async {
    final DateTime now = DateTime(2026, 11, 21, 10, 30);
    await store.saveSnapshot(
      ActiveFocusSnapshot(
        routeId: route.id,
        config: _config(),
        sessionStartedAtIso: now
            .subtract(const Duration(minutes: 10))
            .toUtc()
            .toIso8601String(),
        effectiveSeconds: 120,
        pauseSeconds: 0,
        distractSeconds: 0,
        distractCount: 0,
        savedAtMs: now.millisecondsSinceEpoch,
      ),
    );

    final result = await store.settle(
      SettlementRequest(
        route: route,
        config: _config(),
        effectiveSeconds: 600,
        pauseSeconds: 12,
        distractSeconds: 30,
        distractCount: 1,
        startedAtIso: now
            .subtract(const Duration(minutes: 10))
            .toUtc()
            .toIso8601String(),
      ),
      now: now,
    );

    expect(result.session.effectiveSeconds, 600);
    expect(result.session.metersEarned, 1000);
    expect(result.newWalkedMeters, 1000);
    expect(result.justFinished, isFalse);

    final List<FocusSessionRow> sessions = await db
        .select(db.focusSessions)
        .get();
    expect(sessions, hasLength(1));
    expect(sessions.single.effectiveSeconds, 600);
    expect(sessions.single.distractCount, 1);

    final List<TrekRow> treks = await db.select(db.treks).get();
    expect(treks, hasLength(1));
    expect(treks.single.status, TrekStatus.active.wire);
    expect(treks.single.walkedMeters, 1000);
    expect(treks.single.focusSecondsTotal, 600);
    expect(treks.single.hitMilestoneIndices, '[0]');

    final AppStateData appState = await AppStateRepository(db).get();
    expect(appState.streakDays, 1);
    expect(appState.lastActiveDate, '2026-11-21');
    expect(appState.activeFocusSnapshot, isNull);
  });

  test('放弃且 < 3 分钟按比例折算，abandonCount +1', () async {
    final DateTime now = DateTime(2026, 11, 21, 11);
    final result = await store.settle(
      SettlementRequest(
        route: route,
        config: _config(mode: TimerMode.countup),
        effectiveSeconds: 100,
        pauseSeconds: 0,
        distractSeconds: 0,
        distractCount: 0,
        startedAtIso: now
            .subtract(const Duration(minutes: 2))
            .toUtc()
            .toIso8601String(),
        abandoned: true,
      ),
      now: now,
    );

    expect(result.session.effectiveSeconds, 100);

    final List<TrekRow> treks = await db.select(db.treks).get();
    expect(treks.single.abandonCount, 1);
    expect(treks.single.walkedMeters, closeTo(166.67, 0.01));
  });

  test('抵达终点：trek finished、overflow 为 0', () async {
    final DateTime now = DateTime(2026, 11, 21, 12);
    final double totalSeconds = route.totalMeters / 100 * 60;
    final result = await store.settle(
      SettlementRequest(
        route: route,
        config: _config(),
        effectiveSeconds: totalSeconds,
        pauseSeconds: 0,
        distractSeconds: 0,
        distractCount: 0,
        startedAtIso: now
            .subtract(Duration(seconds: totalSeconds.round()))
            .toUtc()
            .toIso8601String(),
      ),
      now: now,
    );

    expect(result.justFinished, isTrue);
    expect(result.newWalkedMeters, route.totalMeters);
    expect(result.overflowMeters, 0);

    final List<TrekRow> treks = await db.select(db.treks).get();
    expect(treks.single.status, TrekStatus.finished.wire);
    expect(treks.single.finishedAt, isNotNull);
  });

  test('漫游结算：不截断里程、trek 直接 finished、写 roam_sessions', () async {
    final DateTime now = DateTime(2026, 12, 27, 10, 30);
    final RoamSessionSpec spec = const RoamSessionPlanner().plan(
      place: testRoamPlace(),
      graph: testRoamGraph(),
      config: _config(),
      seed: 'store-seed',
    );
    expect(spec.route.totalMeters, lessThan(5000));
    final List<RoamEncounter> encounters = <RoamEncounter>[
      RoamEncounter(
        poiId: 'poi-1',
        name: '测试咖啡',
        category: RoamPoiCategory.cafe,
        atM: 50,
        atSeconds: 30,
        triggeredAt: now.toUtc(),
      ),
    ];

    final result = await store.settle(
      SettlementRequest(
        route: spec.route,
        config: spec.config,
        effectiveSeconds: 3000,
        sessionMeters: 5000,
        pauseSeconds: 0,
        distractSeconds: 0,
        distractCount: 0,
        startedAtIso: now
            .subtract(const Duration(minutes: 50))
            .toUtc()
            .toIso8601String(),
        roam: RoamSettlementInfo(
          placeId: spec.placeId,
          seed: spec.seed,
          graphVersion: spec.graphVersion,
          algorithmVersion: spec.algorithmVersion,
          encounters: encounters,
          routeSnapshotJson: spec.routeSnapshotJson,
          walkedMeters: 5000,
        ),
      ),
      now: now,
    );

    expect(result.justFinished, isFalse);
    expect(result.overflowMeters, 0);
    expect(result.newWalkedMeters, 5000);
    expect(result.roamSession, isNotNull);
    expect(result.roamSession!.distanceM, 5000);
    expect(result.roamSession!.placeId, 'test');
    expect(result.roamSession!.seed, 'store-seed');
    expect(result.roamSession!.encounters, encounters);
    expect(result.roamSession!.routeSnapshotJson, spec.routeSnapshotJson);
    expect(result.roamSession!.trekId, result.session.trekId);
    expect(result.roamSession!.sessionId, result.session.id);

    final List<TrekRow> treks = await db.select(db.treks).get();
    expect(treks, hasLength(1));
    expect(treks.single.routeId, spec.routeId);
    expect(treks.single.status, TrekStatus.finished.wire);
    expect(treks.single.walkedMeters, 5000);
    expect(treks.single.finishedAt, isNotNull);

    final List<RoamSession> stored = await store.watchRoamSessions().first;
    expect(stored, hasLength(1));
    expect(stored.single.id, result.roamSession!.id);
    expect(stored.single.distanceM, 5000);
    expect(stored.single.encounters, encounters);
    expect(stored.single.routeSnapshotJson, spec.routeSnapshotJson);
    expect(stored.single.timerMode, TimerMode.countdown.wire);
    expect(stored.single.durationMinutes, 25);

    final AppStateData appState = await AppStateRepository(db).get();
    expect(appState.activeFocusSnapshot, isNull);
    expect(appState.streakDays, 1);
  });

  test('自定义标签：名称截断 10，未引用标签可硬删除', () async {
    final FocusTagRepository tags = FocusTagRepository(db);
    await tags.insert(catalog.focusTags.first);

    final created = await store.addFocusTag('论文修改与文献综述写作练习');
    expect(created.name, '论文修改与文献综述写作练习'.substring(0, 10));
    expect(created.isCustom, isTrue);
    expect(await db.select(db.focusTags).get(), hasLength(2));

    await store.deleteFocusTag('tag-work');
    expect(await db.select(db.focusTags).get(), hasLength(1));

    await store.deleteFocusTag(created.id);
    expect(await db.select(db.focusTags).get(), isEmpty);
  });

  test('updateSettings 并发读改写串行，不丢更新', () async {
    await Future.wait(<Future<void>>[
      store.updateSettings(
        (UserSettings s) => s.copyWith(dailyGoalMinutes: 30),
      ),
      store.updateSettings((UserSettings s) => s.copyWith(graceSeconds: 10)),
    ]);

    final UserSettings settings = await SettingsRepository(db).get();
    expect(settings.dailyGoalMinutes, 30);
    expect(settings.graceSeconds, 10);
  });
}
