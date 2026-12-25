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
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/features/archive/controller/archive_mock_controller.dart';
import 'package:focustrail_flutter/features/archive/ui/widgets/archive_heatmap_card.dart';
import 'package:focustrail_flutter/features/archive/ui/widgets/archive_range_filter.dart';
import 'package:focustrail_flutter/features/archive/ui/widgets/archive_trend_card.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/catalog_fixture.dart';
import '../../helpers/sqlite_native.dart';

FocusSession _workSession({DateTime? endedAt}) {
  final DateTime ended = endedAt ?? DateTime(2026, 11, 21, 9);
  return FocusSession(
    id: 'sess-test',
    trekId: 'trek-test',
    routeId: 'wugongshan-classic',
    startedAt: ended
        .subtract(const Duration(minutes: 30))
        .toUtc()
        .toIso8601String(),
    endedAt: ended.toUtc().toIso8601String(),
    effectiveSeconds: 1800,
    metersEarned: 3000,
    pauseSeconds: 0,
    distractSeconds: 0,
    distractCount: 0,
    convertRate: ConvertRate.rate100,
    tagId: 'tag-work',
    timerMode: TimerMode.countdown,
  );
}

Future<ProviderContainer> _pumpArchive(
  WidgetTester tester, {
  List<FocusSession>? sessionsOverride,
  bool activeTrekNull = false,
}) async {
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
      if (sessionsOverride != null)
        sessionsProvider.overrideWith(
          (ref) => Stream<List<FocusSession>>.value(sessionsOverride),
        ),
      if (activeTrekNull) activeTrekProvider.overrideWithValue(null),
      // 本文件只覆盖统计展示口径，不挂开发者模拟数据浮层。
      archiveDevToolsEnabledProvider.overrideWithValue(false),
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
  await tester.tap(find.byKey(const ValueKey<String>('nav-tab-archive')));
  await tester.pumpAndSettle();
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('默认进入专注分析，四张图表齐备，旧内容移除', (WidgetTester tester) async {
    await _pumpArchive(tester);

    expect(find.text('专注数据'), findsOneWidget);
    expect(find.text('专注分析'), findsOneWidget);
    expect(find.text('全部标签'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('archive-range-day')),
      findsOneWidget,
    );
    expect(find.text('专注趋势'), findsOneWidget);
    expect(find.text('坚持日历'), findsOneWidget);
    expect(find.text('专注标签'), findsOneWidget);
    expect(find.text('专注时段'), findsOneWidget);
    expect(find.text('查看记录'), findsOneWidget);

    expect(find.text('统计洞察'), findsNothing);
    expect(find.text('旅程档案'), findsNothing);
    expect(find.text('世界足迹总览'), findsNothing);

    final ArchiveRangeFilter filter = tester.widget<ArchiveRangeFilter>(
      find.byType(ArchiveRangeFilter),
    );
    expect(filter.range, StatsRange.week);
    expect(filter.tagFilter, 'all');

    final ArchiveHeatmapCard heatmap = tester.widget<ArchiveHeatmapCard>(
      find.byType(ArchiveHeatmapCard),
    );
    expect(heatmap.heatmap.columns, hasLength(16));
    expect(
      heatmap.heatmap.columns.every((List<dynamic> c) => c.length == 7),
      isTrue,
    );
  });

  testWidgets('日/月/年切换后标题与数据范围变化，热力图保持 16 列', (WidgetTester tester) async {
    await _pumpArchive(tester);

    await tester.tap(find.byKey(const ValueKey<String>('archive-range-day')));
    await tester.pumpAndSettle();
    expect(find.text('今日专注'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('archive-range-month')));
    await tester.pumpAndSettle();
    expect(find.text('本月专注'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('archive-range-year')));
    await tester.pumpAndSettle();
    expect(find.text('今年专注'), findsOneWidget);

    final ArchiveHeatmapCard heatmap = tester.widget<ArchiveHeatmapCard>(
      find.byType(ArchiveHeatmapCard),
    );
    expect(heatmap.heatmap.columns, hasLength(16));
  });

  testWidgets('趋势柱可选中并更新明细文案', (WidgetTester tester) async {
    await _pumpArchive(tester);

    expect(find.textContaining('轻触柱条查看时段明细'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('archive-trend-2026-11-16')),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('轻触柱条查看时段明细'), findsNothing);
    final ArchiveTrendCard trend = tester.widget<ArchiveTrendCard>(
      find.byType(ArchiveTrendCard),
    );
    expect(trend.selectedBarKey, '2026-11-16');
  });

  testWidgets('标签胶囊选中，标签行切换回全部', (WidgetTester tester) async {
    await _pumpArchive(tester);

    await tester.tap(
      find.byKey(const ValueKey<String>('archive-tag-tag-study')),
    );
    await tester.pumpAndSettle();
    ArchiveRangeFilter filter = tester.widget<ArchiveRangeFilter>(
      find.byType(ArchiveRangeFilter),
    );
    expect(filter.tagFilter, 'tag-study');

    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('archive-tag-row-tag-study')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('archive-tag-row-tag-study')),
    );
    await tester.pumpAndSettle();
    filter = tester.widget<ArchiveRangeFilter>(find.byType(ArchiveRangeFilter));
    expect(filter.tagFilter, 'all');
  });

  testWidgets('查看记录打开本期 Sheet，关闭按钮可关闭', (WidgetTester tester) async {
    await _pumpArchive(tester);

    await tester.tap(find.byKey(const ValueKey<String>('archive-records')));
    await tester.pumpAndSettle();
    expect(find.text('本周专注记录'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('archive-records-close')),
    );
    await tester.pumpAndSettle();
    expect(find.text('本周专注记录'), findsNothing);
  });

  testWidgets('点击热力格打开该日记录 Sheet', (WidgetTester tester) async {
    await _pumpArchive(tester);

    final Finder cell = find.byKey(
      const ValueKey<String>('archive-heat-2026-11-21'),
    );
    await tester.ensureVisible(cell);
    await tester.pumpAndSettle();
    await tester.tap(cell);
    await tester.pumpAndSettle();

    expect(find.text('11月21日专注记录'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('archive-records-close')),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('完全无会话显示开始专注，有活跃路线时打开出发配置', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(
      tester,
      sessionsOverride: const <FocusSession>[],
    );

    expect(find.text('从一段专注开始'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('archive-empty-action')),
    );
    await tester.pumpAndSettle();

    expect(
      container.read(overlayControllerProvider).top,
      isA<DepartureConfigOverlay>(),
    );
  });

  testWidgets('完全无会话且无活跃路线时跳转探索页', (WidgetTester tester) async {
    await _pumpArchive(
      tester,
      sessionsOverride: const <FocusSession>[],
      activeTrekNull: true,
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('archive-empty-action')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('explore-search-capsule')), findsOneWidget);
  });

  testWidgets('筛选无结果时显示清除筛选，清除后恢复卡片', (WidgetTester tester) async {
    await _pumpArchive(
      tester,
      sessionsOverride: <FocusSession>[_workSession()],
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('archive-tag-tag-study')),
    );
    await tester.pumpAndSettle();
    expect(find.text('当前筛选暂无记录'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('archive-empty-action')),
    );
    await tester.pumpAndSettle();
    expect(find.text('专注趋势'), findsOneWidget);
    final ArchiveRangeFilter filter = tester.widget<ArchiveRangeFilter>(
      find.byType(ArchiveRangeFilter),
    );
    expect(filter.tagFilter, 'all');
  });

  testWidgets('有历史但当前范围无记录时显示范围空态', (WidgetTester tester) async {
    await _pumpArchive(
      tester,
      sessionsOverride: <FocusSession>[
        _workSession(endedAt: DateTime(2026, 9, 1, 9)),
      ],
    );

    expect(find.text('这个时间段还没有专注记录'), findsOneWidget);
    expect(find.text('从一段专注开始'), findsNothing);
    expect(find.text('当前筛选暂无记录'), findsNothing);
  });
}
