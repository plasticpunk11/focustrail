import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../domain/models/diary.dart';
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

/// 纸脊 / 页脚底色：`bgElevated` 混 `warning` 6%（浅色）/ 8%（深色）。
Color diaryPaperDeepColor(DesignTokens tokens) => tokens.isDark
    ? Color.lerp(tokens.bgElevated, tokens.warning, 0.08)!
    : Color.lerp(tokens.bgElevated, tokens.warning, 0.06)!;

/// 细边线（原型 `--hairline-soft`，token 的 65%）。
Color diaryHairlineSoft(DesignTokens tokens) =>
    tokens.hairline.withValues(alpha: tokens.isDark ? 0.065 : 0.065);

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

/// 月份标题：`archiveMonthShort`（中文 M月 / 英文 MMM）。
String diaryMonthLabel(AppLocalizations l10n, int year, int month) =>
    l10n.archiveMonthShort(DateTime(year, month, 1));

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

/// 日期 + 星期：`12 月 26 日 · 周六` / `Dec 26 · Sat`。
String diaryMonthDayWeekdayLabel(AppLocalizations l10n, DateTime date) =>
    '${diaryMonthDayLabel(l10n, date)} · ${diaryWeekdayFull(l10n, date)}';

/// 卡片 / 列表脚注：`{start} — {end} · {duration} · {km} km`。
String diarySpanFoot(AppLocalizations l10n, DiaryEntry entry) {
  final String range = '${entry.startHm} — ${entry.endHm}';
  final String duration = diaryDurationLabel(l10n, entry.durationMinutes);
  final String distance = l10n.journalDiaryDistanceKm(
    _distanceKmText(entry.distanceM),
  );
  return '$range · $duration · $distance';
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

/// 内页事实行：时长 · 里程 ·（可选）海拔。
List<String> diaryFactParts(AppLocalizations l10n, DiaryEntry entry) {
  final List<String> parts = <String>[
    diaryDurationLabel(l10n, entry.durationMinutes),
    diaryDistanceLabel(l10n, entry.distanceM),
  ];
  final double? elevation = entry.maxElevationM;
  if (elevation != null && elevation > 0) {
    parts.add(l10n.journalDiaryElevationApprox(elevation.round()));
  }
  return parts;
}

/// 页眉印章：漫游 `漫游 · 08:00 — 08:45`；徒步 `[第 N 次来 · ]08:00 — 08:45`。
String diaryStampLabel(AppLocalizations l10n, DiaryEntry entry) {
  final String range = '${entry.startHm} — ${entry.endHm}';
  if (entry.kind == DiaryKind.roam) {
    return '${l10n.journalDiaryKindRoam} · $range';
  }
  final int? ordinal = entry.visitOrdinal;
  if (ordinal != null && ordinal > 1) {
    return '${l10n.journalDiaryVisitOrdinal(ordinal)} · $range';
  }
  return range;
}

/// 内页元信息行：路线名 · 地区 · 天气（去重、去空）。
String diaryMetaLine(DiaryEntry entry) {
  final List<String> parts = <String>[
    entry.routeName,
    entry.region,
    if (entry.kind == DiaryKind.hike) entry.weather,
  ].where((String s) => s.trim().isNotEmpty).toList(growable: false);
  return parts.join(' · ');
}

/// 卡片摘录是否显示（事实页没有正文，不占位）。
bool diaryHasExcerpt(DiaryEntry entry) => entry.excerpt.trim().isNotEmpty;

/// 是否要显示「关于这页」浮层（任何日记都可以看说明）。
bool diaryCanOpenInfo() => true;
