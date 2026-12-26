import 'dart:math' as math;

import '../../domain/support/date_key.dart';
import '../../domain/support/format.dart';
import '../models/focus_session.dart';
import '../models/focus_tag.dart';
import 'trek_progress_engine.dart';

/// 足迹页浏览粒度。
///
/// `StatsRange` 保留给旧引擎与对拍资产，足迹页不再依赖它。
enum ArchivePeriod { day, week, month, custom }

/// 含首尾的 dateOnly 自定义区间；仅 `period == custom` 时使用。
///
/// 值对象：实现 `==` / `hashCode`，供 `AnalyticsFilter` 与 Riverpod 判等。
class ArchiveDateRange {
  const ArchiveDateRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  /// 含首尾天数；按 UTC 日历日差计算，避免夏令时 23/25 小时日少算一天。
  int get dayCount => _calendarDayDiff(start, end) + 1;

  /// 等长平移（日历日，不跨 DST 少算一天）。
  ArchiveDateRange shiftDays(int days) =>
      ArchiveDateRange(start: _addDays(start, days), end: _addDays(end, days));

  @override
  bool operator ==(Object other) =>
      other is ArchiveDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'ArchiveDateRange(${dateKey(start)}..${dateKey(end)})';
}

/// 趋势桶元信息（无统计值），由领域层生成供 UI 格式化标签。
class ArchiveTrendBucket {
  const ArchiveTrendBucket({
    required this.key,
    required this.startDate,
    required this.endDate,
    required this.bucketUnit,
  });

  final String key;
  final DateTime startDate;
  final DateTime endDate;
  final String bucketUnit;
}

/// 统计范围窗口。
///
/// 只产出结构化时间边界与周期元信息；「今日/本周」「12月3日—17日」这类
/// 展示串由 UI 用 `archive_l10n` 还原。
class ArchiveRangeWindow {
  const ArchiveRangeWindow({
    required this.period,
    required this.anchorDate,
    required this.customRange,
    required this.now,
    required this.today,
    required this.start,
    required this.end,
    required this.previousStart,
    required this.previousEnd,
    required this.isCurrent,
    required this.isCustom,
    required this.endsToday,
    required this.heatmapAnchorDate,
  });

  final ArchivePeriod period;

  /// 日/周/月解析后的实际锚点（dateOnly）；custom 或当前周期为 null。
  final DateTime? anchorDate;
  final ArchiveDateRange? customRange;
  final DateTime now;
  final DateTime today;
  final DateTime start;
  final DateTime end;
  final DateTime previousStart;
  final DateTime previousEnd;

  /// 仅日/周/月当前周期为 true；过去周期与自定义均为 false。
  final bool isCurrent;
  final bool isCustom;

  /// 窗口是否包含今天（自定义为 `customRange.end == today`）。
  final bool endsToday;

  /// 坚持日历锚点：所选范围的最后一天。
  final DateTime heatmapAnchorDate;
}

class ArchiveSummary {
  const ArchiveSummary({
    required this.totalMinutes,
    required this.previousTotalMinutes,
    required this.count,
    required this.activeDays,
    required this.avgDailyMin,
    required this.meters,
    required this.purityPct,
    required this.deltaPct,
  });

  final int totalMinutes;
  final int previousTotalMinutes;
  final int count;
  final int activeDays;
  final int avgDailyMin;
  final double meters;
  final int? purityPct;
  final int? deltaPct;
}

/// 趋势柱；`key` 为选中标识，`startDate`/`endDate`（含首尾）与
/// `bucketUnit`（hour/day/range/month）供 UI 格式化标签。
class ArchiveTrendItem {
  const ArchiveTrendItem({
    required this.key,
    required this.startDate,
    required this.endDate,
    required this.bucketUnit,
    required this.minutes,
    required this.sessionsCount,
    required this.isCurrent,
  });

  final String key;
  final DateTime startDate;
  final DateTime endDate;
  final String bucketUnit;
  final int minutes;
  final int sessionsCount;
  final bool isCurrent;
}

/// 热力单元格；只有结构化值，日期文案由 UI 从 `dateKey` 还原。
class ArchiveHeatmapCell {
  const ArchiveHeatmapCell({
    required this.dateKey,
    required this.minutes,
    required this.sessionsCount,
    required this.level,
    required this.topTagId,
    required this.isDisabled,
  });

