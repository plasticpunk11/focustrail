import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/data/providers_io.dart'
    show databaseProvider;
import 'package:focustrail_flutter/data/repositories/app_state_repository.dart';
import 'package:focustrail_flutter/data/seed/demo_seeder.dart';
import 'package:focustrail_flutter/domain/models/active_focus_snapshot.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session_spec.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/roam_session_planner.dart';
import 'package:focustrail_flutter/domain/services/roam_session_restorer.dart';
import 'package:focustrail_flutter/features/archive/controller/archive_mock_controller.dart';
import 'package:focustrail_flutter/features/focus_session/controller/focus_session_controller.dart';
import 'package:focustrail_flutter/features/focus_session/ui/focus_session_view.dart';
import 'package:focustrail_flutter/features/schedule/controller/schedule_view_controller.dart';
import 'package:focustrail_flutter/shared/map/focus_extras.dart';
import 'package:focustrail_flutter/shared/map/trail_map.dart';
import 'package:focustrail_flutter/shared/notifications/notification_providers.dart';
import 'package:focustrail_flutter/shared/notifications/notification_service_base.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/catalog_fixture.dart';
import '../../helpers/sqlite_native.dart';
import '../../support/roam_fixtures.dart';

class _RoamHarness {
  _RoamHarness({
    required this.db,
    required this.container,
    required this.catalog,
    required this.advance,
  });

  final AppDatabase db;
  final ProviderContainer container;
  final TrailCatalog catalog;
  final void Function(Duration) advance;
}

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('等待条件超时');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<_RoamHarness> _pumpRoamApp(
  WidgetTester tester, {
  required DateTime start,
  required RoamCatalog roamCatalog,
}) async {
  tester.view.physicalSize = const Size(390, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  DateTime now = start;
  final AppDatabase db = AppDatabase.memory();
  addTearDown(db.close);
  final TrailCatalog catalog = loadCatalogFromDisk();
  await DemoSeeder(
    db: db,
    catalog: catalog,
  ).seed(now: now, hasSeenOnboarding: true);

  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      databaseProvider.overrideWithValue(db),
      catalogProvider.overrideWith((Ref ref) async => catalog),
      clockProvider.overrideWithValue(() => now),
      notificationServiceProvider.overrideWithValue(
        const NoopNotificationService(),
      ),
      scheduleNowProvider.overrideWith(
        (Ref ref) => const Stream<DateTime>.empty(),
      ),
      archiveDevToolsEnabledProvider.overrideWithValue(false),
      roamCatalogProvider.overrideWith((Ref ref) async => roamCatalog),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const FocusTrailApp(),
    ),
  );
  await tester.pumpAndSettle();

  return _RoamHarness(
    db: db,
    container: container,
    catalog: catalog,
    advance: (Duration delta) {
      now = now.add(delta);
    },
  );
}

Future<void> _openRoam(
  WidgetTester tester,
  _RoamHarness harness,
  RoamSessionSpec spec,
) async {
  harness.container
      .read(overlayControllerProvider.notifier)
      .open(RoamSessionOverlay(spec: spec));
  await tester.pump();
  // 等 task 覆盖层入场动画结束（周期计时器在跑，不能用 pumpAndSettle）。
  await tester.pump(const Duration(milliseconds: 700));
}

Future<void> _walk(WidgetTester tester, _RoamHarness harness, int ticks) async {
  for (int i = 0; i < ticks; i += 1) {
    harness.advance(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));
  }
}

FocusSessionState _stateOf(
  _RoamHarness harness,
  RoamSessionSpec spec,
  RoamGraph graph, {
  ActiveFocusSnapshot? restoredSnapshot,
}) {
  final FocusSessionArgs args = FocusSessionArgs(
    route: spec.route,
    catalog: harness.catalog,
    config: spec.config,
    restoredSnapshot: restoredSnapshot,
    roamSpec: spec,
    roamGraph: graph,
  );
  return harness.container.read(focusSessionControllerProvider(args));
}

