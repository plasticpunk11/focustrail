import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../data/providers.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/plan_item.dart';
import '../../../domain/models/plan_occurrence.dart';
import '../../../domain/models/plan_occurrence_override.dart';
import '../../../domain/models/schedule_date.dart';
import '../../../domain/services/plan_occurrence_expander.dart';
import '../../../domain/services/timeline_layout.dart';
import '../../../l10n/generated/app_localizations.dart';

enum ScheduleViewMode { day, threeDay, week }

@immutable
class ScheduleViewState {
  const ScheduleViewState({
    required this.anchorDate,
    this.mode = ScheduleViewMode.day,
    this.collapseEmpty = true,
    this.expandedHours = const <int>{},
    this.tagFilter = const <String>{},
    this.query = '',
    this.fullscreen = false,
  });

  final DateTime anchorDate;
  final ScheduleViewMode mode;

  /// 默认折叠连续 ≥2 小时的空白段。
  final bool collapseEmpty;

  /// 用户手动展开的空白小时（0..23）。
  final Set<int> expandedHours;
  final Set<String> tagFilter;
  final String query;
  final bool fullscreen;

  int get dayCount => switch (mode) {
    ScheduleViewMode.day => 1,
    ScheduleViewMode.threeDay => 3,
    ScheduleViewMode.week => 7,
  };

  bool get hasFilter => tagFilter.isNotEmpty || query.trim().isNotEmpty;

  ScheduleViewState copyWith({
    DateTime? anchorDate,
    ScheduleViewMode? mode,
    bool? collapseEmpty,
    Set<int>? expandedHours,
    Set<String>? tagFilter,
    String? query,
    bool? fullscreen,
  }) => ScheduleViewState(
    anchorDate: anchorDate ?? this.anchorDate,
    mode: mode ?? this.mode,
    collapseEmpty: collapseEmpty ?? this.collapseEmpty,
    expandedHours: expandedHours ?? this.expandedHours,
    tagFilter: tagFilter ?? this.tagFilter,
    query: query ?? this.query,
    fullscreen: fullscreen ?? this.fullscreen,
  );

  @override
  bool operator ==(Object other) =>
      other is ScheduleViewState &&
      isSameDate(other.anchorDate, anchorDate) &&
      other.mode == mode &&
      other.collapseEmpty == collapseEmpty &&
      setEquals(other.expandedHours, expandedHours) &&
      setEquals(other.tagFilter, tagFilter) &&
      other.query == query &&
      other.fullscreen == fullscreen;

  @override
  int get hashCode => Object.hash(
    anchorDate.year,
    anchorDate.month,
    anchorDate.day,
    mode,
    collapseEmpty,
    Object.hashAllUnordered(expandedHours),
    Object.hashAllUnordered(tagFilter),
    query,
    fullscreen,
  );
}

class ScheduleViewController extends Notifier<ScheduleViewState> {
  @override
  ScheduleViewState build() =>
      ScheduleViewState(anchorDate: dateOnly(ref.watch(clockProvider)()));

  void setMode(ScheduleViewMode mode) {
    if (state.mode == mode) return;
    state = state.copyWith(mode: mode, expandedHours: const <int>{});
  }

  void selectDate(DateTime date) => state = state.copyWith(
    anchorDate: dateOnly(date),
    expandedHours: const <int>{},
  );

  void previous() => selectDate(addDays(state.anchorDate, -state.dayCount));

  void next() => selectDate(addDays(state.anchorDate, state.dayCount));

  void goToday() => selectDate(dateOnly(ref.read(clockProvider)()));

  void setCollapseEmpty(bool value) =>
      state = state.copyWith(collapseEmpty: value);

  void toggleHour(int hour) {
    final Set<int> next = <int>{...state.expandedHours};
    if (!next.remove(hour)) next.add(hour);
    state = state.copyWith(expandedHours: next);
  }

  /// 展开一段折叠空白：把其中每个小时都标记为手动展开。
  void expandSegment(TimelineSegment segment) {
    final Set<int> next = <int>{...state.expandedHours};
    for (int hour = segment.startHour; hour < segment.endHour; hour += 1) {
      next.add(hour);
    }
    state = state.copyWith(expandedHours: next);
  }

  void toggleTag(String tagId) {
    final Set<String> next = <String>{...state.tagFilter};
    if (!next.remove(tagId)) next.add(tagId);
    state = state.copyWith(tagFilter: next);
  }

  void setQuery(String query) => state = state.copyWith(query: query);

  void clearFilters() =>
      state = state.copyWith(tagFilter: const <String>{}, query: '');

  void setFullscreen(bool value) => state = state.copyWith(fullscreen: value);
}

final NotifierProvider<ScheduleViewController, ScheduleViewState>
scheduleViewProvider =
    NotifierProvider<ScheduleViewController, ScheduleViewState>(
      ScheduleViewController.new,
    );

/// 当前「现在」推进（30 秒），只给当前线与焦点卡订阅。
final AutoDisposeStreamProvider<DateTime> scheduleNowProvider =
    StreamProvider.autoDispose<DateTime>((ref) {
      final DateTime Function() clock = ref.watch(clockProvider);
      return Stream<DateTime>.periodic(
        const Duration(seconds: 30),
        (int _) => clock(),
      );
    });

const PlanOccurrenceExpander _expander = PlanOccurrenceExpander();

List<PlanOccurrence> _expand(Ref ref, DateTime start, DateTime end) {
  final List<PlanItem> items =
      ref.watch(planItemsProvider).valueOrNull ?? const <PlanItem>[];
  final List<PlanOccurrenceOverride> overrides =
      ref.watch(planOccurrenceOverridesProvider).valueOrNull ??
      const <PlanOccurrenceOverride>[];
  final List<FocusSession> sessions =
      ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
  return _expander.expand(
    items: items,
    overrides: overrides,
    start: start,
    end: end,
    sessions: sessions,
  );
}

