/// 距离/时长/MMSS 展示格式（与 Web `utils/geo.ts` 一致）。
library;

String pad2(int value) => value.toString().padLeft(2, '0');

/// `<1000 → N m`，否则 `X.XX km`。
String formatDistance(double meters) {
  if (meters < 1000) return '${meters.round()} m';
  return '${(meters / 1000).toStringAsFixed(2)} km';
}

/// `Xh Ym` / `N min`。
String formatDurationCompact(double totalSeconds) {
  final int hours = totalSeconds ~/ 3600;
  final int minutes = (totalSeconds % 3600) ~/ 60;
  if (hours > 0) return '${hours}h ${minutes}m';
  return '$minutes min';
}

/// `MM:SS`，≥1 小时出 `HH:MM:SS`。
String formatTimerMmSs(double totalSeconds) {
  final int seconds = totalSeconds < 0 ? 0 : totalSeconds.floor();
  final int hours = seconds ~/ 3600;
  final int minutes = (seconds % 3600) ~/ 60;
  final int secs = seconds % 60;
  if (hours > 0) return '${pad2(hours)}:${pad2(minutes)}:${pad2(secs)}';
  return '${pad2(minutes)}:${pad2(secs)}';
}

/// `M月D日`。
String formatMonthDay(DateTime date) => '${date.month}月${date.day}日';