DepartureConfig _config({int minutes = 5}) => DepartureConfig(
  durationMinutes: minutes,
  timerMode: TimerMode.countdown,
  tagId: 'tag-work',
  ambientSound: AmbientSoundType.none,
  ambientMix: const AmbientMixLevels(),
  focusModeSync: false,
  demoSpeedMultiplier: 60,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  final RoamPlace place = testRoamPlace();
  final RoamGraph graph = testRoamGraph();
  final RoamCatalog roamCatalog = RoamCatalog(
    places: <RoamPlace>[place],
    graphs: <String, RoamGraph>{place.id: graph},
  );

  testWidgets('漫游专注页：HUD / 暂停 / 路过 toast / 走超延伸 / 倒计时到点 / 结束落库', (
    WidgetTester tester,
  ) async {
    final _RoamHarness harness = await _pumpRoamApp(
      tester,
      start: DateTime(2026, 12, 27, 10),
      roamCatalog: roamCatalog,
    );
    final DepartureConfig config = _config(minutes: 5);
    final RoamSessionSpec spec = const RoamSessionPlanner().plan(
      place: place,
      graph: graph,
      config: config,
      seed: 'session-seed',
    );
    await _openRoam(tester, harness, spec);

    // 顶部：地点名 + 漫游中；HUD：计时 + 已漫游里程；无终点/进度/剩余里程。
    expect(find.byType(FocusSessionView), findsOneWidget);
    expect(find.text('测试'), findsWidgets);
    expect(find.text('漫游中'), findsWidgets);
    expect(find.text('已漫游 0 m'), findsOneWidget);
    Finder inSession(Finder finder) =>
        find.descendant(of: find.byType(FocusSessionView), matching: finder);
    expect(inSession(find.textContaining('下一站')), findsNothing);
    expect(inSession(find.textContaining('终点')), findsNothing);
    expect(inSession(find.textContaining('剩余')), findsNothing);
    expect(inSession(find.textContaining('%')), findsNothing);
    expect(inSession(find.textContaining('冲刺')), findsNothing);

    TrailMap map = tester.widget<TrailMap>(find.byType(TrailMap));
    expect(map.mode, TrailMapMode.focus);
    expect(map.roamMode, isTrue);
    expect(map.roamZoom, roamZoomForRadius(place.radiusM));
    expect(map.cameraFollowPaused, isFalse);
    expect(map.walkedMeters, 0);

    // 暂停：冻结计时与相机，显示漫游暂停文案。
    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    expect(find.text('已暂停漫游'), findsOneWidget);
    map = tester.widget<TrailMap>(find.byType(TrailMap));
    expect(map.cameraFollowPaused, isTrue);
    await _walk(tester, harness, 2);
    expect(find.text('已漫游 0 m'), findsOneWidget);

    // 恢复：继续走。
    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    expect(find.text('已暂停漫游'), findsNothing);
    map = tester.widget<TrailMap>(find.byType(TrailMap));
    expect(map.cameraFollowPaused, isFalse);

    // 60×：4 tick = 1s 真实 = 60s 有效 = 100m。
    await _walk(tester, harness, 4);
    expect(find.text('已漫游 100 m'), findsOneWidget);
    FocusSessionState state = _stateOf(harness, spec, graph);
    expect(state.roamEncounters, isNotEmpty);
    expect(state.encounterToastTitle, isNotNull);
    expect(find.textContaining('路过 ·'), findsOneWidget);
    final Set<String> triggeredIds = state.roamEncounters
        .map((RoamEncounter e) => e.poiId)
        .toSet();
    expect(triggeredIds.length, state.roamEncounters.length);

    // toast 3.5s 自动消失。
    await tester.pump(const Duration(milliseconds: 3500));
    expect(find.textContaining('路过 ·'), findsNothing);

    // 走到 5 分钟目标（20 tick = 500m）：到点提示可继续/结束。
    await _walk(tester, harness, 16);
    expect(find.text('已漫游 5 分钟'), findsOneWidget);
    expect(find.text('继续漫游'), findsOneWidget);
    expect(find.text('结束漫游'), findsOneWidget);
    await tester.tap(find.text('继续漫游'));
    await tester.pump();
    expect(find.text('已漫游 5 分钟'), findsNothing);

    // 继续走超预生成路线（32 tick = 800m）：从当前节点延伸，不自动结算。
    await _walk(tester, harness, 12);
    state = _stateOf(harness, spec, graph);
    expect(state.roamRoute, isNotNull);
    expect(state.roamRoute!.distanceM, greaterThan(spec.roamRoute.distanceM));
    expect(
      state.roamRoute!.coordinates.length,
      greaterThan(spec.roamRoute.coordinates.length),
    );
    expect(
      harness.container.read(overlayControllerProvider).top,
      isA<RoamSessionOverlay>(),
    );
    map = tester.widget<TrailMap>(find.byType(TrailMap));
    expect(map.route!.coordinates.length, state.roamRoute!.coordinates.length);
    expect(map.walkedMeters, greaterThan(spec.distanceMeters));
    expect(
      state.roamEncounters.map((RoamEncounter e) => e.poiId).toSet().length,
      state.roamEncounters.length,
    );

    // 任意点结束：确认 → 占位结算 → 落库 roam_sessions / trek / session。
    final int encountersBeforeFinish = state.roamEncounters.length;
    await tester.tap(find.byKey(const Key('focus-end')));
    await tester.pump();
    expect(find.text('结束这次漫游？'), findsOneWidget);
    await tester.tap(find.byKey(const Key('focus-settle-confirm')));
    await _pumpUntil(
      tester,
      () =>
          harness.container.read(overlayControllerProvider).top
              is RoamSettleOverlay,
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const Key('roam-settle-title')), findsOneWidget);
    expect(find.byKey(const Key('roam-settle-place-name')), findsOneWidget);
    expect(find.text('测试'), findsWidgets);

    final RoamSettleOverlay settle =
        harness.container.read(overlayControllerProvider).top!
            as RoamSettleOverlay;
    expect(settle.session.placeId, 'test');
    expect(settle.session.seed, 'session-seed');
    expect(settle.session.routeId, spec.routeId);
    expect(settle.session.distanceM, greaterThan(spec.distanceMeters));
    expect(settle.session.encounters, hasLength(encountersBeforeFinish));
    expect(settle.session.routeSnapshotJson, isNotNull);
    expect(settle.session.timerMode, TimerMode.countdown.wire);
    expect(settle.session.durationMinutes, 5);

    final List<RoamSessionRow> roamRows = await harness.db
        .select(harness.db.roamSessions)
        .get();
    expect(roamRows, hasLength(1));
    expect(roamRows.single.routeId, spec.routeId);
    expect(roamRows.single.placeId, 'test');
    expect(roamRows.single.distanceM, closeTo(settle.session.distanceM, 1e-6));

    final List<TrekRow> treks = await harness.db.select(harness.db.treks).get();
    final TrekRow roamTrek = treks.firstWhere(
      (TrekRow t) => t.routeId == spec.routeId,
    );
    expect(roamTrek.status, TrekStatus.finished.wire);
    expect(roamTrek.walkedMeters, closeTo(settle.session.distanceM, 1e-6));
    expect(roamTrek.finishedAt, isNotNull);

    final List<FocusSessionRow> sessions = await harness.db
        .select(harness.db.focusSessions)
        .get();
    expect(
      sessions.where((FocusSessionRow s) => s.routeId == spec.routeId),
      hasLength(1),
    );
    final AppStateData appState = await AppStateRepository(harness.db).get();
    expect(appState.activeFocusSnapshot, isNull);

    await tester.tap(find.byKey(const Key('roam-settle-back-home')));
    await tester.pumpAndSettle();
    expect(harness.container.read(overlayControllerProvider).isEmpty, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('快照恢复：退出后从首页恢复，轨迹 / 里程 / 已触发 encounter 一致', (
    WidgetTester tester,
  ) async {
    final _RoamHarness harness = await _pumpRoamApp(
      tester,
      start: DateTime(2026, 12, 27, 11),
      roamCatalog: roamCatalog,
    );
    final DepartureConfig config = _config(minutes: 15);
    final RoamSessionSpec spec = const RoamSessionPlanner().plan(
      place: place,
      graph: graph,
      config: config,
      seed: 'restore-seed',
    );
    await _openRoam(tester, harness, spec);

    // 走 2s 真实 = 200m，触发 encounter 并保存快照。
    await _walk(tester, harness, 8);
    final FocusSessionState before = _stateOf(harness, spec, graph);
    expect(before.sessionMeters, closeTo(200, 1e-6));
    expect(before.roamEncounters, isNotEmpty);
    final List<RoamEncounter> savedEncounters = List<RoamEncounter>.of(
      before.roamEncounters,
    );
    final List<LatLngPoint> savedCoordinates = List<LatLngPoint>.of(
      before.roamRoute!.coordinates,
    );

    final ActiveFocusSnapshot? snapshot = (await AppStateRepository(
      harness.db,
    ).get()).activeFocusSnapshot;
    expect(snapshot, isNotNull);
    expect(snapshot!.isRoam, isTrue);
    expect(snapshot.placeId, 'test');
    expect(snapshot.seed, 'restore-seed');
    expect(snapshot.routeId, spec.routeId);
    expect(snapshot.roamWalkedMeters, closeTo(200, 1e-6));
    expect(snapshot.routeSnapshotJson, isNotNull);
    expect(snapshot.encounters, hasLength(savedEncounters.length));
    expect(snapshot.visitedEdgeIds, spec.roamRoute.edgeIds);
    expect(snapshot.currentNodeId, spec.roamRoute.nodeIds.last);

    // 退出（杀进程等价）：关闭覆盖层，快照保留。
    harness.container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pumpAndSettle();
    expect(harness.container.read(overlayControllerProvider).isEmpty, isTrue);

    // 首页出现恢复卡（漫游快照走 RoamRouteResolver + RoamSessionRestorer）。
    await _pumpUntil(
      tester,
      () => find.textContaining('检测到未结算专注').evaluate().isNotEmpty,
    );
    expect(find.textContaining('测试 · 漫游'), findsOneWidget);
    expect(find.text('恢复计时'), findsOneWidget);

    // 领域层恢复一致性：坐标 / encounter 与退出前一致。
    final RoamSessionSpec? restoredSpec = const RoamSessionRestorer().restore(
      place: place,
      graph: graph,
      snapshot: snapshot,
    );
    expect(restoredSpec, isNotNull);
    expect(restoredSpec!.routeId, spec.routeId);
    expect(restoredSpec.roamRoute.coordinates, savedCoordinates);
    expect(
      restoredSpec.roamRoute.encounters.map((RoamEncounterSeed e) => e.poiId),
      spec.roamRoute.encounters.map((RoamEncounterSeed e) => e.poiId),
    );

    // 首页恢复入口 → 漫游专注页，里程 / encounter 一致且不重播 toast。
    await tester.tap(find.text('恢复计时'));
    await _pumpUntil(
      tester,
      () =>
          harness.container.read(overlayControllerProvider).top
              is RoamSessionOverlay,
    );
    await tester.pump(const Duration(milliseconds: 700));
    final RoamSessionOverlay overlay =
        harness.container.read(overlayControllerProvider).top!
            as RoamSessionOverlay;
    expect(overlay.spec.routeId, spec.routeId);
    expect(find.text('已漫游 200 m'), findsOneWidget);
    expect(find.textContaining('路过 ·'), findsNothing);
    final FocusSessionState restoredState = _stateOf(
      harness,
      overlay.spec,
      graph,
      restoredSnapshot: snapshot,
    );
    expect(restoredState.sessionMeters, closeTo(200, 1e-6));
    expect(
      restoredState.roamEncounters.map((RoamEncounter e) => e.poiId).toList(),
      savedEncounters.map((RoamEncounter e) => e.poiId).toList(),
    );
    expect(restoredState.roamRoute!.coordinates, savedCoordinates);

    // 恢复后继续走：里程继续累加，不重算旧 encounter。
    await _walk(tester, harness, 4);
    expect(find.text('已漫游 300 m'), findsOneWidget);
    final FocusSessionState after = _stateOf(
      harness,
      overlay.spec,
      graph,
      restoredSnapshot: snapshot,
    );
    expect(
      after.roamEncounters.map((RoamEncounter e) => e.poiId).toSet().length,
      after.roamEncounters.length,
    );
    expect(
      after.roamEncounters.length,
      greaterThanOrEqualTo(savedEncounters.length),
    );

    harness.container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