  final String dateKey;
  final int minutes;
  final int sessionsCount;
  final int level;

  /// 当日时长最高的标签 id，由 UI 按当前语言解析；不再输出原始标签名。
  final String? topTagId;

  /// 超出日历锚点即禁用（不一定是未来日期）。
  final bool isDisabled;
}

class ArchiveHeatmap {
  const ArchiveHeatmap({required this.columns, required this.monthKeys});

  final List<List<ArchiveHeatmapCell>> columns;

  /// 每列首格的月份键（`YYYY-M`），非月份切换处为空串。
  final List<String> monthKeys;
}

class ArchiveTagItem {
  const ArchiveTagItem({
    required this.tagId,
    required this.name,
    required this.minutes,
    required this.pct,
  });

  final String tagId;
  final String name;
  final int minutes;
  final int pct;
}

class ArchiveHourlyBucket {
  const ArchiveHourlyBucket({
    required this.hour,
    required this.minutes,
    required this.sessionsCount,
  });

  final int hour;
  final int minutes;
  final int sessionsCount;
}

class ArchiveHourlyDistribution {
  const ArchiveHourlyDistribution({
    required this.buckets,
    required this.peakWindowLabel,
    required this.hasEnoughData,
    required this.peakStartHour,
    required this.sampleCount,
    required this.distinctDays,
  });

  final List<ArchiveHourlyBucket> buckets;

  /// 纯数字窗口（`09:00–11:00`）或空串；提示文案由 UI 用 ARB 兜底。
  final String peakWindowLabel;
  final bool hasEnoughData;
  final int? peakStartHour;
  final int sampleCount;
  final int distinctDays;
}

class ArchiveAnalyticsData {
  const ArchiveAnalyticsData({
    required this.window,
    required this.summary,
    required this.trendItems,
    required this.heatmap,
    required this.tagItems,
    required this.hourly,
    required this.periodSessions,
    required this.hasAnySessions,
    required this.hasSessionsInRange,
    required this.maxTrendMinutes,
    required this.maxHourMinutes,
  });

  final ArchiveRangeWindow window;
  final ArchiveSummary summary;
  final List<ArchiveTrendItem> trendItems;
  final ArchiveHeatmap heatmap;
  final List<ArchiveTagItem> tagItems;
  final ArchiveHourlyDistribution hourly;
  final List<FocusSession> periodSessions;
  final bool hasAnySessions;
  final bool hasSessionsInRange;
  final int maxTrendMinutes;
  final int maxHourMinutes;
}

class ArchiveAnalytics {
  const ArchiveAnalytics();

  static const String allTags = 'all';
  static const String fallbackTagId = 'tag-explore';
  static const int heatmapWeeks = 16;
  static const int minCustomDays = 2;
  static const int maxCustomDays = 366;
  static const int hourlyMinSessions = 5;
  static const int hourlyMinDistinctDays = 3;

  /// 日/周/月所选周期起始日（dateOnly）；custom 原样返回 dateOnly。
  static DateTime startOfPeriod(ArchivePeriod period, DateTime date) {
    final DateTime day = dateOnly(date);
    switch (period) {
      case ArchivePeriod.day:
        return day;
      case ArchivePeriod.week:
        return _addDays(day, -(day.weekday - DateTime.monday));
      case ArchivePeriod.month:
        return DateTime(day.year, day.month, 1);
      case ArchivePeriod.custom:
        return day;
    }
  }

  /// 锚点归一：未来锚点、或所在周期包含今天时一律返回 null。
  static DateTime? normalizeAnchor(
    ArchivePeriod period,
    DateTime? anchorDate,
    DateTime now,
  ) {
    if (period == ArchivePeriod.custom || anchorDate == null) return null;
    final DateTime today = dateOnly(now);
    final DateTime anchor = dateOnly(anchorDate);
    if (anchor.isAfter(today)) return null;
    final DateTime periodStart = startOfPeriod(period, anchor);
    if (periodStart.isAfter(today)) return null;
    switch (period) {
      case ArchivePeriod.day:
        return periodStart == today ? null : anchor;
      case ArchivePeriod.week:
        return periodStart == startOfPeriod(ArchivePeriod.week, today)
            ? null
            : anchor;
      case ArchivePeriod.month:
        return periodStart == startOfPeriod(ArchivePeriod.month, today)
            ? null
            : anchor;
      case ArchivePeriod.custom:
        return null;
    }
  }

