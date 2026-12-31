import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../domain/models/diary.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 日记视图共用的文案与格式适配（feature 内，避免跨 feature import）。
///
/// 领域层不拼中文；所有日期、星期、时长、里程都由 UI 用 ARB 占位符与
/// [intl] 渲染（执行计划 §8）。

/// 纸色：`bgSurface` 混 `warning` 4%（浅色）/ `bgElevated` 混 `warning` 4%（深色）。
Color diaryPaperColor(DesignTokens tokens) => tokens.isDark
    ? Color.lerp(tokens.bgElevated, tokens.warning, 0.04)!
    : Color.lerp(tokens.bgSurface, tokens.warning, 0.04)!;

/// 细边线（token 的 65%）。
Color diaryHairlineSoft(DesignTokens tokens) =>
    tokens.hairline.withValues(alpha: 0.065);

/// 星期全称（周一…周日）。
String diaryWeekdayFull(AppLocalizations l10n, DateTime date) =>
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

/// 星期简称（一…日；周一为首列的日历表头）。
String diaryWeekdayShort(AppLocalizations l10n, int weekday) =>
    switch (weekday) {
      DateTime.monday => l10n.scheduleWeekdayMon,
      DateTime.tuesday => l10n.scheduleWeekdayTue,
      DateTime.wednesday => l10n.scheduleWeekdayWed,
      DateTime.thursday => l10n.scheduleWeekdayThu,
      DateTime.friday => l10n.scheduleWeekdayFri,
      DateTime.saturday => l10n.scheduleWeekdaySat,
      DateTime.sunday => l10n.scheduleWeekdaySun,
      _ => '',
    };

/// 日记类型标签（徒步 / 漫游）。
String diaryKindLabel(AppLocalizations l10n, DiaryKind kind) => switch (kind) {
  DiaryKind.hike => l10n.journalDiaryKindHike,
  DiaryKind.roam => l10n.journalDiaryKindRoam,
};

/// 年月标题：`archiveYearMonth`（中文 y年M月 / 英文 MMM y）。
String diaryYearMonthLabel(AppLocalizations l10n, DateTime date) =>
    l10n.archiveYearMonth(date);

/// 日期标题：`M 月 D 日`（`archiveMonthShort` + `archiveDayOnly` 的本地化组合）。
///
/// 不手工拼「12 月 26 日」：各语言分别给出月份名与日号格式。
String diaryMonthDayLabel(AppLocalizations l10n, DateTime date) {
  final String month = l10n.archiveMonthShort(date);
  final String day = l10n.archiveDayOnly(date.day);
  return '$month $day';
}

/// 时长：`{h} 小时 {m} 分` / `{m} 分钟`（占位符，不拼语序）。
String diaryDurationLabel(AppLocalizations l10n, int minutes) {
  final int safe = minutes <= 0 ? 0 : minutes;
  final int hours = safe ~/ 60;
  final int rest = safe % 60;
  if (hours <= 0) return l10n.journalDiaryDurationMinutes(rest);
  return l10n.journalDiaryDurationHoursMinutes(hours, rest);
}

/// 里程数字（`< 1km` 保留米，其余两位小数，不带单位）。
String _distanceKmText(double meters) {
  if (meters < 1000) return meters.round().toString();
  return (meters / 1000).toStringAsFixed(2);
}

/// 里程展示：`<1km` 用米（`journalDiaryDistanceKm` 固定接 km，太小的值改用 m）。
String diaryDistanceLabel(AppLocalizations l10n, double meters) {
  if (meters < 1000) return formatDistance(meters);
  return l10n.journalDiaryDistanceKm(_distanceKmText(meters));
}

/// 专注标签色点（与日程标签色同源；深色模式叠白提亮）。
Color diaryTagColor(DesignTokens tokens, TagColorKey key) {
  final Color lightDot = switch (key) {
    TagColorKey.obsidian => const Color(0xFF18181B),
    TagColorKey.cobalt => const Color(0xFF0284C7),
    TagColorKey.moss => const Color(0xFF059669),
    TagColorKey.amber => const Color(0xFFD97706),
    TagColorKey.rose => const Color(0xFFE11D48),
    TagColorKey.violet => const Color(0xFF7C3AED),
  };
  return tokens.isDark
      ? Color.alphaBlend(
          const Color(0xFFFFFFFF).withValues(alpha: 0.36),
          lightDot,
        )
      : lightDot;
}

/// 卡片 / 内页日志行日期：2026年12月28日 周一 / Monday, Dec 28, 2026。
String diaryFullDateLabel(AppLocalizations l10n, DateTime date) =>
    l10n.journalDiaryFullDate(
      date.year,
      l10n.archiveMonthShort(date),
      date.day,
      diaryWeekdayFull(l10n, date),
    );

/// 地点：地区 · 路线 / 地点名（去重去空）。
String diaryLocationLabel(DiaryEntry entry) {
  final String region = entry.region.trim();
  final String name = entry.routeName.trim();
  if (region.isEmpty) return name;
  if (name.isEmpty) return region;
  if (name == region || name.contains(region)) return name;
  return '$region · $name';
}

/// 专注时长：专注 42 分钟 / Focus 42 min。
String diaryFocusMinutesLabel(AppLocalizations l10n, int minutes) =>
    l10n.journalDiaryFocusMinutes(diaryDurationLabel(l10n, minutes));

/// 重访印章：徒步且 visitOrdinal > 1 才显示「第 N 次来」。
String? diaryVisitStampLabel(AppLocalizations l10n, DiaryEntry entry) {
  if (entry.kind != DiaryKind.hike) return null;
  final int? ordinal = entry.visitOrdinal;
  if (ordinal == null || ordinal <= 1) return null;
  return l10n.journalDiaryVisitOrdinal(ordinal);
}

/// 月历顶部汇总：篇数 / 专注分钟 / 里程。
List<String> diaryMonthSummaryParts(
  AppLocalizations l10n,
  DiaryMonthSummary summary,
) => <String>[
  l10n.journalDiaryDateCount(summary.entryCount),
  diaryFocusMinutesLabel(l10n, summary.focusMinutes),
  diaryDistanceLabel(l10n, summary.distanceM),
];

/// 月历竖条高度：3–10px，按当天专注分钟映射（约每 14 分钟 1px）。
double diaryFocusBarHeight(int minutes) {
  if (minutes <= 0) return 0;
  final double raw = (minutes / 14).roundToDouble();
  return raw < 3 ? 3 : (raw > 10 ? 10 : raw);
}
