import '../domain/models/enums.dart';
import '../domain/models/focus_session.dart';
import '../domain/models/focus_tag.dart';

/// 开发者模拟数据（仅 debug 构建可启用）：足迹页与旅记页共用同一份会话，
/// 入口分别见 `archive_mock_controller.dart` / `journal_mock_controller.dart`。
///
/// 纯内存计算，**不写入数据库**；所有日期相对 `now` 生成，
/// 保证任意一天打开都能覆盖日 / 周 / 月 / 年与 16 周热力图。
abstract final class ArchiveMockData {
  static const String _idPrefix = 'archive-mock-session';

  static const List<String> _builtInTagIds = <String>[
    'tag-work',
    'tag-study',
    'tag-read',
    'tag-write',
    'tag-explore',
  ];

  /// 日常会话的标签权重（让标签占比有主次，而不是平均分配）。
  static const List<String> _tagCycle = <String>[
    'tag-work',
    'tag-study',
    'tag-work',
    'tag-read',
    'tag-study',
    'tag-write',
    'tag-work',
    'tag-read',
    'tag-explore',
    'tag-study',
  ];

  static const List<String> _routeIds = <String>[
    'wugongshan-classic',
    'fuji-yoshida',
    'xiangshan-loop',
    'yubeng-trek',
  ];

  /// 31 天循环的每日目标分钟数（0 = 休息日）。
  ///
  /// 31 与 7 互质，同一星期几的强度逐周错开，热力图不会出现规则条纹。
  static const List<int> _dailyTargets = <int>[
    150,
    55,
    0,
    40,
    95,
    0,
    65,
    0,
    50,
    90,
    0,
    25,
    75,
    115,
    0,
    45,
    0,
    80,
    0,
    30,
    105,
    0,
    55,
    0,
    85,
    25,
    0,
    70,
    0,
    50,
    100,
  ];

  static const List<List<int>> _hourSlots = <List<int>>[
    <int>[7, 9, 20],
    <int>[8, 10, 15],
    <int>[9, 11, 21],
    <int>[6, 9, 16],
    <int>[8, 14, 20],
    <int>[9, 15, 21],
    <int>[7, 10, 22],
  ];

  /// 约 14 个月：覆盖 16 周热力图，并为年视图提供上一年对比。
  static const int historyDays = 425;

  /// 目录 / 真实标签尚未加载时的兜底标签。
  static const List<FocusTag> fallbackTags = <FocusTag>[
    FocusTag(id: 'tag-work', name: 'Work', iconKey: FocusTagIcon.work),
    FocusTag(id: 'tag-study', name: 'Study', iconKey: FocusTagIcon.study),
    FocusTag(id: 'tag-read', name: 'Reading', iconKey: FocusTagIcon.book),
    FocusTag(id: 'tag-write', name: 'Writing', iconKey: FocusTagIcon.pen),
    FocusTag(id: 'tag-explore', name: 'Explore', iconKey: FocusTagIcon.compass),
  ];

  /// 生成相对 [now] 的确定性模拟会话（同一天多次调用结果一致）。
  static List<FocusSession> sessions(DateTime now) {
    final DateTime localNow = now.toLocal();
    final DateTime today = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
    );
    final List<FocusSession> result = <FocusSession>[];