  /// 上一完整周期的锚点（保留周内星期 / 月内日号并夹到月末）。
  static DateTime previousAnchor(
    ArchivePeriod period,
    DateTime anchorDate, {
    DateTime? now,
  }) {
    final DateTime anchor = dateOnly(anchorDate);
    switch (period) {
      case ArchivePeriod.day:
        return _addDays(anchor, -1);
      case ArchivePeriod.week:
        return _addDays(anchor, -7);
      case ArchivePeriod.month:
        final DateTime prevMonth = DateTime(anchor.year, anchor.month - 1, 1);
        final int lastDay = _daysInMonth(prevMonth.year, prevMonth.month);
        return DateTime(
          prevMonth.year,
          prevMonth.month,
          math.min(anchor.day, lastDay),
        );
      case ArchivePeriod.custom:
        throw ArgumentError('previousAnchor does not support custom period');
    }
  }

  /// 下一完整周期的锚点（保留周内星期 / 月内日号并夹到月末）。
  static DateTime nextAnchor(
    ArchivePeriod period,
    DateTime anchorDate, {
    DateTime? now,
  }) {
    final DateTime anchor = dateOnly(anchorDate);
    switch (period) {
      case ArchivePeriod.day:
        return _addDays(anchor, 1);
      case ArchivePeriod.week:
        return _addDays(anchor, 7);
      case ArchivePeriod.month:
        final DateTime nextMonth = DateTime(anchor.year, anchor.month + 1, 1);
        final int lastDay = _daysInMonth(nextMonth.year, nextMonth.month);
        return DateTime(
          nextMonth.year,
          nextMonth.month,
          math.min(anchor.day, lastDay),
        );
      case ArchivePeriod.custom:
        throw ArgumentError('nextAnchor does not support custom period');
    }
  }

  /// 自定义区间的桶数（见 `customTrendBucket` 分桶规则）。
  static int customTrendBucketCount(ArchiveDateRange range) {
    final int days = range.dayCount;
    if (days <= 31) return days;
    if (days <= 120) return (days / 7).ceil();
    int count = 0;
    DateTime cursor = DateTime(range.start.year, range.start.month, 1);
    final DateTime endMonth = DateTime(range.end.year, range.end.month, 1);
    while (!cursor.isAfter(endMonth)) {
      count += 1;
      cursor = DateTime(cursor.year, cursor.month + 1, 1);
    }
    return count;
  }

  /// 自定义区间第 [index] 个趋势桶的元信息：
  /// 2–31 天按日、32–120 天按 7 天段、121–366 天按自然月裁剪。
  static ArchiveTrendBucket customTrendBucket(
    ArchiveDateRange range,
    int index,
  ) {
    final int days = range.dayCount;
    if (days <= 31) {
      final DateTime day = _addDays(range.start, index);
      return ArchiveTrendBucket(
        key: 'day-${dateKey(day)}',
        startDate: day,
        endDate: day,
        bucketUnit: 'day',
      );
    }
    if (days <= 120) {
      final DateTime from = _addDays(range.start, index * 7);
      final DateTime to = _addDays(from, 6);
      final DateTime clippedTo = to.isAfter(range.end) ? range.end : to;
      return ArchiveTrendBucket(
        key: 'span-$index',
        startDate: from,
        endDate: clippedTo,
        bucketUnit: 'range',
      );
    }
    DateTime cursor = DateTime(range.start.year, range.start.month, 1);
    for (int i = 0; i < index; i += 1) {
      cursor = DateTime(cursor.year, cursor.month + 1, 1);
    }
    final DateTime monthEnd = DateTime(cursor.year, cursor.month + 1, 0);
    final DateTime from = cursor.isBefore(range.start) ? range.start : cursor;
    final DateTime to = monthEnd.isAfter(range.end) ? range.end : monthEnd;
    return ArchiveTrendBucket(
      key: 'month-${cursor.year}-${pad2(cursor.month)}',
      startDate: from,
      endDate: to,
      bucketUnit: 'month',
    );
  }

