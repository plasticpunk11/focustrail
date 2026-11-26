import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/app/providers_io.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/seed/demo_seeder.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/shared/map/trail_map.dart';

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

  Future<AppDatabase> pumpArchive(WidgetTester tester) async {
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

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        databaseProvider.overrideWithValue(db),
        catalogProvider.overrideWith((ref) async => catalog),
        clockProvider.overrideWithValue(() => now),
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
    await tester.tap(
      find.descendant(of: find.byType(BottomNav), matching: find.text('足迹')),
    );
    await tester.pumpAndSettle();
    // Phase 7 默认进入「统计洞察」，切到「旅程档案」再断言地图与列表。
    await tester.tap(find.text('旅程档案'));
    await _pumpUntil(tester, () => find.text('世界足迹总览').evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    return db;
  }

  testWidgets('足迹：footprint 地图 + 完成列表 + 回放', (WidgetTester tester) async {
    await pumpArchive(tester);

    final Iterable<TrailMap> maps = tester.widgetList<TrailMap>(
      find.byType(TrailMap),
    );
    expect(
      maps.any((TrailMap map) => map.mode == TrailMapMode.footprint),
      isTrue,
    );
    expect(find.text('已完成旅程 (2)'), findsOneWidget);
    expect(find.text('进行中与搁置旅程 (2)'), findsOneWidget);
    expect(find.text('切回此路'), findsOneWidget);

    // 点击已完成卡片（日期行「抵达」）→ 打开旅程报告覆盖层。
    await tester.tap(find.textContaining('抵达').first);
    await _pumpUntil(
      tester,
      () => find.textContaining('回放进度').evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widgetList<TrailMap>(find.byType(TrailMap))
          .any((TrailMap map) => map.mode == TrailMapMode.replay),
      isTrue,
    );
    expect(find.text('回放轨迹'), findsOneWidget);

    await tester.tap(find.text('回放轨迹'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('重播中'), findsOneWidget);
    await tester.tap(find.text('重播中'));
    await tester.pump(const Duration(milliseconds: 100));

    // P8：旅程报告骨架迁移到 FullscreenPage，返回按钮为稳定 key。
    await tester.tap(find.byKey(const Key('fullscreen-back')));
    await tester.pumpAndSettle();
    expect(find.text('已完成旅程 (2)'), findsOneWidget);
  });

  testWidgets('足迹：搁置路线「切回此路」写回 active', (WidgetTester tester) async {
    final AppDatabase db = await pumpArchive(tester);

    await tester.tap(find.text('切回此路'));
    await tester.pumpAndSettle();

    final List<TrekRow> rows = await db.select(db.treks).get();
    final Map<String, String> statusByRoute = <String, String>{
      for (final TrekRow row in rows) row.routeId: row.status,
    };
    expect(statusByRoute['fuji-yoshida'], TrekStatus.active.wire);
    expect(statusByRoute['wugongshan-classic'], TrekStatus.paused.wire);
  });

  testWidgets('足迹：统计洞察为默认视图且四张图表齐备', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1200);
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
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(BottomNav), matching: find.text('足迹')),
    );
    await tester.pumpAndSettle();

    expect(find.text('统计洞察'), findsOneWidget);
    expect(find.text('周期累计专注'), findsOneWidget);
    expect(find.text('专注时长趋势'), findsOneWidget);
    expect(find.text('近 16 周专注热力图'), findsOneWidget);
    expect(find.text('专注标签时间分布'), findsOneWidget);
    expect(find.text('全天黄金专注时段'), findsOneWidget);

    // 切到「日」→ 出现目标线。
    await tester.tap(find.text('日'));
    await tester.pumpAndSettle();
    expect(find.textContaining('目标线'), findsOneWidget);

    // 切回「周」并按标签筛选。
    await tester.tap(find.text('周'));
    await tester.pumpAndSettle();
    expect(find.text('全部标签'), findsOneWidget);
  });
}
