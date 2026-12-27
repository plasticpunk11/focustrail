import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/features/explore/controller/explore_controller.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/app_harness.dart';
import '../../support/roam_fixtures.dart';

RoamCatalog _realCatalog() {
  final List<RoamPlace> places = loadRoamPlacesFromDisk();
  return RoamCatalog(
    places: places,
    graphs: <String, RoamGraph>{
      for (final RoamPlace place in places)
        place.id: loadRoamGraphFromDisk(place),
    },
  );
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('探索页漫游入口：2D 高亮 → 地点卡 → 出发配置 → 漫游会话入口', (
    WidgetTester tester,
  ) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      overrides: <Override>[
        roamCatalogProvider.overrideWith((Ref ref) async => _realCatalog()),
      ],
    );
    final ProviderContainer container = harness.container;

    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-explore')));
    await _pumpUntil(
      tester,
      () =>
          find.byKey(const Key('explore-search-capsule')).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();

    // 2D 离线示意层可见漫游地点高亮（琥珀标记 + 地点名）。
    expect(find.byKey(const Key('roam-marker-paris')), findsOneWidget);
    expect(find.byKey(const Key('roam-marker-kyoto')), findsOneWidget);
    expect(find.byKey(const Key('roam-marker-gulangyu')), findsOneWidget);

    // 搜索面板：漫游地点分区 + 地点卡（名称/区域/手记/最佳时段/预计时长）。
    await tester.tap(find.byKey(const Key('explore-search-capsule')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('roam-places-section-title')), findsOneWidget);
    expect(find.byKey(const Key('roam-place-card-paris')), findsOneWidget);
    expect(find.byKey(const Key('roam-place-card-kyoto')), findsOneWidget);
    expect(find.text('玛黑区 · 塞纳河左岸'), findsOneWidget);
    expect(find.text('最佳时段：清晨或傍晚'), findsOneWidget);
    expect(find.text('预计 5–90 分钟'), findsWidgets);

    // 点击地点卡 → 选中 + 打开地点卡抽屉（与路线选中互斥）。
    await tester.tap(find.byKey(const Key('roam-place-card-paris')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('roam-place-sheet-name')), findsOneWidget);
    expect(find.text('巴黎'), findsWidgets);
    expect(
      container.read(exploreControllerProvider).selectedRoamPlaceId,
      'paris',
    );
    expect(container.read(exploreControllerProvider).selectedRouteId, isNull);

    // 地点卡 → 出发配置。
    await tester.tap(find.byKey(const Key('roam-place-start')));
    await tester.pumpAndSettle();
    expect(
      container.read(overlayControllerProvider).top,
      isA<RoamDepartureConfigOverlay>(),
    );
    expect(find.byKey(const Key('roam-departure-place-name')), findsOneWidget);
    expect(find.text('无目的地 · 沿真实街道漫游'), findsOneWidget);

    // 出发配置 → 漫游会话入口（占位）。
    await tester.tap(find.byKey(const Key('departure-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('departure-launch')));
    await _pumpUntil(
      tester,
      () => container.read(overlayControllerProvider).top is RoamSessionOverlay,
    );
    await tester.pump();
    final RoamSessionOverlay session =
        container.read(overlayControllerProvider).top! as RoamSessionOverlay;
    expect(session.spec.placeId, 'paris');
    expect(session.spec.routeId, startsWith('roam:paris:'));
    expect(find.byKey(const Key('roam-walked-distance')), findsOneWidget);
    expect(find.text('漫游中'), findsWidgets);

    container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pumpAndSettle();
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);

    // 再次打开搜索面板：横向滚动可见鼓浪屿，再滚回点击京都地点卡 → 地点卡抽屉。
    await tester.tap(find.byKey(const Key('explore-search-capsule')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('roam-places-list')),
      const Offset(-400, 0),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('roam-place-card-gulangyu')), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('roam-places-list')),
      const Offset(400, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('roam-place-card-kyoto')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('roam-place-sheet-name')), findsOneWidget);
    expect(find.text('京都'), findsWidgets);
    expect(
      container.read(exploreControllerProvider).selectedRoamPlaceId,
      'kyoto',
    );
    await tester.tap(find.byKey(const Key('roam-place-close')));
    await tester.pumpAndSettle();

    // 选中路线会清掉漫游选中态。
    await tester.tap(find.byKey(const Key('explore-search-capsule')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('route-row-wugongshan-classic')));
    await tester.pumpAndSettle();
    expect(
      container.read(exploreControllerProvider).selectedRouteId,
      'wugongshan-classic',
    );
    expect(
      container.read(exploreControllerProvider).selectedRoamPlaceId,
      isNull,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