    for (int daysAgo = 0; daysAgo < historyDays; daysAgo += 1) {
      final int target = _dailyTargets[daysAgo % _dailyTargets.length];
      if (target <= 0) continue;
      final DateTime date = DateTime(
        today.year,
        today.month,
        today.day - daysAgo,
      );
      result.addAll(
        _sessionsForDay(
          date: date,
          daysAgo: daysAgo,
          parts: _splitMinutes(target),
          now: localNow,
        ),
      );
    }
    return List<FocusSession>.unmodifiable(result);
  }

  /// 把当天目标分钟数拆成 1~5 段（至少 20 分钟一段）。
  static List<int> _splitMinutes(int target) {
    if (target >= 145) {
      final List<int> parts = <int>[
        _roundTo5(target * 0.24),
        _roundTo5(target * 0.22),
        _roundTo5(target * 0.20),
        _roundTo5(target * 0.18),
      ];
      parts.add(target - parts.fold<int>(0, (int sum, int v) => sum + v));
      return parts;
    }
    if (target >= 110) {
      final int first = _roundTo5(target * 0.38);
      final int second = _roundTo5(target * 0.33);
      return <int>[first, second, target - first - second];
    }
    if (target >= 65) {
      final int first = _roundTo5(target * 0.55);
      return <int>[first, target - first];
    }
    return <int>[target];
  }

  static int _roundTo5(double value) {
    final int rounded = (value / 5).round() * 5;
    return rounded < 20 ? 20 : rounded;
  }

  static List<FocusSession> _sessionsForDay({
    required DateTime date,
    required int daysAgo,
    required List<int> parts,
    required DateTime now,
  }) {
    final List<_Draft> drafts = <_Draft>[];
    if (daysAgo == 0) {
      // 今天：从当前时刻向前倒排，保证不会出现“未来的专注记录”。
      DateTime cursor = DateTime(
        now.year,
        now.month,
        now.day,
        now.hour,
        now.minute,
      );
      for (final int minutes in parts) {
        final DateTime end = cursor;
        final DateTime start = end.subtract(Duration(minutes: minutes));
        if (_sameLocalDay(end, now)) {
          drafts.add(_Draft(start: start, end: end, minutes: minutes));
        }
        cursor = start.subtract(const Duration(minutes: 15));
      }
    } else {
      final List<int> slots = _hourSlots[(daysAgo * 5) % _hourSlots.length];
      for (int i = 0; i < parts.length; i += 1) {
        final int minutes = parts[i];
        final int hour = slots[i % slots.length];
        final int minuteOffset = (daysAgo % 4) * 10 + i * 5;
        final DateTime start = DateTime(
          date.year,
          date.month,
          date.day,
          hour,
          minuteOffset,
        );
        drafts.add(
          _Draft(
            start: start,
            end: start.add(Duration(minutes: minutes)),
            minutes: minutes,
          ),
        );
      }
    }
    drafts.sort((_Draft a, _Draft b) => a.end.compareTo(b.end));

    final List<FocusSession> sessions = <FocusSession>[];
    for (int i = 0; i < drafts.length; i += 1) {
      final _Draft draft = drafts[i];
      final int seed = daysAgo * 13 + i * 7;
      final int distractCount = seed % 29 == 0 ? 2 : (seed % 7 == 0 ? 1 : 0);
      final double effectiveSeconds = draft.minutes * 60.0;
      final TimerMode timerMode =
          TimerMode.values[(daysAgo + i) % TimerMode.values.length];
      // 今天覆盖全部 5 个内置标签，保证默认「周」视图第一天就能看全标签卡。
      final String tagId = daysAgo == 0
          ? _builtInTagIds[i % _builtInTagIds.length]
          : _tagCycle[(daysAgo * 3 + i) % _tagCycle.length];
      sessions.add(
        FocusSession(
          id: '$_idPrefix-$daysAgo-$i',
          trekId: 'archive-mock-trek-$daysAgo',
          routeId: _routeIds[(daysAgo + i) % _routeIds.length],
          startedAt: _iso(draft.start),
          endedAt: _iso(draft.end),
          effectiveSeconds: effectiveSeconds,
          metersEarned: draft.minutes * 100.0,
          pauseSeconds: 0,
          distractSeconds: distractCount * 20.0,
          distractCount: distractCount,
          convertRate: ConvertRate.rate100,
          tagId: tagId,
          timerMode: timerMode,
          plannedSeconds: timerMode == TimerMode.countdown
              ? effectiveSeconds
              : null,
        ),
      );
    }
    return sessions;
  }

  static bool _sameLocalDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _iso(DateTime local) => local.toUtc().toIso8601String();
}

class _Draft {
  const _Draft({required this.start, required this.end, required this.minutes});

  final DateTime start;
  final DateTime end;
  final int minutes;
}
