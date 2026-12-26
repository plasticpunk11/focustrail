import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/services/archive_analytics.dart';
import '../../../domain/support/date_key.dart';
import 'archive_mock_controller.dart';

@immutable
class AnalyticsFilter {
  const AnalyticsFilter({
    this.period = ArchivePeriod.week,
    this.anchorDate,
    this.customRange,
    this.tagFilter = ArchiveAnalytics.allTags,
    this.selectedBarKey,
    this.selectedHeatDayKey,
  });

  /// 日/周/月当前周期为 null；custom 时必须为 null。
  final ArchivePeriod period;
  final DateTime? anchorDate;

  /// 仅 period == custom 时非空。
  final ArchiveDateRange? customRange;
  final String tagFilter;
  final String? selectedBarKey;
  final String? selectedHeatDayKey;

  AnalyticsFilter copyWith({
    ArchivePeriod? period,
    DateTime? anchorDate,
    bool clearAnchorDate = false,
    ArchiveDateRange? customRange,
    bool clearCustomRange = false,
    String? tagFilter,
    String? selectedBarKey,
    bool clearSelectedBarKey = false,
    String? selectedHeatDayKey,
  }) => AnalyticsFilter(
    period: period ?? this.period,
    anchorDate: clearAnchorDate ? null : (anchorDate ?? this.anchorDate),
    customRange: clearCustomRange ? null : (customRange ?? this.customRange),
    tagFilter: tagFilter ?? this.tagFilter,
    selectedBarKey: clearSelectedBarKey
        ? null
        : (selectedBarKey ?? this.selectedBarKey),
    selectedHeatDayKey: selectedHeatDayKey ?? this.selectedHeatDayKey,
  );

  @override
  bool operator ==(Object other) =>
      other is AnalyticsFilter &&
      other.period == period &&
      other.anchorDate == anchorDate &&
      other.customRange == customRange &&
      other.tagFilter == tagFilter &&
      other.selectedBarKey == selectedBarKey &&
      other.selectedHeatDayKey == selectedHeatDayKey;

  @override
  int get hashCode => Object.hash(
    period,
    anchorDate,
    customRange,
    tagFilter,
    selectedBarKey,
    selectedHeatDayKey,
  );
}

class AnalyticsFilterController extends Notifier<AnalyticsFilter> {
  static const ArchiveAnalytics _analytics = ArchiveAnalytics();

  @override
  AnalyticsFilter build() => const AnalyticsFilter();

  DateTime get _now => ref.read(clockProvider)();

  String _defaultHeatKey(
    ArchivePeriod period,
    DateTime? anchorDate,
    ArchiveDateRange? customRange,
    DateTime now,
  ) => dateKey(
    _analytics
        .window(period, now, anchorDate: anchorDate, customRange: customRange)
        .heatmapAnchorDate,
  );

  AnalyticsFilter _withSelection({
    required ArchivePeriod period,
    DateTime? anchorDate,
    ArchiveDateRange? customRange,
  }) {
    final DateTime now = _now;
    return AnalyticsFilter(
      period: period,
      anchorDate: anchorDate,
      customRange: customRange,
      tagFilter: state.tagFilter,
      selectedHeatDayKey: _defaultHeatKey(period, anchorDate, customRange, now),
    );
  }

  /// 切换日/周/月粒度：从自定义切走取 customRange.end 为锚点；包含今天则归一为 null。
  /// 传入 [ArchivePeriod.custom] 时不直接改状态（由 [setCustomRange] 完成）。
  void selectPeriod(ArchivePeriod period) {
    if (period == ArchivePeriod.custom) return;
    final DateTime now = _now;
    final DateTime? previousAnchor = state.period == ArchivePeriod.custom
        ? state.customRange?.end
        : state.anchorDate;
    final DateTime? anchor = ArchiveAnalytics.normalizeAnchor(
      period,
      previousAnchor,
      now,
    );
    state = _withSelection(
      period: period,
      anchorDate: anchor,
      customRange: null,
    );
  }

  /// 确认自定义区间：校验 2–366 天、end ≤ 今天。
  void setCustomRange(ArchiveDateRange range) {
    final DateTime today = dateOnly(_now);
    if (range.start.hour != 0 ||
        range.start.minute != 0 ||
        range.start.second != 0 ||
        range.end.hour != 0 ||
        range.end.minute != 0 ||
        range.end.second != 0) {
      throw ArgumentError('customRange start/end must be dateOnly');
    }
    if (!range.end.isAfter(range.start)) {
      throw ArgumentError('customRange end must be after start');
    }
    if (range.dayCount < ArchiveAnalytics.minCustomDays ||
        range.dayCount > ArchiveAnalytics.maxCustomDays) {
      throw ArgumentError('customRange dayCount out of range');
    }
    if (range.end.isAfter(today)) {
      throw ArgumentError('customRange end must not be after today');
    }
    state = _withSelection(
      period: ArchivePeriod.custom,
      anchorDate: null,
      customRange: range,
    );
  }

