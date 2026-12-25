import 'package:flutter/widgets.dart';

import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/services/archive_analytics.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n/focus_tag_label.dart' show builtInTagLabel;

String archivePeriodName(AppLocalizations l10n, StatsRange range) {
  switch (range) {
    case StatsRange.day:
      return l10n.archivePeriodToday;
    case StatsRange.week:
      return l10n.archivePeriodWeek;
    case StatsRange.month:
      return l10n.archivePeriodMonth;
    case StatsRange.year:
      return l10n.archivePeriodYear;
  }
}

String archiveRangeShortLabel(AppLocalizations l10n, StatsRange range) {
  switch (range) {
    case StatsRange.day:
      return l10n.archiveRangeDay;
    case StatsRange.week:
      return l10n.archiveRangeWeek;
    case StatsRange.month:
      return l10n.archiveRangeMonth;
    case StatsRange.year:
      return l10n.archiveRangeYear;
  }
}

String archiveRangeLabel(BuildContext context, ArchiveRangeWindow window) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  switch (window.range) {
    case StatsRange.day:
      return archiveMediumDate(l10n, window.today);
    case StatsRange.week:
    case StatsRange.month:
      return '${archiveMediumDate(l10n, window.start)}—'
          '${archiveMediumDate(l10n, window.today)}';
    case StatsRange.year:
      return l10n.archiveYearLabel(window.today.year);
  }
}

String archiveMediumDate(AppLocalizations l10n, DateTime date) {
  return l10n.archiveDateMedium(date);
}

String archiveDateLabel(BuildContext context, String dateKey) {
  final DateTime? date = DateTime.tryParse(dateKey);
  if (date == null) return dateKey;
  return archiveMediumDate(AppLocalizations.of(context), date);
}

String archiveMonthLabel(AppLocalizations l10n, String dateKey) {
  final DateTime? date = DateTime.tryParse(dateKey);
  if (date == null) return '';
  return l10n.archiveMonthShort(date);
}

String archiveTagName(AppLocalizations l10n, String tagId, String fallback) {
  // D6 / P3-7：内置标签按 id 查 ARB（统一 helper），未知 id 回落兜底名。
  return builtInTagLabel(l10n, tagId, fallback: fallback);
}

String archiveFocusTagName(AppLocalizations l10n, FocusTag tag) {
  if (tag.isCustom) return tag.name;
  return archiveTagName(l10n, tag.id, tag.name);
}

String archiveTrendLabel(AppLocalizations l10n, ArchiveTrendItem item) {
  if (item.key.startsWith('hour-')) {
    final int? hour = int.tryParse(item.key.substring(5));
    if (hour != null) return l10n.archiveHourLabel(hour);
  } else if (item.key.startsWith('week-')) {
    final int? week = int.tryParse(item.key.substring(5));
    if (week != null) return l10n.archiveTrendWeek(week + 1);
  } else if (item.key.startsWith('month-')) {
    final int? month = int.tryParse(item.key.substring(6));
    if (month != null) return l10n.archiveMonthShort(DateTime(2000, month));
  } else {
    final DateTime? date = DateTime.tryParse(item.key);
    if (date != null && item.key.length == 10) {
      return switch (date.weekday) {
        DateTime.monday => l10n.archiveWeekdayMondayShort,
        DateTime.tuesday => l10n.archiveWeekdayTuesdayShort,
        DateTime.wednesday => l10n.archiveWeekdayWednesdayShort,
        DateTime.thursday => l10n.archiveWeekdayThursdayShort,
        DateTime.friday => l10n.archiveWeekdayFridayShort,
        DateTime.saturday => l10n.archiveWeekdaySaturdayShort,
        DateTime.sunday => l10n.archiveWeekdaySundayShort,
        _ => item.key,
      };
    }
  }
  return item.key;
}

String archiveTrendAxisLabel(AppLocalizations l10n, ArchiveTrendItem item) {
  if (item.key.startsWith('hour-')) {
    final int? hour = int.tryParse(item.key.substring(5));
    if (hour != null) return l10n.archiveHourLabel(hour);
  }
  return archiveTrendLabel(l10n, item);
}
