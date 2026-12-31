import 'dart:ui' show Tristate;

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
import 'package:focustrail_flutter/domain/services/archive_analytics.dart';
import 'package:focustrail_flutter/features/archive/controller/archive_controller.dart';
import 'package:focustrail_flutter/features/archive/controller/archive_mock_controller.dart';
import 'package:focustrail_flutter/features/archive/ui/widgets/archive_header.dart';
import 'package:focustrail_flutter/features/archive/ui/widgets/archive_heatmap_card.dart';
import 'package:focustrail_flutter/features/archive/ui/widgets/archive_hourly_card.dart';
import 'package:focustrail_flutter/features/archive/ui/widgets/archive_period_filter.dart';
import 'package:focustrail_flutter/features/archive/ui/widgets/archive_trend_card.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/catalog_fixture.dart';
import '../../helpers/sqlite_native.dart';

FocusSession _workSession({DateTime? endedAt, String tagId = 'tag-work'}) {
  final DateTime ended = endedAt ?? DateTime(2026, 11, 21, 9);
  return FocusSession(
    id: 'sess-${ended.millisecondsSinceEpoch}-$tagId',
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
    tagId: tagId,
    timerMode: TimerMode.countdown,
  );
}

Future<ProviderContainer> _pumpArchive(
  WidgetTester tester, {
  List<FocusSession>? sessionsOverride,
  bool activeTrekNull = false,
  double textScaleFactor = 1,
}) async {
  tester.view.physicalSize = const Size(390, 1000);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScaleFactor;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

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

Future<void> _scrollToAndTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('默认进入足迹，页头不重复 Tab 标题，三项分段无「年」「自定义」，头部显示当前时间', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _pumpArchive(tester);

    expect(
      find.descendant(
        of: find.byType(ArchiveHeader),
        matching: find.text('足迹'),
      ),
      findsNothing,
    );
    expect(find.text('专注数据'), findsNothing);
    expect(find.text('专注分析'), findsNothing);
    expect(find.text('全部标签'), findsNothing);
    expect(find.text('年'), findsNothing);
    expect(find.text('自定义'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('archive-range-trigger')),
        matching: find.textContaining('本周'),
      ),
      findsOneWidget,
    );

    final ArchivePeriodFilter filter = tester.widget<ArchivePeriodFilter>(
      find.byType(ArchivePeriodFilter),
    );
    expect(ArchivePeriodFilter.options, <ArchivePeriod>[
      ArchivePeriod.day,
      ArchivePeriod.week,
      ArchivePeriod.month,
    ]);
    expect(filter.period, ArchivePeriod.week);
    expect(container.read(analyticsFilterProvider).tagFilter, 'all');
    expect(find.textContaining('本周专注'), findsOneWidget);
    expect(find.textContaining('较上周同期'), findsOneWidget);
    expect(find.text('专注节奏'), findsOneWidget);
    expect(find.text('时间去向'), findsOneWidget);
    expect(find.text('长期坚持'), findsOneWidget);
    expect(find.text('坚持日历'), findsOneWidget);
    expect(find.text('专注时段'), findsOneWidget);
    expect(find.textContaining('查看这'), findsOneWidget);

    final ArchiveHeatmapCard heatmap = tester.widget<ArchiveHeatmapCard>(
      find.byType(ArchiveHeatmapCard),
    );
    expect(heatmap.heatmap.columns, hasLength(16));
  });

  testWidgets('日/月切换无年选项，日视图隐藏时段卡，回到按钮生效', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(tester);

    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-range-day')),
    );
    expect(find.text('今日专注'), findsOneWidget);
    expect(container.read(analyticsFilterProvider).period, ArchivePeriod.day);
    expect(find.byType(ArchiveHourlyCard), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('archive-range-trigger')),
        matching: find.textContaining('今天'),
      ),
      findsOneWidget,
    );

    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-range-month')),
    );
    expect(find.text('本月专注'), findsOneWidget);
    expect(find.byType(ArchiveHourlyCard), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('archive-range-trigger')),
        matching: find.textContaining('本月'),
      ),
      findsOneWidget,
    );

    expect(
      find.byKey(const ValueKey<String>('archive-range-year')),
      findsNothing,
    );
  });

  testWidgets('头部时间入口：选择过去周期并快捷回到本周', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(tester);

    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-range-trigger')),
    );
    expect(find.text('选择一周'), findsOneWidget);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-day-2026-11-12')),
    );
    expect(
      container.read(analyticsFilterProvider).anchorDate,
      DateTime(2026, 11, 12),
    );
    expect(find.textContaining('11月9日—15日'), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('archive-range-trigger')),
        matching: find.text('11月9日—15日'),
      ),
      findsOneWidget,
    );

    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-range-trigger')),
    );
    await _scrollToAndTap(tester, find.text('本周'));
    expect(container.read(analyticsFilterProvider).anchorDate, isNull);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('archive-range-trigger')),
        matching: find.textContaining('本周'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('周期选择器：选日 / 选周 / 选月并归一当前周期', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(tester);
    final Finder trigger = find.byKey(
      const ValueKey<String>('archive-range-trigger'),
    );

    await _scrollToAndTap(tester, trigger);
    expect(find.text('选择一周'), findsOneWidget);
    // Sheet 内可直接切换粒度。
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-mode-month')),
    );
    expect(find.text('选择月份'), findsOneWidget);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-mode-week')),
    );
    expect(find.text('选择一周'), findsOneWidget);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-day-2026-11-12')),
    );
    expect(
      container.read(analyticsFilterProvider).anchorDate,
      DateTime(2026, 11, 12),
    );
    expect(
      find.descendant(of: trigger, matching: find.text('11月9日—15日')),
      findsOneWidget,
    );

    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-range-day')),
    );
    await _scrollToAndTap(tester, trigger);
    expect(find.text('选择日期'), findsOneWidget);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-day-2026-11-19')),
    );
    expect(
      container.read(analyticsFilterProvider).anchorDate,
      DateTime(2026, 11, 19),
    );

    // 切到当前月归一为 null；月选择器「当前月返回今天」，故锚点日号为今天 21 日。
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-range-month')),
    );
    expect(container.read(analyticsFilterProvider).anchorDate, isNull);
    await _scrollToAndTap(tester, trigger);
    expect(find.text('选择月份'), findsOneWidget);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-month-2026-10')),
    );
    expect(
      container.read(analyticsFilterProvider).anchorDate,
      DateTime(2026, 10, 21),
    );
    expect(
      find.descendant(of: trigger, matching: find.text('2026年10月')),
      findsOneWidget,
    );

    // 过去月再选月时保持锚点日号。
    await _scrollToAndTap(tester, trigger);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-month-2026-9')),
    );
    expect(
      container.read(analyticsFilterProvider).anchorDate,
      DateTime(2026, 9, 21),
    );
  });

  testWidgets('头部时间入口：取消保持原周期，确认自定义区间并切回周', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(tester);
    final Finder trigger = find.byKey(
      const ValueKey<String>('archive-range-trigger'),
    );

    await _scrollToAndTap(tester, trigger);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-mode-custom')),
    );
    expect(find.text('选择日期区间'), findsOneWidget);
    // 取消（barrier 点击）：保持原周分段。
    await tester.tapAt(const Offset(195, 5));
    await tester.pumpAndSettle();
    expect(container.read(analyticsFilterProvider).period, ArchivePeriod.week);

    await _scrollToAndTap(tester, trigger);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-mode-custom')),
    );
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-last-7')),
    );
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-confirm')),
    );
    expect(
      container.read(analyticsFilterProvider).period,
      ArchivePeriod.custom,
    );
    expect(
      container.read(analyticsFilterProvider).customRange,
      ArchiveDateRange(
        start: DateTime(2026, 11, 15),
        end: DateTime(2026, 11, 21),
      ),
    );
    expect(find.textContaining('较前 7 天'), findsOneWidget);
    expect(
      find.descendant(of: trigger, matching: find.text('11月15日—11月21日')),
      findsOneWidget,
    );

    // 切回周：锚点取自定义结束日，若所在周包含今天则归一为当前周。
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-range-week')),
    );
    expect(container.read(analyticsFilterProvider).period, ArchivePeriod.week);
    expect(container.read(analyticsFilterProvider).anchorDate, isNull);
    expect(
      find.descendant(of: trigger, matching: find.textContaining('本周')),
      findsOneWidget,
    );
  });

  testWidgets('自定义区间选择器：两击选范围、重选、上限与最少天数提示', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(tester);

    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-range-trigger')),
    );
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-mode-custom')),
    );
    final Finder start = find.byKey(
      const ValueKey<String>('archive-picker-day-2026-11-03'),
    );
    final Finder end = find.byKey(
      const ValueKey<String>('archive-picker-day-2026-11-17'),
    );
    await _scrollToAndTap(tester, start);
    // 点已选开始日不产生 1 天区间。
    await _scrollToAndTap(tester, start);
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey<String>('archive-picker-confirm')),
          )
          .flagsCollection
          .isEnabled,
      Tristate.isFalse,
    );
    // 第二击早于开始日 → 以该日重新开始。
    await _scrollToAndTap(tester, end);
    await _scrollToAndTap(tester, start);
    await _scrollToAndTap(tester, end);
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey<String>('archive-picker-confirm')),
          )
          .flagsCollection
          .isEnabled,
      Tristate.isTrue,
    );
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-confirm')),
    );
    expect(
      container.read(analyticsFilterProvider).customRange,
      ArchiveDateRange(
        start: DateTime(2026, 11, 3),
        end: DateTime(2026, 11, 17),
      ),
    );

    Future<void> moveMonths(int count) async {
      final ValueKey<String> key = ValueKey<String>(
        count < 0 ? 'archive-picker-prev' : 'archive-picker-next',
      );
      for (int i = 0; i < count.abs(); i += 1) {
        await tester.tap(find.byKey(key));
        await tester.pumpAndSettle();
      }
    }

    // 366 天边界：正好 366 天可确认，367 天提示并禁用确认。
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-range-trigger')),
    );
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-reselect')),
    );
    await moveMonths(-12);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-day-2025-11-21')),
    );
    await moveMonths(12);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-day-2026-11-21')),
    );
    expect(find.text('最多选择 366 天'), findsNothing);
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey<String>('archive-picker-confirm')),
          )
          .flagsCollection
          .isEnabled,
      Tristate.isTrue,
    );

    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-reselect')),
    );
    await moveMonths(-12);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-day-2025-11-20')),
    );
    await moveMonths(12);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-picker-day-2026-11-21')),
    );
    expect(find.text('最多选择 366 天'), findsOneWidget);
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey<String>('archive-picker-confirm')),
          )
          .flagsCollection
          .isEnabled,
      Tristate.isFalse,
    );
  });

  testWidgets('自定义 2 天隐藏时段卡，3 天及以上显示时段卡', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(tester);

    container
        .read(analyticsFilterProvider.notifier)
        .setCustomRange(
          ArchiveDateRange(
            start: DateTime(2026, 11, 20),
            end: DateTime(2026, 11, 21),
          ),
        );
    await tester.pumpAndSettle();
    expect(find.byType(ArchiveHourlyCard), findsNothing);

    container
        .read(analyticsFilterProvider.notifier)
        .setCustomRange(
          ArchiveDateRange(
            start: DateTime(2026, 11, 19),
            end: DateTime(2026, 11, 21),
          ),
        );
    await tester.pumpAndSettle();
    expect(find.byType(ArchiveHourlyCard), findsOneWidget);
  });

  testWidgets('标签筛选唯一入口、筛选状态条与清除', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(tester);

    expect(
      find.byKey(const ValueKey<String>('archive-tag-tag-study')),
      findsNothing,
    );
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-tag-row-tag-study')),
    );
    expect(container.read(analyticsFilterProvider).tagFilter, 'tag-study');
    expect(find.textContaining('只看「'), findsOneWidget);
    expect(find.textContaining('已筛选「'), findsOneWidget);
    expect(find.text('时间去向'), findsOneWidget);

    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-filter-clear')),
    );
    expect(container.read(analyticsFilterProvider).tagFilter, 'all');
    expect(find.textContaining('只看「'), findsNothing);
  });

  testWidgets('趋势柱选中更新 meta，日历选中与查看记录打开当日 Sheet', (WidgetTester tester) async {
    await _pumpArchive(tester);

    expect(find.textContaining('最投入'), findsOneWidget);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-trend-2026-11-16')),
    );
    final ArchiveTrendCard trend = tester.widget<ArchiveTrendCard>(
      find.byType(ArchiveTrendCard),
    );
    expect(trend.selectedBarKey, '2026-11-16');

    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-heat-2026-11-19')),
    );
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-heat-view-records')),
    );
    expect(find.text('11月19日专注记录'), findsOneWidget);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-records-close')),
    );
  });

  testWidgets('查看本期记录 Sheet 按日分组并可关闭', (WidgetTester tester) async {
    await _pumpArchive(tester);

    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-records')),
    );
    expect(find.text('本周专注记录'), findsOneWidget);
    expect(find.textContaining('段'), findsWidgets);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-records-close')),
    );
    expect(find.text('本周专注记录'), findsNothing);
  });

  testWidgets('首次使用隐藏筛选，有活跃路线时打开出发配置', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(
      tester,
      sessionsOverride: const <FocusSession>[],
    );

    expect(find.text('从第一段专注开始'), findsOneWidget);
    expect(find.byType(ArchivePeriodFilter), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('archive-range-trigger')),
      findsNothing,
    );
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-empty-action')),
    );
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

    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-empty-action')),
    );
    expect(find.byKey(const Key('explore-search-capsule')), findsOneWidget);
  });

  testWidgets('范围空态可查看最近记录并切到日粒度，筛选空可清除筛选', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(
      tester,
      sessionsOverride: <FocusSession>[
        _workSession(endedAt: DateTime(2026, 9, 1, 9)),
      ],
    );

    expect(find.text('本周还没有专注记录'), findsOneWidget);
    expect(find.text('从第一段专注开始'), findsNothing);
    expect(find.text('长期坚持'), findsOneWidget);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-empty-action')),
    );
    expect(container.read(analyticsFilterProvider).period, ArchivePeriod.day);
    expect(
      container.read(analyticsFilterProvider).anchorDate,
      DateTime(2026, 9, 1),
    );
  });

  testWidgets('筛选空态清除后恢复卡片', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(
      tester,
      sessionsOverride: <FocusSession>[_workSession()],
    );

    // 在本周期无记录的标签筛选（例如从含该标签的更大区间切到本周）。
    container.read(analyticsFilterProvider.notifier).selectTag('tag-study');
    await tester.pumpAndSettle();
    expect(find.textContaining('没有「'), findsOneWidget);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-empty-action')),
    );
    expect(container.read(analyticsFilterProvider).tagFilter, 'all');
    expect(find.text('专注节奏'), findsOneWidget);
  });

  testWidgets('自定义区间空态「查看最近记录」切到日粒度定位', (WidgetTester tester) async {
    final ProviderContainer container = await _pumpArchive(
      tester,
      sessionsOverride: <FocusSession>[
        _workSession(endedAt: DateTime(2026, 9, 1, 9)),
      ],
    );
    container
        .read(analyticsFilterProvider.notifier)
        .setCustomRange(
          ArchiveDateRange(
            start: DateTime(2026, 10, 1),
            end: DateTime(2026, 10, 10),
          ),
        );
    await tester.pumpAndSettle();
    expect(find.text('所选区间还没有专注记录'), findsOneWidget);
    await _scrollToAndTap(
      tester,
      find.byKey(const ValueKey<String>('archive-empty-action')),
    );
    expect(container.read(analyticsFilterProvider).period, ArchivePeriod.day);
    expect(
      container.read(analyticsFilterProvider).anchorDate,
      DateTime(2026, 9, 1),
    );
  });

  testWidgets('2.0× 字号不溢出', (WidgetTester tester) async {
    await _pumpArchive(tester, textScaleFactor: 2.0);
    expect(tester.takeException(), isNull);
  });
}
