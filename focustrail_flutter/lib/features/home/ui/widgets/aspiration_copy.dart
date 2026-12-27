import 'package:intl/intl.dart';

import '../../../../domain/models/aspiration.dart';
import '../../../../domain/services/aspiration_engine.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 心愿进度文案（首页卡 / 心愿列表共用）。
String aspirationProgressLine(
  AppLocalizations l10n,
  Aspiration aspiration, {
  required double totalKm,
  required double totalFocusMinutes,
  required DateTime now,
}) {
  const AspirationEngine engine = AspirationEngine();
  final double km = engine.progressKm(aspiration, totalKm);
  final double minutes = engine.progressFocusMinutes(
    aspiration,
    totalFocusMinutes,
  );
  final int? days = engine.daysRemaining(now, aspiration.targetDate);
  final String kmText = km.toStringAsFixed(1);
  final String hoursText = formatDurationMinutes(minutes.round());
  if (aspiration.isPlace) {
    if (days != null && days > 0) {
      return l10n.aspirationDaysPlace(days, kmText);
    }
    return l10n.aspirationNoDateKm(kmText);
  }
  if (days != null && days > 0) {
    return l10n.aspirationDaysEvent(aspiration.title, days, hoursText);
  }
  return l10n.aspirationNoDateFocus(hoursText);
}

/// 已达成文案：地点型「已抵达 · 日期」，事件型「已做到 · 日期」。
String aspirationAchievedLine(
  AppLocalizations l10n,
  Aspiration aspiration, {
  required String locale,
}) {
  final DateTime? achieved = AspirationEngine.parseDate(aspiration.achievedAt);
  final String date = achieved == null
      ? ''
      : DateFormat.yMMMd(locale).format(achieved);
  return aspiration.isPlace
      ? l10n.aspirationAchievedPlace(date)
      : l10n.aspirationAchievedEvent(date);
}
