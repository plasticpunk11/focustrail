import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/repositories/app_state_repository.dart';
import 'package:focustrail_flutter/data/store/io_focus_store.dart';
import 'package:focustrail_flutter/data/store/web_focus_store.dart';
import 'package:focustrail_flutter/data/store/web_memory_state.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/roam_session_spec.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/settlement_result.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/services/focus_settlement.dart';
import 'package:focustrail_flutter/domain/services/focus_store.dart';
import 'package:focustrail_flutter/domain/services/roam_session_planner.dart';

import '../helpers/catalog_fixture.dart';
import '../helpers/sqlite_native.dart';
import '../support/roam_fixtures.dart';

DepartureConfig _config() => const DepartureConfig(
  durationMinutes: 25,
  timerMode: TimerMode.countdown,
  tagId: 'tag-work',
  ambientSound: AmbientSoundType.none,
  ambientMix: AmbientMixLevels(),
  focusModeSync: true,
  demoSpeedMultiplier: 1,
);

/// 两端结算的可比数值快照：忽略 id 里的时间戳，只比业务口径。
Map<String, Object?> _snapshot(SettlementResult r) => <String, Object?>{
  'effectiveSeconds': r.session.effectiveSeconds,
  'metersEarned': r.session.metersEarned,
  'pauseSeconds': r.session.pauseSeconds,
  'distractSeconds': r.session.distractSeconds,
  'distractCount': r.session.distractCount,
  'tagId': r.session.tagId,
  'prevWalkedMeters': r.prevWalkedMeters,
  'newWalkedMeters': r.newWalkedMeters,
  'justFinished': r.justFinished,
  'overflowMeters': r.overflowMeters,
  'milestoneCount': r.newlyHitMilestones.length,
  'roamDistance': r.roamSession?.distanceM,
  'roamPlaceId': r.roamSession?.placeId,
  'roamSeed': r.roamSession?.seed,
  'roamEncounters': r.roamSession?.encounters.length,
  'roamTimerMode': r.roamSession?.timerMode,
  'roamDurationMinutes': r.roamSession?.durationMinutes,
  'roamRouteSnapshot': r.roamSession?.routeSnapshotJson,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  late TrailCatalog catalog;
  late Route route;
  final DateTime now = DateTime(2026, 11, 21, 10, 30);

  setUp(() {
    catalog = loadCatalogFromDisk();
    route = catalog.requireRoute('wugongshan-classic');
  });

  Future<SettlementResult> settleOnIo(SettlementRequest request) async {
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    await db.ensureSingletonRows();
    await AppStateRepository(
      db,
    ).resetUserState(streakDays: 0, lastActiveDate: '');
    final IoFocusStore store = IoFocusStore(
      db: db,
      catalog: () async => catalog,
    );
    return store.settle(request, now: now);
  }

  Future<SettlementResult> settleOnWeb(SettlementRequest request) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final WebMemoryAppState appState = container.read(
      webMemoryAppStateProvider.notifier,
    );
    final WebMemorySettings settings = container.read(
      webMemorySettingsProvider.notifier,
    );
    // 对齐 IO 初始口径：Web 默认 demo(streak=5)，这里显式归零。
    appState.applySettlement(streakDays: 0, lastActiveDate: '');
    final WebFocusStore store = WebFocusStore(
      catalog: catalog,
      appState: appState,
      settings: settings,
    );
    return store.settle(request, now: now);
  }

  SettlementRequest requestFor({
    double effectiveSeconds = 600,
    bool abandoned = false,
  }) => SettlementRequest(
    route: route,
    config: _config(),
    effectiveSeconds: effectiveSeconds,
    pauseSeconds: 12,
    distractSeconds: 30,
    distractCount: 1,
    startedAtIso: now
        .subtract(const Duration(minutes: 10))
        .toUtc()
        .toIso8601String(),
    abandoned: abandoned,
  );

  test('常规结算：IO 与 Web 数值口径一致', () async {
    final SettlementRequest request = requestFor();
    final SettlementResult io = await settleOnIo(request);
    final SettlementResult web = await settleOnWeb(request);
    expect(_snapshot(web), _snapshot(io));
  });

  test('放弃且按比例折算：IO 与 Web 数值口径一致', () async {
    final SettlementRequest request = requestFor(
      effectiveSeconds: 100,
      abandoned: true,
    );
    final SettlementResult io = await settleOnIo(request);
    final SettlementResult web = await settleOnWeb(request);
    expect(_snapshot(web), _snapshot(io));
  });

  test('漫游结算：IO 与 Web 数值与 roam_sessions 口径一致', () async {
    final RoamSessionSpec spec = const RoamSessionPlanner().plan(
      place: testRoamPlace(),
      graph: testRoamGraph(),
      config: _config(),
      seed: 'parity-seed',
    );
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
    final SettlementRequest request = SettlementRequest(
      route: spec.route,
      config: spec.config,
      effectiveSeconds: 720,
      sessionMeters: 1200,
      pauseSeconds: 12,
      distractSeconds: 30,
      distractCount: 1,
      startedAtIso: now
          .subtract(const Duration(minutes: 12))
          .toUtc()
          .toIso8601String(),
      roam: RoamSettlementInfo(
        placeId: spec.placeId,
        seed: spec.seed,
        graphVersion: spec.graphVersion,
        algorithmVersion: spec.algorithmVersion,
        encounters: encounters,
        routeSnapshotJson: spec.routeSnapshotJson,
        walkedMeters: 1200,
      ),
    );

    final SettlementResult io = await settleOnIo(request);
    final SettlementResult web = await settleOnWeb(request);
    expect(_snapshot(web), _snapshot(io));
    expect(io.justFinished, isFalse);
    expect(io.newWalkedMeters, 1200);
    expect(io.overflowMeters, 0);
    expect(io.roamSession, isNotNull);
    expect(web.roamSession, isNotNull);
    expect(web.roamSession!.encounters, io.roamSession!.encounters);
    expect(
      web.roamSession!.routeSnapshotJson,
      io.roamSession!.routeSnapshotJson,
    );
    expect(web.roamSession!.trekId, web.session.trekId);
    expect(io.roamSession!.trekId, io.session.trekId);
  });

  test('漫游结算：IO 与 Web 都写入 roam_sessions 并可订阅 / 幂等 upsert', () async {
    final RoamSessionSpec spec = const RoamSessionPlanner().plan(
      place: testRoamPlace(),
      graph: testRoamGraph(),
      config: _config(),
      seed: 'parity-store-seed',
    );
    final SettlementRequest request = SettlementRequest(
      route: spec.route,
      config: spec.config,
      effectiveSeconds: 300,
      sessionMeters: 500,
      pauseSeconds: 0,
      distractSeconds: 0,
      distractCount: 0,
      startedAtIso: now
          .subtract(const Duration(minutes: 5))
          .toUtc()
          .toIso8601String(),
      roam: RoamSettlementInfo(
        placeId: spec.placeId,
        seed: spec.seed,
        graphVersion: spec.graphVersion,
        algorithmVersion: spec.algorithmVersion,
        encounters: const <RoamEncounter>[],
        routeSnapshotJson: spec.routeSnapshotJson,
        walkedMeters: 500,
      ),
    );

    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    await db.ensureSingletonRows();
    final IoFocusStore ioStore = IoFocusStore(
      db: db,
      catalog: () async => catalog,
    );
    final SettlementResult ioResult = await ioStore.settle(request, now: now);
    final List<RoamSession> ioRows = await ioStore.watchRoamSessions().first;
    expect(ioRows, hasLength(1));
    expect(ioRows.single.id, ioResult.roamSession!.id);
    expect(ioRows.single.distanceM, 500);

    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final WebMemoryAppState appState = container.read(
      webMemoryAppStateProvider.notifier,
    );
    final WebMemorySettings settings = container.read(
      webMemorySettingsProvider.notifier,
    );
    final WebFocusStore webStore = WebFocusStore(
      catalog: catalog,
      appState: appState,
      settings: settings,
    );
    final SettlementResult webResult = await webStore.settle(request, now: now);
    final List<RoamSession> webRows = await webStore.watchRoamSessions().first;
    expect(webRows, hasLength(1));
    expect(webRows.single.id, webResult.roamSession!.id);
    expect(webRows.single.distanceM, ioRows.single.distanceM);
    expect(webRows.single.encounters, ioRows.single.encounters);
    expect(webRows.single.routeSnapshotJson, ioRows.single.routeSnapshotJson);
    expect(webRows.single.timerMode, ioRows.single.timerMode);

    final RoamSession s = ioRows.single;
    final RoamSession updated = RoamSession(
      id: s.id,
      routeId: s.routeId,
      placeId: s.placeId,
      seed: s.seed,
      graphVersion: s.graphVersion,
      algorithmVersion: s.algorithmVersion,
      startedAt: s.startedAt,
      endedAt: s.endedAt,
      distanceM: 640,
      effectiveSeconds: s.effectiveSeconds,
      durationMinutes: s.durationMinutes,
      timerMode: s.timerMode,
      encounters: s.encounters,
      journalPageId: s.journalPageId,
      trekId: s.trekId,
      sessionId: s.sessionId,
      routeSnapshotJson: s.routeSnapshotJson,
    );
    await ioStore.saveRoamSession(updated);
    await webStore.saveRoamSession(updated);
    final List<RoamSession> ioAfter = await ioStore.watchRoamSessions().first;
    final List<RoamSession> webAfter = await webStore.watchRoamSessions().first;
    expect(ioAfter, hasLength(1));
    expect(webAfter, hasLength(1));
    expect(ioAfter.single.distanceM, 640);
    expect(webAfter.single.distanceM, 640);
  });

  group('共享纯函数', () {
    Trek trek(String id, TrekStatus status) => Trek(
      id: id,
      routeId: route.id,
      status: status,
      walkedMeters: 0,
      focusSecondsTotal: 0,
      distractionCount: 0,
      abandonCount: 0,
      startedAt: '',
      updatedAt: '',
      hitMilestoneIndices: const <int>[0],
    );

    test('findTargetTrek：active 优先于 paused', () {
      final List<Trek> treks = <Trek>[
        trek('p1', TrekStatus.paused),
        trek('a1', TrekStatus.active),
      ];
      expect(findTargetTrek(treks, route.id)?.id, 'a1');
    });

    test('findTargetTrek：无 active 时取第一个 paused', () {
      final List<Trek> treks = <Trek>[
        trek('p1', TrekStatus.paused),
        trek('p2', TrekStatus.paused),
      ];
      expect(findTargetTrek(treks, route.id)?.id, 'p1');
    });

    test('findTargetTrek：无匹配返回 null', () {
      expect(
        findTargetTrek(<Trek>[trek('a1', TrekStatus.active)], 'other'),
        isNull,
      );
    });

    test('paidRouteIds：仅非免费路线', () {
      final Set<String> paid = paidRouteIds(catalog.routes);
      for (final Route r in catalog.routes) {
        expect(
          paid.contains(r.id),
          r.priceType != RoutePriceType.free,
          reason: '路线 ${r.id} 的付费归类',
        );
      }
    });
  });
}
