import 'equality.dart';
import 'schedule_date.dart';

/// 重复频率。
enum RecurrenceFrequency {
  none('none'),
  daily('daily'),
  weekdays('weekdays'),
  weekly('weekly'),
  monthly('monthly');

  const RecurrenceFrequency(this.wire);

  final String wire;

  static RecurrenceFrequency fromWire(String? value) => switch (value) {
    'daily' => daily,
    'weekdays' => weekdays,
    'weekly' => weekly,
    'monthly' => monthly,
    _ => none,
  };
}

/// 重复规则值对象（纯 Dart，禁 import Flutter）。
///
/// - [RecurrenceFrequency.none]：仅开始日期当天；
/// - [RecurrenceFrequency.daily]：从开始日期起每天，直到结束日期；
/// - [RecurrenceFrequency.weekdays]：周一至周五；
/// - [RecurrenceFrequency.weekly]：命中所选星期，为空时回退开始日期的星期；
/// - [RecurrenceFrequency.monthly]：与开始日期同「日」，当月没有该日则不出现。
class RecurrenceRule {
  const RecurrenceRule({
    this.frequency = RecurrenceFrequency.none,
    this.weekdays = const <int>[],
    this.endDate,
  });

  static const RecurrenceRule once = RecurrenceRule();

  const RecurrenceRule.daily({this.endDate})
    : frequency = RecurrenceFrequency.daily,
      weekdays = const <int>[];

  const RecurrenceRule.workdays({this.endDate})
    : frequency = RecurrenceFrequency.weekdays,
      weekdays = const <int>[];

  const RecurrenceRule.weekly(this.weekdays, {this.endDate})
    : frequency = RecurrenceFrequency.weekly;

  const RecurrenceRule.monthly({this.endDate})
    : frequency = RecurrenceFrequency.monthly,
      weekdays = const <int>[];

  final RecurrenceFrequency frequency;

  /// ISO 星期 1=周一 … 7=周日，升序去重；仅 weekly 使用。
  final List<int> weekdays;

  /// 结束日期 yyyy-MM-dd（含当天）；null 表示长期有效。
  final String? endDate;

  bool get repeats => frequency != RecurrenceFrequency.none;

  /// 规范化后的星期集合（weekly 为空时回退到 [startDate] 的星期）。
  List<int> weekdaysFor(DateTime startDate) {
    final List<int> cleaned =
        weekdays
            .where(
              (int day) => day >= DateTime.monday && day <= DateTime.sunday,
            )
            .toSet()
            .toList(growable: false)
          ..sort();
    if (cleaned.isNotEmpty) return cleaned;
    return <int>[startDate.weekday];
  }

  /// [date] 是否命中本规则（[startDate] 为系列锚点）。
  bool occursOn(DateTime date, DateTime startDate) {
    final DateTime day = dateOnly(date);
    final DateTime anchor = dateOnly(startDate);
    if (day.isBefore(anchor)) return false;
    final DateTime? end = tryParseDateKey(endDate);
    if (end != null && day.isAfter(end)) return false;

    switch (frequency) {
      case RecurrenceFrequency.none:
        return isSameDate(day, anchor);
      case RecurrenceFrequency.daily:
        return true;
      case RecurrenceFrequency.weekdays:
        return day.weekday >= DateTime.monday && day.weekday <= DateTime.friday;
      case RecurrenceFrequency.weekly:
        return weekdaysFor(anchor).contains(day.weekday);
      case RecurrenceFrequency.monthly:
        return day.day == anchor.day;
    }
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'frequency': frequency.wire,
    'weekdays': weekdays,
    'endDate': endDate,
  };

  RecurrenceRule copyWith({
    RecurrenceFrequency? frequency,
    List<int>? weekdays,
    String? endDate,
    bool clearEndDate = false,
  }) => RecurrenceRule(
    frequency: frequency ?? this.frequency,
    weekdays: weekdays ?? this.weekdays,
    endDate: clearEndDate ? null : (endDate ?? this.endDate),
  );

  @override
  bool operator ==(Object other) =>
      other is RecurrenceRule &&
      other.frequency == frequency &&
      other.endDate == endDate &&
      _sameWeekdays(other.weekdays, weekdays);

  @override
  int get hashCode => deepHash(<Object?>[
    frequency,
    weekdays.toSet().toList(growable: false)..sort(),
    endDate,
  ]);

  static bool _sameWeekdays(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i += 1) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
