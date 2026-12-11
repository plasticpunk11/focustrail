import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/recurrence_rule.dart';

void main() {
  final DateTime anchor = DateTime(2026, 12, 8); // 周二

  test('none 仅在锚点当天命中', () {
    expect(RecurrenceRule.once.occursOn(anchor, anchor), isTrue);
    expect(
      RecurrenceRule.once.occursOn(DateTime(2026, 12, 9), anchor),
      isFalse,
    );
  });

  test('daily 受结束日期约束（含端点）', () {
    const RecurrenceRule rule = RecurrenceRule.daily(endDate: '2026-12-10');
    expect(rule.occursOn(DateTime(2026, 12, 10), anchor), isTrue);
    expect(rule.occursOn(DateTime(2026, 12, 11), anchor), isFalse);
    expect(rule.occursOn(DateTime(2026, 12, 7), anchor), isFalse);
  });

  test('weekdays 只命中周一至周五', () {
    const RecurrenceRule rule = RecurrenceRule.workdays();
    expect(rule.occursOn(DateTime(2026, 12, 11), anchor), isTrue); // 周五
    expect(rule.occursOn(DateTime(2026, 12, 12), anchor), isFalse); // 周六
  });

  test('weekly 为空时回退锚点星期', () {
    const RecurrenceRule rule = RecurrenceRule.weekly(<int>[]);
    expect(rule.occursOn(DateTime(2026, 12, 15), anchor), isTrue);
    expect(rule.occursOn(DateTime(2026, 12, 16), anchor), isFalse);
  });

  test('monthly 当月没有该日时不命中', () {
    const RecurrenceRule rule = RecurrenceRule.monthly();
    final DateTime jan31 = DateTime(2026, 1, 31);
    expect(rule.occursOn(DateTime(2026, 3, 31), jan31), isTrue);
    expect(rule.occursOn(DateTime(2026, 2, 28), jan31), isFalse);
  });
}
