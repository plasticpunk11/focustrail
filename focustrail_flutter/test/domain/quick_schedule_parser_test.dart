import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/services/quick_schedule_parser.dart';

void main() {
  final DateTime base = DateTime(2026, 12, 8, 9);
  const ZhQuickScheduleParser parser = ZhQuickScheduleParser();

  test('识别「明天 14:30 周会 45 分钟」', () {
    final QuickScheduleHint? hint = parser.parse('明天 14:30 周会 45 分钟', base);
    expect(hint, isNotNull);
    expect(hint!.date, DateTime(2026, 12, 9));
    expect(hint.startMinute, 14 * 60 + 30);
    expect(hint.durationMinutes, 45);
    expect(hint.title, '周会');
  });

  test('识别中文「9 点半」与小时时长', () {
    final QuickScheduleHint? hint = parser.parse('9 点半 阅读 1 小时', base);
    expect(hint, isNotNull);
    expect(hint!.startMinute, 9 * 60 + 30);
    expect(hint.durationMinutes, 60);
    expect(hint.title, '阅读');
  });

  test('识别时间范围并推导时长', () {
    final QuickScheduleHint? hint = parser.parse('后天 14:00-15:30 复盘', base);
    expect(hint, isNotNull);
    expect(hint!.date, DateTime(2026, 12, 10));
    expect(hint.startMinute, 14 * 60);
    expect(hint.durationMinutes, 90);
    expect(hint.title, '复盘');
  });

  test('无任何时间信号时返回 null', () {
    expect(parser.parse('写点东西', base), isNull);
  });

  test('只有标题与星期也能识别日期', () {
    final QuickScheduleHint? hint = parser.parse(
      '周四 组会',
      DateTime(2026, 12, 8),
    );
    expect(hint, isNotNull);
    expect(hint!.date.weekday, DateTime.thursday);
    expect(hint.title, '组会');
  });

  test('解析器按语言注入：zh 可用，其他语言返回 null（UI 隐藏提示条）', () {
    expect(QuickScheduleParsers.forLanguageCode('zh'), isNotNull);
    expect(QuickScheduleParsers.forLanguageCode('en'), isNull);
    expect(QuickScheduleParsers.forLanguageCode('ja'), isNull);
    expect(QuickScheduleParsers.forLanguageCode('zh_Hant'), isNull);
    expect(QuickScheduleParsers.forLanguageCode(null), isNull);
  });
}
