import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/derived_providers.dart';
import '../../../app/providers.dart';
import '../../../core/clock.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/analytics_engine.dart';

/// 足迹页顶部子视图（对齐 Web `ArchiveView` 的 `stats | treks` 分段切换）。
enum ArchiveSubView {
  stats('统计洞察'),
  treks('旅程档案');

  const ArchiveSubView(this.label);

  final String label;
}

class ArchiveSubViewController extends Notifier<ArchiveSubView> {
  @override
  ArchiveSubView build() => ArchiveSubView.stats;

  void select(ArchiveSubView value) => state = value;
}

final NotifierProvider<ArchiveSubViewController, ArchiveSubView>
archiveSubViewProvider =
    NotifierProvider<ArchiveSubViewController, ArchiveSubView>(
      ArchiveSubViewController.new,
    );

/// 分析面板的瞬态筛选（范围 / 标签 / 选中的热力格与趋势柱）。
@immutable
class AnalyticsFilter {
  const AnalyticsFilter({
    this.range = StatsRange.week,
    this.tagFilter = AnalyticsEngine.allTags,
    this.selectedDateKey,
    this.selectedBarKey,
  });

  final StatsRange range;
  final String tagFilter;
  final String? selectedDateKey;
  final String? selectedBarKey;

  AnalyticsFilter copyWith({
    StatsRange? range,
    String? tagFilter,
    String? selectedDateKey,
    String? selectedBarKey,
    bool clearSelectedDateKey = false,
    bool clearSelectedBarKey = false,
  }) => AnalyticsFilter(
    range: range ?? this.range,
    tagFilter: tagFilter ?? this.tagFilter,
    selectedDateKey: clearSelectedDateKey
        ? null
        : (selectedDateKey ?? this.selectedDateKey),
    selectedBarKey: clearSelectedBarKey
        ? null
        : (selectedBarKey ?? this.selectedBarKey),
  );

  @override
  bool operator ==(Object other) =>
      other is AnalyticsFilter &&
      other.range == range &&
      other.tagFilter == tagFilter &&
      other.selectedDateKey == selectedDateKey &&
      other.selectedBarKey == selectedBarKey;

  @override
  int get hashCode =>
      Object.hash(range, tagFilter, selectedDateKey, selectedBarKey);
}

class AnalyticsFilterController extends Notifier<AnalyticsFilter> {
  @override
  AnalyticsFilter build() => const AnalyticsFilter();

  void selectRange(StatsRange range) {
    state = state.copyWith(range: range, clearSelectedBarKey: true);
  }

  void selectTag(String tagId) {
    state = state.copyWith(
      tagFilter: tagId,
      clearSelectedDateKey: true,
      clearSelectedBarKey: true,
    );
  }

  void toggleCell(String dateKey) {
    state = state.selectedDateKey == dateKey
        ? state.copyWith(clearSelectedDateKey: true)
        : state.copyWith(selectedDateKey: dateKey);
  }

  void toggleBar(String barKey) {
    state = state.selectedBarKey == barKey
        ? state.copyWith(clearSelectedBarKey: true)
        : state.copyWith(selectedBarKey: barKey);
  }
}

final NotifierProvider<AnalyticsFilterController, AnalyticsFilter>
analyticsFilterProvider =
    NotifierProvider<AnalyticsFilterController, AnalyticsFilter>(
      AnalyticsFilterController.new,
    );

/// 一次分析面板渲染所需的全部派生数据（口径见附录 C.6）。
@immutable
class AnalyticsData {
  const AnalyticsData({
    required this.summary,
    required this.heatmapColumns,
    required this.trendBars,
    required this.tagBreakdown,
    required this.hourly,
    required this.maxTrendMinutes,
    required this.maxHourMinutes,
    this.selectedDateKey,
  });

  final AnalyticsSummary summary;
  final List<List<HeatmapCell>> heatmapColumns;
  final List<TrendBarItem> trendBars;
  final List<TagBreakdownItem> tagBreakdown;
  final HourlyDistribution hourly;
  final int maxTrendMinutes;
  final int maxHourMinutes;
  final String? selectedDateKey;

  HeatmapCell? get selectedCell {
    for (final List<HeatmapCell> column in heatmapColumns) {
      for (final HeatmapCell cell in column) {
        if (cell.dateKey == selectedDateKey) return cell;
      }
    }
    return null;
  }
}

/// 便捷构造：把筛选条件代入引擎（UI 不自行推导统计口径）。
final Provider<AnalyticsData> analyticsDataProvider = Provider<AnalyticsData>((
  ref,
) {
  const AnalyticsEngine engine = AnalyticsEngine();
  final AnalyticsFilter filter = ref.watch(analyticsFilterProvider);
  final List<FocusSession> sessions =
      ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
  final List<FocusTag> tags =
      ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
  final Map<String, int> daily = ref.watch(dailyMinutesByDateProvider);
  final UserSettings settings =
      ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
  final DateTime now = ref.watch(clockProvider)();

  final List<TrendBarItem> trendBars = engine.buildTrendBars(
    sessions: sessions,
    dailyMinutesByDate: daily,
    range: filter.range,
    tagFilter: filter.tagFilter,
    now: now,
  );
  final HourlyDistribution hourly = engine.buildHourlyDistribution(
    sessions: sessions,
    range: filter.range,
    tagFilter: filter.tagFilter,
    now: now,
  );

  int maxTrendMinutes = settings.dailyGoalMinutes <= 0
      ? 60
      : settings.dailyGoalMinutes;
  if (maxTrendMinutes < 30) maxTrendMinutes = 30;
  for (final TrendBarItem bar in trendBars) {
    if (bar.minutes > maxTrendMinutes) maxTrendMinutes = bar.minutes;
  }

  int maxHourMinutes = 15;
  for (final HourlyBucket bucket in hourly.buckets) {
    if (bucket.minutes > maxHourMinutes) maxHourMinutes = bucket.minutes;
  }

  final AnalyticsData data = AnalyticsData(
    summary: engine.buildSummary(
      sessions: sessions,
      range: filter.range,
      tagFilter: filter.tagFilter,
      now: now,
    ),
    heatmapColumns: engine.buildHeatmapGrid(
      sessions: sessions,
      dailyMinutesByDate: daily,
      focusTags: tags,
      tagFilter: filter.tagFilter,
      now: now,
    ),
    trendBars: trendBars,
    tagBreakdown: engine.buildTagBreakdown(
      sessions: sessions,
      focusTags: tags,
      range: filter.range,
      now: now,
    ),
    hourly: hourly,
    maxTrendMinutes: maxTrendMinutes,
    maxHourMinutes: maxHourMinutes,
    selectedDateKey: filter.selectedDateKey,
  );
  return data;
});