/// 可见日期（升序）。
final Provider<List<DateTime>> scheduleVisibleDatesProvider =
    Provider<List<DateTime>>((ref) {
      final ScheduleViewState view = ref.watch(scheduleViewProvider);
      final DateTime anchor = dateOnly(view.anchorDate);
      return List<DateTime>.generate(
        view.dayCount,
        (int index) => addDays(anchor, index),
        growable: false,
      );
    });

/// 可见范围内的实例（已按标签与搜索过滤）。
final Provider<List<PlanOccurrence>> scheduleVisibleOccurrencesProvider =
    Provider<List<PlanOccurrence>>((ref) {
      final List<DateTime> dates = ref.watch(scheduleVisibleDatesProvider);
      if (dates.isEmpty) return const <PlanOccurrence>[];
      final List<PlanOccurrence> all = _expand(
        ref,
        dates.first,
        addDays(dates.last, 1),
      );
      final ScheduleViewState view = ref.watch(scheduleViewProvider);
      final String query = view.query.trim().toLowerCase();
      final Map<String, FocusTag> tags = <String, FocusTag>{
        for (final FocusTag tag
            in ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[])
          tag.id: tag,
      };
      if (!view.hasFilter) return all;
      return all
          .where((PlanOccurrence occurrence) {
            if (view.tagFilter.isNotEmpty &&
                !view.tagFilter.contains(occurrence.tagId)) {
              return false;
            }
            if (query.isEmpty) return true;
            final String title = occurrence
                .titleFor(tags[occurrence.tagId]?.name, fallback: '')
                .toLowerCase();
            final String notes = (occurrence.notes ?? '').toLowerCase();
            return title.contains(query) || notes.contains(query);
          })
          .toList(growable: false);
    });

/// 周条覆盖的 7 天实例，按日期分组。
///
/// 周条若逐日 watch `scheduleDayOccurrencesProvider`，同一帧内会对
/// planItems+overrides+sessions 全量展开 7 次（叠加主视图共 8 次，
/// A3-schedule-07）。这里一次窗口展开后按日期分组。
final Provider<Map<String, List<PlanOccurrence>>>
scheduleWeekOccurrencesProvider = Provider<Map<String, List<PlanOccurrence>>>((
  ref,
) {
  final DateTime anchor = ref.watch(
    scheduleViewProvider.select((ScheduleViewState state) => state.anchorDate),
  );
  final DateTime weekStart = addDays(
    dateOnly(anchor),
    -(dateOnly(anchor).weekday - 1),
  );
  final List<PlanOccurrence> all = _expand(
    ref,
    weekStart,
    addDays(weekStart, 7),
  );
  final Map<String, List<PlanOccurrence>> byDay =
      <String, List<PlanOccurrence>>{};
  for (final PlanOccurrence occurrence in all) {
    (byDay[dateKey(occurrence.date)] ??= <PlanOccurrence>[]).add(occurrence);
  }
  return byDay;
});

/// 某一具体日期的实例。
final ProviderFamily<List<PlanOccurrence>, DateTime>
scheduleDayOccurrencesProvider =
    Provider.family<List<PlanOccurrence>, DateTime>((ref, DateTime date) {
      final DateTime day = dateOnly(date);
      return _expand(ref, day, addDays(day, 1));
    });

/// 首页今天（保留给首页卡）。
final Provider<List<PlanOccurrence>> todayScheduleOccurrencesProvider =
    Provider<List<PlanOccurrence>>((ref) {
      final DateTime now = ref.watch(clockProvider)();
      return ref.watch(scheduleDayOccurrencesProvider(dateOnly(now)));
    });

/// 下一项未完成的定时安排；没有则回退到第一个未完成项。
PlanOccurrence? pickNextOccurrence(
  List<PlanOccurrence> occurrences,
  DateTime now,
) {
  final int nowMinute = now.hour * 60 + now.minute;
  PlanOccurrence? fallback;
  for (final PlanOccurrence occurrence in occurrences) {
    if (occurrence.isCompleted || occurrence.isSkipped) continue;
    final int? start = occurrence.startMinute;
    if (start == null) {
      fallback ??= occurrence;
      continue;
    }
    if (isSameDate(occurrence.date, now) &&
        start + occurrence.durationMinutes <= nowMinute) {
      continue;
    }
    return occurrence;
  }
  return fallback;
}

/// `HH:mm–HH:mm`；弹性待办显示本地化的「弹性」。
String occurrenceTimeLabel(AppLocalizations l10n, PlanOccurrence occurrence) {
  final int? start = occurrence.startMinute;
  if (start == null) return l10n.scheduleFlexibleLabel;
  return minuteRangeLabel(l10n, start, occurrence.durationMinutes);
}

/// 分钟区间的唯一格式化口径（块卡片 / 网格 / 编辑器共用）。
///
/// 跨午夜时结束时刻标注「次日」，不再出现 `25:30`（原样输出）与
/// `01:30`（取模 24）两种互相矛盾的口径（A3-schedule-10）。
String minuteRangeLabel(AppLocalizations l10n, int startMinute, int duration) {
  final int end = startMinute + duration;
  String two(int value) => value.toString().padLeft(2, '0');
  String hm(int minute) => '${two(minute ~/ 60)}:${two(minute % 60)}';
  final String endLabel = end >= kMinutesPerDay
      ? l10n.scheduleOvernightTime(hm(end - kMinutesPerDay))
      : hm(end);
  return '${hm(startMinute)}–$endLabel';
}
