import '../models/schedule_date.dart';

/// 自然语言速记的解析结果。
class QuickScheduleHint {
  const QuickScheduleHint({
    required this.title,
    required this.date,
    this.startMinute,
    this.durationMinutes,
  });

  final String title;
  final DateTime date;
  final int? startMinute;
  final int? durationMinutes;

  bool get hasTime => startMinute != null;

  bool get isUseful =>
      title.trim().isNotEmpty || startMinute != null || durationMinutes != null;
}

/// 速记解析器（D7：按 locale 注入，未实现语种返回 null，由 UI 隐藏提示条）。
///
/// 纯 Dart、无 Flutter：只负责给出建议，应用与否由 UI 决定。
abstract interface class QuickScheduleParser {
  /// 解析标题里的自然语言时间，如「明天 14:30 周会 45 分钟」。
  QuickScheduleHint? parse(String raw, DateTime baseDate);
}

/// 简体中文速记解析。
///
/// 下方中文正则与字表是**输入解析词表**（识别用户敲入的中文速记），
/// 不是展示文案：它们永远不会渲染到界面上，故按 i18n-ignore 豁免。
class ZhQuickScheduleParser implements QuickScheduleParser {
  const ZhQuickScheduleParser();

  @override
  QuickScheduleHint? parse(String raw, DateTime baseDate) {
    final String input = raw.trim();
    if (input.isEmpty) return null;

    String rest = input;
    DateTime date = dateOnly(baseDate);
    bool hasDate = false;
    int? startMinute;
    int? durationMinutes;

    // 日期：今天 / 明天 / 后天 / 周X / 星期X。
    // i18n-ignore: 输入解析词表（zh 速记），非展示串
    final RegExp relativeDate = RegExp('(今天|明天|后天)');
    final RegExpMatch? relativeMatch = relativeDate.firstMatch(rest);
    if (relativeMatch != null) {
      date = addDays(
        date,
        switch (relativeMatch.group(1)) {
          // i18n-ignore: 输入解析词表
          '明天' => 1,
          // i18n-ignore: 输入解析词表
          '后天' => 2,
          _ => 0,
        },
      );
      hasDate = true;
      rest = rest.replaceFirst(relativeDate, ' ');
    }

    // i18n-ignore: 输入解析词表
    final RegExp weekdayPattern = RegExp('(?:周|星期)([一二三四五六日天])');
    final RegExpMatch? weekdayMatch = weekdayPattern.firstMatch(rest);
    if (weekdayMatch != null) {
      final int weekday = _weekdayOf(weekdayMatch.group(1)!);
      if (weekday > 0) {
        final int delta = (weekday - date.weekday + 7) % 7;
        date = addDays(date, delta);
        hasDate = true;
        rest = rest.replaceFirst(weekdayPattern, ' ');
      }
    }

    // 时间范围：14:00-15:00 / 14:00 到 15:00 / 9点-10点半。
    final RegExp range = RegExp( // i18n-ignore: 输入解析词表
      r'(\d{1,2})\s*(?:[:：]\s*(\d{2})|点\s*(半|\d{1,2})?)\s*(?:-|~|—|到|至)\s*(\d{1,2})\s*(?:[:：]\s*(\d{2})|点\s*(半|\d{1,2})?)?',
    );
    final RegExpMatch? rangeMatch = range.firstMatch(rest);
    if (rangeMatch != null) {
      final int? from = _minuteOf(
        rangeMatch.group(1),
        rangeMatch.group(2),
        rangeMatch.group(3),
      );
      final int? to = _minuteOf(
        rangeMatch.group(4),
        rangeMatch.group(5),
        rangeMatch.group(6),
      );
      if (from != null) {
        startMinute = from;
        if (to != null && to > from) durationMinutes = to - from;
      }
      rest = rest.replaceFirst(range, ' ');
    }

    // 单个时间：14:30 / 9点半 / 9点30。
    if (startMinute == null) {
      final RegExp singleTime = RegExp( // i18n-ignore: 输入解析词表
        r'(\d{1,2})\s*(?:[:：]\s*(\d{2})|点\s*(半|\d{1,2})?)',
      );
      final RegExpMatch? match = singleTime.firstMatch(rest);
      if (match != null) {
        startMinute = _minuteOf(match.group(1), match.group(2), match.group(3));
        rest = rest.replaceFirst(singleTime, ' ');
      }
    }

    // 时长：45 分钟 / 1.5 小时 / 90min。
    final RegExp hours = RegExp( // i18n-ignore: 输入解析词表
      r'(\d+(?:\.\d+)?)\s*(?:小时|个小时|h|hour)',
      caseSensitive: false,
    );
    if (durationMinutes == null) {
      final RegExpMatch? hourMatch = hours.firstMatch(rest);
      if (hourMatch != null) {
        durationMinutes = (double.parse(hourMatch.group(1)!) * 60).round();
        rest = rest.replaceFirst(hours, ' ');
      }
    }
    if (durationMinutes == null) {
      final RegExp minutes = RegExp( // i18n-ignore: 输入解析词表
        r'(\d+)\s*(?:分钟|分|min)',
        caseSensitive: false,
      );
      final RegExpMatch? minuteMatch = minutes.firstMatch(rest);
      if (minuteMatch != null) {
        durationMinutes = int.parse(minuteMatch.group(1)!);
        rest = rest.replaceFirst(minutes, ' ');
      }
    }

    final bool hasTime = startMinute != null;
    if (!hasDate && !hasTime && durationMinutes == null) return null;

    // i18n-ignore: 中文标点清洗（输入侧）
    final String title = rest
        .replaceAll(RegExp(r'[，,。；;、\s]+'), ' ')
        .trim();
    return QuickScheduleHint(
      title: title,
      date: date,
      startMinute: startMinute,
      durationMinutes: durationMinutes,
    );
  }

  // 输入解析词表（zh 速记），非展示串。
  static const Map<String, int> _weekdayByName = <String, int>{ // i18n-ignore: 输入解析词表
    '一': 1, '二': 2, '三': 3, '四': 4, '五': 5, '六': 6, '日': 7, '天': 7,
  };

  int _weekdayOf(String label) => _weekdayByName[label] ?? 0;

  /// 把 h / mm / 中文分钟组合成当天分钟数。
  int? _minuteOf(String? hourText, String? minuteText, String? cnMinuteText) {
    final int? hour = int.tryParse(hourText ?? '');
    if (hour == null || hour < 0 || hour > 24) return null;
    int minute = 0;
    if (minuteText != null && minuteText.isNotEmpty) {
      minute = int.tryParse(minuteText) ?? 0;
    } else if (cnMinuteText != null && cnMinuteText.isNotEmpty) {
      // i18n-ignore: 输入解析词表
      minute = cnMinuteText == '半' ? 30 : (int.tryParse(cnMinuteText) ?? 0);
    }
    final int total = hour * 60 + minute;
    return total.clamp(0, 24 * 60);
  }
}

/// 按语言解析器注册表（D7）：当前仅实现 zh；其他语言返回 null，
/// 由 UI 隐藏速记提示条（不硬翻正则，见计划 R6）。
class QuickScheduleParsers {
  const QuickScheduleParsers._();

  static QuickScheduleParser? forLanguageCode(String? languageCode) =>
      switch (languageCode) {
        'zh' => const ZhQuickScheduleParser(),
        _ => null,
      };
}
