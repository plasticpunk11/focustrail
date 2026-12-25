import 'format.dart';

/// 设备本地日期 key（`YYYY-MM-DD`，月日补零）。
String dateKey(DateTime local) =>
    '${local.year}-${pad2(local.month)}-${pad2(local.day)}';

/// 把 ISO 字符串解析为本地时间。
DateTime parseIsoLocal(String iso) => DateTime.parse(iso).toLocal();

/// 今天（本地）的 key。
String todayKey({DateTime? now}) => dateKey((now ?? DateTime.now()).toLocal());

/// 昨天的 key。
String yesterdayKey({DateTime? now}) => dateKey(
  (now ?? DateTime.now()).toLocal().subtract(const Duration(days: 1)),
);

/// 相对今天 daysAgo 天的 key。
String dateKeyDaysAgo(int daysAgo, {DateTime? now}) => dateKey(
  (now ?? DateTime.now()).toLocal().subtract(Duration(days: daysAgo)),
);

/// 会话归属日 = `endedAt`（缺失用 `startedAt`）的本地日期。
String sessionDateKey({required String endedAt, required String startedAt}) =>
    dateKey(parseIsoLocal(endedAt.isNotEmpty ? endedAt : startedAt));

/// 本地「几天前」的指定时刻（seed 使用，禁止硬编码绝对日期）。
DateTime localMomentDaysAgo(
  int daysAgo,
  int hour,
  int minute, {
  DateTime? now,
}) {
  final DateTime base = (now ?? DateTime.now()).toLocal();
  final DateTime day = DateTime(
    base.year,
    base.month,
    base.day,
    hour,
    minute,
  ).subtract(Duration(days: daysAgo));
  return day;
}
