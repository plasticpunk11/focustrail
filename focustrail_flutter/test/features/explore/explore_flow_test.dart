import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers_io.dart';
import 'package:focustrail_flutter/data/seed/demo_seeder.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/support/format.dart';
import 'package:focustrail_flutter/features/explore/controller/explore_controller.dart';
import 'package:focustrail_flutter/shared/map/trail_map.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/catalog_fixture.dart';
import '../../helpers/sqlite_native.dart';

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 15),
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
  setUpAll(configureTestSqlite);

  testWidgets('探索：搜索 / 筛选 / 轮播 → 详情 → 出发配置', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final DateTime now = DateTime(2026, 11, 21, 10);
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
        catalogProvider.overrideWith((ref) async => catalog),
        clockProvider.overrideWithValue(() => now),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-explore')));
    await _pumpUntil(
      tester,
      () =>
          find.byKey(const Key('explore-search-capsule')).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();

    expect(find.byType(TrailMap), findsOneWidget);
    expect(
      find.byKey(const Key('route-row-wugongshan-classic')),
      findsNothing,
      reason: '首屏不常驻路线列表（地图优先）',
    );

    // 打开搜索面板：区域 chips + 结果计数 + 路线结果行。
    await tester.tap(find.byKey(const Key('explore-search-capsule')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('explore-search')), findsOneWidget);
    expect(
      find.byKey(const Key('route-row-wugongshan-classic')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('explore-result-count')), findsOneWidget);

    // 搜索过滤。
    await tester.enterText(find.byKey(const Key('explore-search')), '富士');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('route-row-fuji-yoshida')), findsOneWidget);
    expect(find.byKey(const Key('route-row-wugongshan-classic')), findsNothing);

    // 清空搜索。
    await tester.enterText(find.byKey(const Key('explore-search')), '');
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('route-row-wugongshan-classic')),
      findsOneWidget,
    );

    // 筛选抽屉：中国境内路线数随目录扩容变化（现为 8 条），从目录推导。
    await tester.tap(find.byKey(const Key('explore-filter-button')));
    await tester.pumpAndSettle();
    expect(find.text('筛选与图例'), findsOneWidget);
    await tester.tap(find.text('中国境内'));
    await tester.pumpAndSettle();
    final int chinaCount = catalog.routes
        .where((route) => route.resolvedCountryCode == 'CN')
        .length;
    final String viewRoutesLabel = '查看 $chinaCount 条路线';
    expect(find.text(viewRoutesLabel), findsOneWidget);
    await tester.tap(find.text(viewRoutesLabel));
    await tester.pumpAndSettle();
    expect(find.text('筛选 (1)'), findsOneWidget);

    // 结果行 → 关闭面板 → 选中 → 内联气泡 → 详情。
    await tester.tap(find.byKey(const Key('route-row-wugongshan-classic')));
    await tester.pumpAndSettle();
    expect(
      container.read(exploreControllerProvider).selectedRouteId,
      'wugongshan-classic',
    );
    expect(
      find.byKey(const Key('route-bubble-wugongshan-classic')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('route-bubble-wugongshan-classic')));
    await _pumpUntil(
      tester,
      () => find.byKey(const Key('route-detail-start')).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();
    // P1 重设计：双单位指标 + 机制说明 + 进度卡前置 + 剖面条（free 路线已解锁）。
    final double focusSeconds =
        catalog.requireRoute('wugongshan-classic').totalMeters /
        kMetersPerFocusMinute *
        60;
    expect(
      find.text('需专注 ${formatDurationCompact(focusSeconds)}'),
      findsOneWidget,
    );
    expect(find.textContaining('专注 1 分钟，前进 100 米'), findsOneWidget);
    expect(find.textContaining('累计爬升'), findsOneWidget);
    expect(find.textContaining('难度'), findsOneWidget);
    expect(find.text('你的旅程'), findsOneWidget);
    expect(find.textContaining('下一站'), findsWidgets);
    expect(find.text('你在这里'), findsOneWidget);
    expect(find.text('继续徒步 · 已走 9.80 km'), findsOneWidget);

    await tester.drag(
      find.byKey(const Key('route-detail-scroll')),
      const Offset(0, -460),
    );
    await tester.pumpAndSettle();
    expect(find.text('路线轨迹'), findsOneWidget);

    final List<TrailMap> maps = tester
        .widgetList<TrailMap>(find.byType(TrailMap))
        .toList();
    expect(
      maps.where((TrailMap map) => map.active).length,
      1,
      reason: '同一时刻只允许一个活跃地图实例',
    );

    await tester.tap(find.byKey(const Key('route-detail-start')));
    await _pumpUntil(
      tester,
      () => find.byKey(const Key('departure-close')).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('departure-close')), findsOneWidget);

    // 关闭出发配置（departure-close 只关出发层）→ 详情 → 探索。
    await tester.tap(find.byKey(const Key('departure-close')));
    await tester.pumpAndSettle();
    expect(container.read(overlayControllerProvider).isEmpty, isFalse);
    await tester.tap(find.byKey(const Key('route-detail-back')));
    await tester.pumpAndSettle();
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('探索：免费版 3 条搁置上限提示', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final DateTime now = DateTime(2026, 11, 21, 10);
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    final TrailCatalog catalog = loadCatalogFromDisk();
    await DemoSeeder(
      db: db,
      catalog: catalog,
    ).seed(now: now, hasSeenOnboarding: true);

    // 再选 2 条搁置路线，凑满 3 条上限（demo 已有 fuji 一条）。
    await db
        .into(db.treks)
        .insert(
          TreksCompanion.insert(
            id: 'trek-limit-1',
            routeId: 'xiangshan-loop',
            status: TrekStatus.paused.wire,
            walkedMeters: 1000,
            focusSecondsTotal: 600,
            distractionCount: 0,
            abandonCount: 0,
            startedAt: now.toUtc().toIso8601String(),
            updatedAt: now.toUtc().toIso8601String(),
          ),
        );
    await db
        .into(db.treks)
        .insert(
          TreksCompanion.insert(
            id: 'trek-limit-2',
            routeId: 'xiangshan-loop',
            status: TrekStatus.paused.wire,
            walkedMeters: 1000,
            focusSecondsTotal: 600,
            distractionCount: 0,
            abandonCount: 0,
            startedAt: now.toUtc().toIso8601String(),
            updatedAt: now.toUtc().toIso8601String(),
          ),
        );

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        databaseProvider.overrideWithValue(db),
        catalogProvider.overrideWith((ref) async => catalog),
        clockProvider.overrideWithValue(() => now),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await tester.pumpAndSettle();
    container
        .read(overlayControllerProvider.notifier)
        .open(const RouteDetailOverlay(routeId: 'yubeng-trek'));
    await _pumpUntil(
      tester,
      () => find.byKey(const Key('route-detail-start')).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();

    // 免费策略（ADR-0011）：付费路线也直接可开始，不再出现解锁入口。
    expect(find.textContaining('解锁此路线'), findsNothing);
    expect(find.text('开始徒步此路线'), findsOneWidget);

    container
        .read(overlayControllerProvider.notifier)
        .closeIfContains<RouteDetailOverlay>();
    await tester.pumpAndSettle();

    container
        .read(overlayControllerProvider.notifier)
        .open(const RouteDetailOverlay(routeId: 'camino-frances'));
    await _pumpUntil(tester, () => find.text('开始徒步此路线').evaluate().isNotEmpty);
    await tester.pumpAndSettle();

    // 免费策略（ADR-0011）：3 条搁置上限取消，直接进入出发配置。
    await tester.tap(find.byKey(const Key('route-detail-start')));
    await tester.pumpAndSettle();
    expect(find.textContaining('免费版最多同时搁置 3 条路线'), findsNothing);
    expect(find.byKey(const Key('departure-close')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump(const Duration(milliseconds: 10));
  });
}