  /// 计算窗口；非法自定义区间与未来锚点在 domain 侧兜底。
  ArchiveRangeWindow window(
    ArchivePeriod period,
    DateTime now, {
    DateTime? anchorDate,
    ArchiveDateRange? customRange,
  }) {
    final DateTime local = now.toLocal();
    final DateTime today = dateOnly(local);
    final DateTime tomorrow = _addDays(today, 1);

    if (period == ArchivePeriod.custom) {
      final ArchiveDateRange? range = customRange;
      if (range == null) {
        throw ArgumentError('custom period requires customRange');
      }
      if (!_isDateOnly(range.start) || !_isDateOnly(range.end)) {
        throw ArgumentError('customRange start/end must be dateOnly');
      }
      if (!range.end.isAfter(range.start)) {
        throw ArgumentError('customRange end must be after start');
      }
      if (range.dayCount < minCustomDays || range.dayCount > maxCustomDays) {
        throw ArgumentError(
          'customRange dayCount must be between $minCustomDays and $maxCustomDays',
        );
      }
      if (range.end.isAfter(today)) {
        throw ArgumentError('customRange end must not be after today');
      }
      final int days = range.dayCount;
      return ArchiveRangeWindow(
        period: period,
        anchorDate: null,
        customRange: range,
        now: local,
        today: today,
        start: range.start,
        end: _addDays(range.end, 1),
        previousStart: _addDays(range.start, -days),
        previousEnd: range.start,
        isCurrent: false,
        isCustom: true,
        endsToday: range.end == today,
        heatmapAnchorDate: range.end,
      );
    }

    if (customRange != null) {
      throw ArgumentError('customRange is only valid for custom period');
    }

    final DateTime? anchor = normalizeAnchor(period, anchorDate, local);
    final bool isCurrent = anchor == null;
    final DateTime start = isCurrent
        ? startOfPeriod(period, today)
        : startOfPeriod(period, anchor);
    final DateTime end;
    final DateTime previousStart;
    final DateTime previousEnd;
    final DateTime heatmapAnchorDate;

    if (isCurrent) {
      end = tomorrow;
      final Duration elapsed = local.difference(start);
      switch (period) {
        case ArchivePeriod.day:
          previousStart = _addDays(start, -1);
        case ArchivePeriod.week:
          previousStart = _addDays(start, -7);
        case ArchivePeriod.month:
          previousStart = DateTime(start.year, start.month - 1, 1);
        case ArchivePeriod.custom:
          throw ArgumentError('unreachable');
      }
      final DateTime capped = previousStart.add(elapsed);
      previousEnd = capped.isAfter(start) ? start : capped;
      heatmapAnchorDate = today;
    } else {
      final DateTime periodEnd = switch (period) {
        ArchivePeriod.day => _addDays(start, 1),
        ArchivePeriod.week => _addDays(start, 7),
        ArchivePeriod.month => DateTime(start.year, start.month + 1, 1),
        ArchivePeriod.custom => throw ArgumentError('unreachable'),
      };
      end = periodEnd;
      switch (period) {
        case ArchivePeriod.day:
          previousStart = _addDays(start, -1);
        case ArchivePeriod.week:
          previousStart = _addDays(start, -7);
        case ArchivePeriod.month:
          previousStart = DateTime(start.year, start.month - 1, 1);
        case ArchivePeriod.custom:
          throw ArgumentError('unreachable');
      }
      previousEnd = start;
      heatmapAnchorDate = _addDays(end, -1);
    }

    return ArchiveRangeWindow(
      period: period,
      anchorDate: anchor,
      customRange: null,
      now: local,
      today: today,
      start: start,
      end: end,
      previousStart: previousStart,
      previousEnd: previousEnd,
      isCurrent: isCurrent,
      isCustom: false,
      endsToday: end.isAfter(today),
      heatmapAnchorDate: heatmapAnchorDate,
    );
  }

  /// 会话归属时间（按 endedAt，缺失用 startedAt）。
  DateTime sessionTime(FocusSession session) => parseIsoLocal(
    session.endedAt.isNotEmpty ? session.endedAt : session.startedAt,
  );

  /// 会话开始时间（按 startedAt，缺失用 endedAt）；小时统计走此口径。
  DateTime sessionStartTime(FocusSession session) => parseIsoLocal(
    session.startedAt.isNotEmpty ? session.startedAt : session.endedAt,
  );

