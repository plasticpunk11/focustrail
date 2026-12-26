import 'package:flutter/widgets.dart';

import '../../../domain/models/focus_tag.dart';
import '../../../domain/services/archive_analytics.dart';
import '../../../domain/support/format.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n/focus_tag_label.dart' show builtInTagLabel;

String archivePeriodName(AppLocalizations l10n, ArchivePeriod period) =>
    switch (period) {
      ArchivePeriod.day => l10n.archiveCurrentToday,
      ArchivePeriod.week => l10n.archiveCurrentWeek,
      ArchivePeriod.month => l10n.archiveCurrentMonth,
      ArchivePeriod.custom => l10n.archiveCustomPeriodTab,
    };

String archivePeriodShortLabel(AppLocalizations l10n, ArchivePeriod period) =>
    switch (period) {
      ArchivePeriod.day => l10n.archiveRangeDay,
      ArchivePeriod.week => l10n.archiveRangeWeek,
      ArchivePeriod.month => l10n.archiveRangeMonth,
      ArchivePeriod.custom => l10n.archiveCustomPeriodTab,
    };

String archiveWeekdayFull(AppLocalizations l10n, DateTime date) =>
    switch (date.weekday) {
      DateTime.monday => l10n.archiveWeekdayMondayFull,
      DateTime.tuesday => l10n.archiveWeekdayTuesdayFull,
      DateTime.wednesday => l10n.archiveWeekdayWednesdayFull,
      DateTime.thursday => l10n.archiveWeekdayThursdayFull,
      DateTime.friday => l10n.archiveWeekdayFridayFull,
      DateTime.saturday => l10n.archiveWeekdaySaturdayFull,
      DateTime.sunday => l10n.archiveWeekdaySundayFull,
      _ => '',
    };

String archiveMonthName(AppLocalizations l10n, DateTime date) =>
    l10n.archiveMonthShort(date);

String archiveYearMonthName(AppLocalizations l10n, DateTime date) =>
    l10n.archiveYearMonth(date);

String archiveMediumDate(AppLocalizations l10n, DateTime date) =>
    l10n.archiveDateMedium(date);

String archiveDateMedium(AppLocalizations l10n, DateTime date) =>
    archiveMediumDate(l10n, date);

String archiveDateFull(AppLocalizations l10n, DateTime date) =>
    l10n.archiveFullDate(date);

String archiveDateLabel(BuildContext context, String dateKey) {
  final DateTime? date = DateTime.tryParse(dateKey);
  if (date == null) return dateKey;
  return archiveDateMedium(AppLocalizations.of(context), date);
}

String archiveMonthLabel(AppLocalizations l10n, String dateKey) {
  final DateTime? date = DateTime.tryParse(dateKey);
  if (date == null) return '';
  return l10n.archiveMonthShort(date);
}

String archiveDayRangeLabel(
  AppLocalizations l10n,
  DateTime start,
  DateTime end, {
  required DateTime today,
  bool fullEnd = false,
}) {
  final String startText = start.year == today.year
      ? l10n.archiveDateMedium(start)
      : l10n.archiveFullDate(start);
  final bool sameMonth = start.year == end.year && start.month == end.month;
  final String endText = !fullEnd && sameMonth && end.year == today.year
      ? l10n.archiveDayOnly(end.day)
      : (end.year == today.year
            ? l10n.archiveDateMedium(end)
            : l10n.archiveFullDate(end));
  return l10n.archiveDayRange(startText, endText);
}

/// 周期按钮展示标签；所有年份规则见计划 §3.2。
String archiveRangeLabel(BuildContext context, ArchiveRangeWindow window) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final DateTime today = window.today;
  String dated(DateTime date) => date.year == today.year
      ? l10n.archiveDateMedium(date)
      : l10n.archiveFullDate(date);

  switch (window.period) {
    case ArchivePeriod.day:
      final DateTime day = window.anchorDate ?? window.start;
      final String date = '${dated(day)} ${archiveWeekdayFull(l10n, day)}';
      return window.isCurrent
          ? l10n.archivePeriodDot(l10n.archiveCurrentToday, date)
          : date;
    case ArchivePeriod.week:
      final DateTime weekStart = window.start;
      final DateTime weekEnd = DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day + 6,
      );
      final String range = archiveDayRangeLabel(
        l10n,
        weekStart,
        weekEnd,
        today: today,
        fullEnd: weekStart.year != weekEnd.year,
      );
      return window.isCurrent
          ? l10n.archivePeriodDot(l10n.archiveCurrentWeek, range)
          : range;
    case ArchivePeriod.month:
      final DateTime month = DateTime(window.start.year, window.start.month, 1);
      return window.isCurrent
          ? l10n.archivePeriodDot(
              l10n.archiveCurrentMonth,
              archiveMonthName(l10n, month),
            )
          : archiveYearMonthName(l10n, month);
    case ArchivePeriod.custom:
      final ArchiveDateRange range = window.customRange!;
      return archiveDayRangeLabel(
        l10n,
        range.start,
        range.end,
        today: today,
        fullEnd: true,
      );
  }
}

/// Hero 与记录 Sheet 标题里的周期名（不含「专注」后缀）。
String archivePeriodDisplayName(
  BuildContext context,
  ArchiveRangeWindow window,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  if (window.isCurrent) {
    return archivePeriodName(l10n, window.period);
  }
  return archiveRangeLabel(context, window);
}

