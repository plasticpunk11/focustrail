/// 课表使用的纯日期工具（本地日历日，不含时区时刻）。
///
/// 只保留与语言无关的日期运算；展示文案（今天/明天/星期/时长）在 features
/// 层由 ARB 解析，领域层不再持有中文常量（多语言计划 D1/L3）。
library;

String dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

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

int daysBetween(DateTime from, DateTime to) =>
    dateOnly(to).difference(dateOnly(from)).inDays;

bool isSameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