  int sessionMinutes(FocusSession session) =>
      const TrekProgressEngine().sessionMinutes(session);

  String sessionTagId(FocusSession session) => session.tagId ?? fallbackTagId;

  List<FocusSession> filterSessions({
    required List<FocusSession> sessions,
    required DateTime start,
    required DateTime end,
    required String tagFilter,
  }) {
    final List<FocusSession> result = <FocusSession>[];
    for (final FocusSession session in sessions) {
      final DateTime time = sessionTime(session);
      if (time.isBefore(start) || !time.isBefore(end)) continue;
      if (tagFilter != allTags && sessionTagId(session) != tagFilter) continue;
      result.add(session);
    }
    return result;
  }

  ArchiveSummary buildSummary({
    required List<FocusSession> scoped,
    required List<FocusSession> previous,
  }) {
    final int totalMinutes = _sumMinutes(scoped);
    final int previousMinutes = _sumMinutes(previous);
    final int count = scoped.length;
    final int activeDays = <String>{
      for (final FocusSession session in scoped)
        sessionDateKey(endedAt: session.endedAt, startedAt: session.startedAt),
    }.length;
    final int zeroDistraction = scoped
        .where((FocusSession session) => session.distractCount == 0)
        .length;
    final double meters = scoped.fold<double>(
      0,
      (double sum, FocusSession session) => sum + session.metersEarned,
    );

    return ArchiveSummary(
      totalMinutes: totalMinutes,
      previousTotalMinutes: previousMinutes,
      count: count,
      activeDays: activeDays,
      avgDailyMin: activeDays == 0 ? 0 : (totalMinutes / activeDays).round(),
      meters: meters,
      purityPct: count == 0 ? null : (zeroDistraction / count * 100).round(),
      deltaPct: previousMinutes == 0
          ? null
          : ((totalMinutes - previousMinutes) / previousMinutes * 100).round(),
    );
  }

  List<ArchiveTrendItem> buildTrend({
    required List<FocusSession> scoped,
    required ArchiveRangeWindow window,
  }) {
    switch (window.period) {
      case ArchivePeriod.day:
        return List<ArchiveTrendItem>.generate(24, (int hour) {
          final List<FocusSession> bucket = scoped
              .where(
                (FocusSession session) =>
                    sessionStartTime(session).hour == hour,
              )
              .toList(growable: false);
          return ArchiveTrendItem(
            key: 'hour-$hour',
            startDate: window.today,
            endDate: window.today,
            bucketUnit: 'hour',
            minutes: _sumMinutes(bucket),
            sessionsCount: bucket.length,
            isCurrent: window.isCurrent && hour == window.now.hour,
          );
        });
      case ArchivePeriod.week:
        return List<ArchiveTrendItem>.generate(7, (int index) {
          final DateTime day = _addDays(window.start, index);
          final String key = dateKey(day);
          final List<FocusSession> bucket = scoped
              .where(
                (FocusSession session) => dateKey(sessionTime(session)) == key,
              )
              .toList(growable: false);
          return ArchiveTrendItem(
            key: key,
            startDate: day,
            endDate: day,
            bucketUnit: 'day',
            minutes: _sumMinutes(bucket),
            sessionsCount: bucket.length,
            isCurrent: window.isCurrent && key == dateKey(window.today),
          );
        });
      case ArchivePeriod.month:
        final int bucketCount = window.isCurrent
            ? (window.today.day + 6) ~/ 7
            : (DateTime(window.start.year, window.start.month + 1, 0).day +
                      6) ~/
                  7;
        final int lastDay = window.isCurrent
            ? window.today.day
            : DateTime(window.start.year, window.start.month + 1, 0).day;
        return List<ArchiveTrendItem>.generate(bucketCount, (int index) {
          final int fromDay = 1 + index * 7;
          final int toDay = math.min(lastDay, 7 + index * 7);
          final DateTime from = DateTime(
            window.start.year,
            window.start.month,
            fromDay,
          );
          final DateTime to = DateTime(
            window.start.year,
            window.start.month,
            toDay,
          );
          final List<FocusSession> bucket = scoped
              .where((FocusSession session) {
                final DateTime time = sessionTime(session);
                return time.year == window.start.year &&
                    time.month == window.start.month &&
                    time.day >= fromDay &&
                    time.day <= toDay;
              })
              .toList(growable: false);
          return ArchiveTrendItem(
            key: 'week-$index',
            startDate: from,
            endDate: to,
            bucketUnit: fromDay == toDay ? 'day' : 'range',
            minutes: _sumMinutes(bucket),
            sessionsCount: bucket.length,
            isCurrent:
                window.isCurrent &&
                window.today.day >= fromDay &&
                window.today.day <= toDay,
          );
        });
      case ArchivePeriod.custom:
        final ArchiveDateRange range = window.customRange!;
        return List<ArchiveTrendItem>.generate(customTrendBucketCount(range), (
          int index,
        ) {
          final ArchiveTrendBucket bucket = customTrendBucket(range, index);
          final List<FocusSession> inBucket = scoped
              .where((FocusSession session) {
                final DateTime day = dateOnly(sessionTime(session));
                return !day.isBefore(bucket.startDate) &&
                    !day.isAfter(bucket.endDate);
              })
              .toList(growable: false);
          return ArchiveTrendItem(
            key: bucket.key,
            startDate: bucket.startDate,
            endDate: bucket.endDate,
            bucketUnit: bucket.bucketUnit,
            minutes: _sumMinutes(inBucket),
            sessionsCount: inBucket.length,
            isCurrent:
                window.endsToday &&
                !window.today.isBefore(bucket.startDate) &&
                !window.today.isAfter(bucket.endDate),
          );
        });
    }
  }

