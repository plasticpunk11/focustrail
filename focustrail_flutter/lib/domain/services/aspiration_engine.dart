import 'dart:math' as math;

import '../models/aspiration.dart';

/// 心愿进度 / 剩余天数 / 达成判定（纯 Dart、确定性）。
class AspirationEngine {
  const AspirationEngine();

  /// 剩余天数（本地日期差）；无期限或格式非法返回 null。
  int? daysRemaining(DateTime now, String? targetDate) {
    final DateTime? target = parseDate(targetDate);
    if (target == null) return null;
    final DateTime today = DateTime(now.year, now.month, now.day);
    return target.difference(today).inDays;
  }

  /// 已为它走的里程（当前累计 − 创建基线，不小于 0）。
  double progressKm(Aspiration aspiration, double currentTotalKm) =>
      math.max(0, currentTotalKm - aspiration.baselineKm);

  /// 已为它专注的分钟（当前累计 − 创建基线，不小于 0）。
  double progressFocusMinutes(
    Aspiration aspiration,
    double currentTotalFocusMinutes,
  ) => math.max(0, currentTotalFocusMinutes - aspiration.baselineFocusMinutes);

  bool isAchievedByKm(Aspiration aspiration, double currentTotalKm) {
    final double? target = aspiration.targetKm;
    if (target == null || target <= 0) return false;
    return progressKm(aspiration, currentTotalKm) >= target;
  }

  bool isAchievedByFocus(
    Aspiration aspiration,
    double currentTotalFocusMinutes,
  ) {
    final int? target = aspiration.targetFocusMinutes;
    if (target == null || target <= 0) return false;
    return progressFocusMinutes(aspiration, currentTotalFocusMinutes) >= target;
  }

  bool isAchievedByTargetDate(DateTime now, Aspiration aspiration) {
    final int? days = daysRemaining(now, aspiration.targetDate);
    return days != null && days <= 0;
  }

  /// 是否应自动提示确认达成（已达成状态不重复提示）。
  bool shouldPromptAchievement(
    Aspiration aspiration, {
    required DateTime now,
    required double currentTotalKm,
    required double currentTotalFocusMinutes,
  }) {
    if (aspiration.isAchieved) return false;
    return isAchievedByKm(aspiration, currentTotalKm) ||
        isAchievedByFocus(aspiration, currentTotalFocusMinutes) ||
        isAchievedByTargetDate(now, aspiration);
  }

  /// 解析 `YYYY-MM-DD` 为本地日期零点。
  static DateTime? parseDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final DateTime? parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }
}
