import '../../../l10n/generated/app_localizations.dart';

/// 日程模块的展示辅助：只负责把已本地化的值拼到正确位置。
///
/// 日期与时长一律走 ARB 占位符（`DateTime` / `int`），不在 Dart 里拼
/// 「x月x日」这类语言相关格式。

/// 星期简称：1=周一 … 7=周日。
String scheduleWeekdayLabel(AppLocalizations l10n, int weekday) =>
    switch (weekday) {
      DateTime.monday => l10n.scheduleWeekdayMon,
      DateTime.tuesday => l10n.scheduleWeekdayTue,
      DateTime.wednesday => l10n.scheduleWeekdayWed,
      DateTime.thursday => l10n.scheduleWeekdayThu,
      DateTime.friday => l10n.scheduleWeekdayFri,
      DateTime.saturday => l10n.scheduleWeekdaySat,
      _ => l10n.scheduleWeekdaySun,
    };

/// 时长展示：`0 分钟` / `45 分钟` / `2 小时` / `1 小时 30 分`。
String scheduleDurationLabel(AppLocalizations l10n, int minutes) {
  if (minutes <= 0) return l10n.scheduleDurationZero;
  final int hours = minutes ~/ 60;
  final int rest = minutes % 60;
  if (hours == 0) return l10n.scheduleDurationMinutes(rest);
  if (rest == 0) return l10n.scheduleDurationHours(hours);
  return l10n.scheduleDurationHoursMinutes(hours, rest);
}

/// 紧凑时长：`45 分`，用于步进器与任务行。
String scheduleDurationShort(AppLocalizations l10n, int minutes) =>
    l10n.scheduleDurationMinutesShort(minutes);