String archiveHeroFocusLabel(BuildContext context, ArchiveRangeWindow window) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  if (window.isCurrent && window.period == ArchivePeriod.day) {
    return l10n.archiveTodayFocus;
  }
  return l10n.archivePeriodFocus(archivePeriodDisplayName(context, window));
}

String archivePreviousLabel(AppLocalizations l10n, ArchiveRangeWindow window) {
  switch (window.period) {
    case ArchivePeriod.day:
      return window.isCurrent
          ? l10n.archivePreviousYesterdaySameTime
          : l10n.archivePreviousDay;
    case ArchivePeriod.week:
      return window.isCurrent
          ? l10n.archivePreviousWeekSameTime
          : l10n.archivePreviousWeek;
    case ArchivePeriod.month:
      return window.isCurrent
          ? l10n.archivePreviousMonthSameTime
          : l10n.archivePreviousMonth;
    case ArchivePeriod.custom:
      return l10n.archivePreviousDays(window.customRange!.dayCount);
  }
}

String archiveCompareLabel(
  AppLocalizations l10n,
  ArchiveSummary summary,
  ArchiveRangeWindow window,
) {
  final int? delta = summary.deltaPct;
  if (summary.previousTotalMinutes == 0 || delta == null) {
    return l10n.archiveNoPreviousComparison;
  }
  final String previous = archivePreviousLabel(l10n, window);
  if (delta == 0) return l10n.archiveCompareSame(previous);
  return '${l10n.archiveComparePrefix(previous)} ${delta > 0 ? '+' : ''}$delta%';
}

String archiveTagName(AppLocalizations l10n, String tagId, String fallback) =>
    builtInTagLabel(l10n, tagId, fallback: fallback);

String archiveFocusTagName(AppLocalizations l10n, FocusTag tag) {
  if (tag.isCustom) return tag.name;
  return archiveTagName(l10n, tag.id, tag.name);
}

String archiveShortBucketLabel(AppLocalizations l10n, ArchiveTrendItem item) {
  final DateTime start = item.startDate;
  final DateTime end = item.endDate;
  switch (item.bucketUnit) {
    case 'hour':
      return l10n.archiveHourLabel(start.hour);
    case 'day':
      return l10n.archiveShortMonthDay(start.month, start.day);
    case 'range':
      final String a = l10n.archiveShortMonthDay(start.month, start.day);
      final String b = l10n.archiveShortMonthDay(end.month, end.day);
      return '$a–$b';
    case 'month':
      final String label = archiveMonthName(l10n, start);
      return start.year == end.year
          ? label
          : '${start.year % 100}/${pad2(start.month)} $label';
    default:
      return item.key;
  }
}

/// 柱完整标签：用于 meta、数值标注与无障碍语义。
String archiveFullBucketLabel(
  AppLocalizations l10n,
  ArchiveTrendItem item,
  DateTime today,
) {
  final DateTime start = item.startDate;
  final DateTime end = item.endDate;
  switch (item.bucketUnit) {
    case 'hour':
      return archiveWeekdayFull(l10n, start);
    case 'day':
      if (item.key.startsWith('day-')) {
        return start.year == today.year
            ? l10n.archiveDateMedium(start)
            : l10n.archiveFullDate(start);
      }
      return archiveWeekdayFull(l10n, start);
    case 'range':
      final String a = start.year == today.year
          ? l10n.archiveDateMedium(start)
          : l10n.archiveFullDate(start);
      final String b = end.year == today.year
          ? l10n.archiveDateMedium(end)
          : l10n.archiveFullDate(end);
      return l10n.archiveDayRange(a, b);
    case 'month':
      final int lastDay = DateTime(start.year, start.month + 1, 0).day;
      final bool fullMonth =
          start.day == 1 && end.day == lastDay && start.month == end.month;
      if (fullMonth) return archiveYearMonthName(l10n, start);
      return l10n.archiveDayRange(
        l10n.archiveFullDate(start),
        l10n.archiveFullDate(end),
      );
    default:
      return item.key;
  }
}

/// 轴标签：桶数 > 8 时由 UI 只绘制最多 6 个刻度。
String archiveTrendAxisLabel(
  AppLocalizations l10n,
  ArchiveTrendItem item,
  DateTime today,
) {
  if (item.bucketUnit == 'day' && !item.key.startsWith('day-')) {
    return archiveWeekdayFull(l10n, item.startDate);
  }
  if (item.bucketUnit == 'range' && item.key.startsWith('week-')) {
    return '${l10n.archiveShortMonthDay(item.startDate.month, item.startDate.day)}–'
        '${l10n.archiveShortMonthDay(item.endDate.month, item.endDate.day)}';
  }
  return archiveShortBucketLabel(l10n, item);
}

String archiveHourWindowLabel(ArchiveHourlyDistribution hourly) =>
    hourly.peakWindowLabel;

/// 当前柱/峰值柱的完整标签；无数据时为空串。
String archivePeakBucketLabel(
  AppLocalizations l10n,
  ArchiveAnalyticsData data,
) {
  int best = 0;
  ArchiveTrendItem? peak;
  for (final ArchiveTrendItem item in data.trendItems) {
    if (item.minutes > best) {
      best = item.minutes;
      peak = item;
    }
  }
  return peak == null
      ? ''
      : archiveFullBucketLabel(l10n, peak, data.window.today);
}
