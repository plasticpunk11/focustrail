/// 课表使用的纯日期工具（本地日历日，不含时区时刻）。
///
/// 只保留与语言无关的日期运算；展示文案（今天/明天/星期/时长）在 features
/// 层由 ARB 解析，领域层不再持有中文常量（多语言计划 D1/L3）。
library;

import '../../domain/support/date_key.dart';

// 唯一实现保留在 domain/support/date_key.dart，这里只做转发/导出。
export '../../domain/support/date_key.dart' show dateKey;

/// 解析 yyyy-MM-dd；非法或空值返回 null。
DateTime? tryParseDateKey(String? value) {
  if (value == null || value.isEmpty) return null;
  final RegExp pattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  if (!pattern.hasMatch(value)) return null;
  final DateTime? parsed = DateTime.tryParse(value);
  if (parsed == null) return null;
  if (dateKey(parsed) != value) return null;
  return DateTime(parsed.year, parsed.month, parsed.day);
}

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

/// 两个本地日历日之间的天数差。
///
/// 不能用 `difference().inDays`：DST 切换日的实际时长是 23/25 小时，
/// `inDays` 截断会把「次日」算成 0 天（与 [addDays] 的日历构造口径不一致）。
/// 这里用「UTC 日历日」相减，只保留年月日语义，不受时区偏移影响。
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

bool isSameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
