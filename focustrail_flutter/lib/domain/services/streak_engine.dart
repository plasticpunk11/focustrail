/// 连续天数（口径见附录 C.1）。
class StreakEngine {
  const StreakEngine();

  /// `lastActiveDate == today` 保持；`== yesterday` +1；否则重置为 1。
  int nextStreakDays({
    required String lastActiveDate,
    required int currentStreakDays,
    required String today,
    required String yesterday,
  }) {
    if (lastActiveDate == today) return currentStreakDays;
    if (lastActiveDate == yesterday) return currentStreakDays + 1;
    return 1;
  }
}