  ArchiveHeatmap buildHeatmap({
    required List<FocusSession> sessions,
    required DateTime anchorDate,
    required List<FocusTag> tags,
    required String tagFilter,
  }) {
    final DateTime anchor = dateOnly(anchorDate);
    final DateTime start = _addDays(
      startOfPeriod(ArchivePeriod.week, anchor),
      -(heatmapWeeks - 1) * 7,
    );
    final DateTime end = _addDays(start, heatmapWeeks * 7);

    final Map<String, int> minutesByDate = <String, int>{};
    final Map<String, int> countByDate = <String, int>{};
    final Map<String, Map<String, int>> tagMinutesByDate =
        <String, Map<String, int>>{};

    for (final FocusSession session in sessions) {
      if (tagFilter != allTags && sessionTagId(session) != tagFilter) continue;
      final DateTime time = sessionTime(session);
      if (time.isBefore(start) || !time.isBefore(end)) continue;
      final String key = sessionDateKey(
        endedAt: session.endedAt,
        startedAt: session.startedAt,
      );
      final int minutes = sessionMinutes(session);
      minutesByDate.update(
        key,
        (int value) => value + minutes,
        ifAbsent: () => minutes,
      );
      countByDate.update(key, (int value) => value + 1, ifAbsent: () => 1);
      final Map<String, int> tagMap = tagMinutesByDate.putIfAbsent(
        key,
        () => <String, int>{},
      );
      final String tagId = sessionTagId(session);
      tagMap.update(
        tagId,
        (int value) => value + minutes,
        ifAbsent: () => minutes,
      );
    }

    final List<List<ArchiveHeatmapCell>> columns = <List<ArchiveHeatmapCell>>[];
    final List<String> monthKeys = <String>[];
    String previousMonthKey = '';

    for (int week = 0; week < heatmapWeeks; week += 1) {
      final DateTime columnStart = _addDays(start, week * 7);
      final String monthKey = '${columnStart.year}-${columnStart.month}';
      monthKeys.add(week == 0 || monthKey != previousMonthKey ? monthKey : '');
      previousMonthKey = monthKey;

      final List<ArchiveHeatmapCell> column = <ArchiveHeatmapCell>[];
      for (int day = 0; day < 7; day += 1) {
        final DateTime date = _addDays(columnStart, day);
        final String key = dateKey(date);
        final bool disabled = date.isAfter(anchor);
        final int minutes = disabled ? 0 : (minutesByDate[key] ?? 0);
        final int count = disabled ? 0 : (countByDate[key] ?? 0);
        int level = 0;
        if (minutes >= 120) {
          level = 4;
        } else if (minutes >= 60) {
          level = 3;
        } else if (minutes >= 30) {
          level = 2;
        } else if (minutes > 0) {
          level = 1;
        }

        String? topTagId;
        final Map<String, int>? tagMap = tagMinutesByDate[key];
        if (!disabled && tagMap != null && tagMap.isNotEmpty) {
          String bestId = '';
          int bestMinutes = -1;
          for (final MapEntry<String, int> entry in tagMap.entries) {
            if (entry.value > bestMinutes) {
              bestMinutes = entry.value;
              bestId = entry.key;
            }
          }
          topTagId = bestId;
        }

        column.add(
          ArchiveHeatmapCell(
            dateKey: key,
            minutes: minutes,
            sessionsCount: count,
            level: level,
            topTagId: topTagId,
            isDisabled: disabled,
          ),
        );
      }
      columns.add(column);
    }

    return ArchiveHeatmap(columns: columns, monthKeys: monthKeys);
  }

