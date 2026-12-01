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

/// Web `toLocaleDateString('zh-CN', {year, month: 'short', day})` 的等价物。
/// 非 ISO 输入原样截断返回前 10 位。
String formatDateZh(String iso) {
  final DateTime? date = DateTime.tryParse(iso)?.toLocal();
  if (date == null) return iso.length >= 10 ? iso.substring(0, 10) : iso;
  return '${date.year}年${date.month}月${date.day}日';
}
/// `2h 30m` / `45m`；0 分钟返回 `0m`。
String formatDurationMinutes(int minutes) {
  if (minutes <= 0) return '0m';
  final int hours = minutes ~/ 60;
  final int rest = minutes % 60;
  return hours > 0 ? '${hours}h ${rest}m' : '${rest}m';
}

/// `08:00–08:45`。
String formatHmRange(DateTime start, DateTime end) =>
    '${pad2(start.hour)}:${pad2(start.minute)}–'
    '${pad2(end.hour)}:${pad2(end.minute)}';