  /// 上一周期：日/周/月回退一个完整周期；自定义整体前移 N 天。
  void previousPeriod() {
    final DateTime now = _now;
    if (state.period == ArchivePeriod.custom) {
      final ArchiveDateRange? range = state.customRange;
      if (range == null) return;
      state = _withSelection(
        period: ArchivePeriod.custom,
        customRange: range.shiftDays(-range.dayCount),
      );
      return;
    }
    final DateTime today = dateOnly(now);
    final DateTime anchor = state.anchorDate ?? today;
    final DateTime previous = ArchiveAnalytics.previousAnchor(
      state.period,
      anchor,
      now: now,
    );
    state = _withSelection(
      period: state.period,
      anchorDate: ArchiveAnalytics.normalizeAnchor(state.period, previous, now),
    );
  }

  /// 下一周期：当前周期禁用；自定义整体后移 N 天且不得越过今天。
  void nextPeriod() {
    final DateTime now = _now;
    if (state.period == ArchivePeriod.custom) {
      final ArchiveDateRange? range = state.customRange;
      if (range == null) return;
      final ArchiveDateRange shifted = range.shiftDays(range.dayCount);
      final DateTime today = dateOnly(now);
      if (shifted.end.isAfter(today)) return;
      state = _withSelection(
        period: ArchivePeriod.custom,
        customRange: shifted,
      );
      return;
    }
    final DateTime? anchor = state.anchorDate;
    if (anchor == null) return;
    final DateTime next = ArchiveAnalytics.nextAnchor(
      state.period,
      anchor,
      now: now,
    );
    state = _withSelection(
      period: state.period,
      anchorDate: ArchiveAnalytics.normalizeAnchor(state.period, next, now),
    );
  }

  /// 回到最近周期：日/周/月置 anchorDate=null；自定义退出到当前周。
  void goToCurrent() {
    final ArchivePeriod period = state.period == ArchivePeriod.custom
        ? ArchivePeriod.week
        : state.period;
    state = _withSelection(period: period, anchorDate: null);
  }

  /// 选择器选中日期：按当前日/周/月粒度归一。
  void selectDate(DateTime date) {
    if (state.period == ArchivePeriod.custom) return;
    state = _withSelection(
      period: state.period,
      anchorDate: ArchiveAnalytics.normalizeAnchor(state.period, date, _now),
    );
  }

  void selectTag(String tagId) {
    state = state.copyWith(tagFilter: tagId, clearSelectedBarKey: true);
  }

  void clearTagFilter() {
    state = state.copyWith(
      tagFilter: ArchiveAnalytics.allTags,
      clearSelectedBarKey: true,
    );
  }

  void toggleBar(String barKey) {
    state = state.selectedBarKey == barKey
        ? state.copyWith(clearSelectedBarKey: true)
        : state.copyWith(selectedBarKey: barKey);
  }

  void selectHeatDay(String dateKey) {
    state = state.copyWith(selectedHeatDayKey: dateKey);
  }

  void reset() {
    final DateTime now = _now;
    state = AnalyticsFilter(selectedHeatDayKey: dateKey(now));
  }
}

final NotifierProvider<AnalyticsFilterController, AnalyticsFilter>
analyticsFilterProvider =
    NotifierProvider<AnalyticsFilterController, AnalyticsFilter>(
      AnalyticsFilterController.new,
    );

final Provider<ArchiveAnalyticsData> analyticsDataProvider =
    Provider<ArchiveAnalyticsData>((ref) {
      const ArchiveAnalytics engine = ArchiveAnalytics();
      final AnalyticsFilter filter = ref.watch(analyticsFilterProvider);
      final List<FocusSession> sessions =
          ref.watch(archiveSessionsProvider).valueOrNull ??
          const <FocusSession>[];
      final List<FocusTag> tags =
          ref.watch(archiveTagsProvider).valueOrNull ?? const <FocusTag>[];
      final DateTime now = ref.watch(clockProvider)();

      return engine.buildData(
        sessions: sessions,
        tags: tags,
        period: filter.period,
        anchorDate: filter.anchorDate,
        customRange: filter.customRange,
        tagFilter: filter.tagFilter,
        now: now,
      );
    });