  List<ArchiveTagItem> buildTagBreakdown({
    required List<FocusSession> scopedAllTags,
    required List<FocusTag> tags,
  }) {
    final Map<String, int> minutesByTag = <String, int>{};
    for (final FocusSession session in scopedAllTags) {
      final String tagId = sessionTagId(session);
      final int minutes = sessionMinutes(session);
      minutesByTag.update(
        tagId,
        (int value) => value + minutes,
        ifAbsent: () => minutes,
      );
    }

    final Map<String, String> tagNameMap = <String, String>{
      for (final FocusTag tag in tags) tag.id: tag.name,
    };
    final List<MapEntry<String, int>> entries = minutesByTag.entries
        .where((MapEntry<String, int> entry) => entry.value > 0)
        .toList(growable: false);
    final Map<String, int> originalOrder = <String, int>{
      for (int index = 0; index < entries.length; index += 1)
        entries[index].key: index,
    };
    entries.sort((MapEntry<String, int> a, MapEntry<String, int> b) {
      final int byMinutes = b.value.compareTo(a.value);
      if (byMinutes != 0) return byMinutes;
      return originalOrder[a.key]!.compareTo(originalOrder[b.key]!);
    });

    final int totalMinutes = entries.fold<int>(
      0,
      (int sum, MapEntry<String, int> entry) => sum + entry.value,
    );

    return <ArchiveTagItem>[
      for (final MapEntry<String, int> entry in entries)
        ArchiveTagItem(
          tagId: entry.key,
          name: tagNameMap[entry.key] ?? '',
          minutes: entry.value,
          pct: totalMinutes == 0
              ? 0
              : (entry.value / totalMinutes * 100).round(),
        ),
    ];
  }

  /// 24 桶按 `startedAt.hour` 统计（日期归属仍按 `endedAt`）。
  ///
  /// 峰值窗口为连续两小时之和最大；平局优先首小时时长更大的窗口；
  /// 至少 5 段专注且分布在至少 3 个不同日期才给出峰值窗口。
  ArchiveHourlyDistribution buildHourly({required List<FocusSession> scoped}) {
    final List<int> minutes = List<int>.filled(24, 0);
    final List<int> counts = List<int>.filled(24, 0);
    final Set<String> distinctDays = <String>{};
    for (final FocusSession session in scoped) {
      final int hour = sessionStartTime(session).hour;
      minutes[hour] += sessionMinutes(session);
      counts[hour] += 1;
      distinctDays.add(
        sessionDateKey(endedAt: session.endedAt, startedAt: session.startedAt),
      );
    }

    final bool hasEnoughData =
        scoped.length >= hourlyMinSessions &&
        distinctDays.length >= hourlyMinDistinctDays;

    int peakHour = 0;
    int peakSum = 0;
    int peakFirstHour = -1;
    for (int hour = 0; hour < 23; hour += 1) {
      final int sum = minutes[hour] + minutes[hour + 1];
      if (sum > peakSum ||
          (hasEnoughData &&
              sum == peakSum &&
              sum > 0 &&
              minutes[hour] > peakFirstHour)) {
        peakSum = sum;
        peakHour = hour;
        peakFirstHour = minutes[hour];
      }
    }
    final bool peakAvailable = hasEnoughData && peakSum > 0;

    return ArchiveHourlyDistribution(
      buckets: List<ArchiveHourlyBucket>.generate(
        24,
        (int hour) => ArchiveHourlyBucket(
          hour: hour,
          minutes: minutes[hour],
          sessionsCount: counts[hour],
        ),
      ),
      peakWindowLabel: peakAvailable
          ? '${pad2(peakHour)}:00–${pad2(peakHour + 2)}:00'
          : '',
      hasEnoughData: peakAvailable,
      peakStartHour: peakAvailable ? peakHour : null,
      sampleCount: scoped.length,
      distinctDays: distinctDays.length,
    );
  }

  List<FocusSession> sessionsOnDate({
    required List<FocusSession> sessions,
    required String dateKey,
    required String tagFilter,
  }) {
    final List<FocusSession> result = sessions
        .where((FocusSession session) {
          if (tagFilter != allTags && sessionTagId(session) != tagFilter) {
            return false;
          }
          return sessionDateKey(
                endedAt: session.endedAt,
                startedAt: session.startedAt,
              ) ==
              dateKey;
        })
        .toList(growable: false);
    return _sortedByEndedDesc(result);
  }

  ArchiveAnalyticsData buildData({
    required List<FocusSession> sessions,
    required List<FocusTag> tags,
    required ArchivePeriod period,
    DateTime? anchorDate,
    ArchiveDateRange? customRange,
    required String tagFilter,
    required DateTime now,
  }) {
    final ArchiveRangeWindow window = this.window(
      period,
      now,
      anchorDate: anchorDate,
      customRange: customRange,
    );
    final List<FocusSession> periodSessions = filterSessions(
      sessions: sessions,
      start: window.start,
      end: window.end,
      tagFilter: tagFilter,
    );
    final List<FocusSession> previousSessions = filterSessions(
      sessions: sessions,
      start: window.previousStart,
      end: window.previousEnd,
      tagFilter: tagFilter,
    );
    final List<FocusSession> allPeriodSessions = tagFilter == allTags
        ? periodSessions
        : filterSessions(
            sessions: sessions,
            start: window.start,
            end: window.end,
            tagFilter: allTags,
          );
    final List<ArchiveTrendItem> trendItems = buildTrend(
      scoped: periodSessions,
      window: window,
    );
    final ArchiveHeatmap heatmap = buildHeatmap(
      sessions: sessions,
      anchorDate: window.heatmapAnchorDate,
      tags: tags,
      tagFilter: tagFilter,
    );
    final ArchiveHourlyDistribution hourly = buildHourly(
      scoped: periodSessions,
    );

    int maxTrendMinutes = 60;
    for (final ArchiveTrendItem item in trendItems) {
      if (item.minutes > maxTrendMinutes) {
        maxTrendMinutes = item.minutes;
      }
    }
    int maxHourMinutes = 15;
    for (final ArchiveHourlyBucket bucket in hourly.buckets) {
      if (bucket.minutes > maxHourMinutes) {
        maxHourMinutes = bucket.minutes;
      }
    }

    return ArchiveAnalyticsData(
      window: window,
      summary: buildSummary(scoped: periodSessions, previous: previousSessions),
      trendItems: trendItems,
      heatmap: heatmap,
      tagItems: buildTagBreakdown(scopedAllTags: allPeriodSessions, tags: tags),
      hourly: hourly,
      periodSessions: _sortedByEndedDesc(periodSessions),
      hasAnySessions: sessions.isNotEmpty,
      hasSessionsInRange: sessions.any((FocusSession session) {
        final DateTime time = sessionTime(session);
        return !time.isBefore(window.start) && time.isBefore(window.end);
      }),
      maxTrendMinutes: maxTrendMinutes,
      maxHourMinutes: maxHourMinutes,
    );
  }

  int _sumMinutes(List<FocusSession> sessions) => sessions.fold<int>(
    0,
    (int sum, FocusSession session) => sum + sessionMinutes(session),
  );

  List<FocusSession> _sortedByEndedDesc(List<FocusSession> sessions) {
    final List<FocusSession> sorted = List<FocusSession>.of(sessions);
    sorted.sort(
      (FocusSession a, FocusSession b) =>
          sessionTime(b).compareTo(sessionTime(a)),
    );
    return sorted;
  }
}

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

bool _isDateOnly(DateTime value) =>
    value.hour == 0 &&
    value.minute == 0 &&
    value.second == 0 &&
    value.millisecond == 0 &&
    value.microsecond == 0;

DateTime _addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

int _calendarDayDiff(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;
