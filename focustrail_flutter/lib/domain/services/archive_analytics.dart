import 'dart:math' as math;

import '../../core/utils/date_key.dart';
import '../../core/utils/format.dart';
import '../models/enums.dart';
import '../models/focus_session.dart';
import '../models/focus_tag.dart';

class ArchiveRangeWindow {
  const ArchiveRangeWindow({
    required this.range,
    required this.now,
    required this.today,
    required this.start,
    required this.end,
    required this.previousStart,
    required this.previousEnd,
    required this.rangeLabel,
    required this.periodName,
  });

  final StatsRange range;
  final DateTime now;
  final DateTime today;
  final DateTime start;
  final DateTime end;
  final DateTime previousStart;
  final DateTime previousEnd;
  final String rangeLabel;
  final String periodName;
}

class ArchiveSummary {
  const ArchiveSummary({
    required this.totalMinutes,
    required this.count,
    required this.activeDays,
    required this.avgDailyMin,
    required this.meters,
    required this.purityPct,
    required this.deltaPct,
  });

  final int totalMinutes;
  final int count;
  final int activeDays;
  final int avgDailyMin;
  final double meters;
  final int? purityPct;
  final int? deltaPct;
}

class ArchiveTrendItem {
  const ArchiveTrendItem({
    required this.key,
    required this.label,
    required this.minutes,
    required this.sessionsCount,
    required this.isCurrent,
  });

  final String key;
  final String label;
  final int minutes;
  final int sessionsCount;
  final bool isCurrent;
}

class ArchiveHeatmapCell {
  const ArchiveHeatmapCell({
    required this.dateKey,
    required this.label,
    required this.minutes,
    required this.sessionsCount,
    required this.level,
    required this.topTagName,
    required this.isFuture,
  });

  final String dateKey;
  final String label;
  final int minutes;
  final int sessionsCount;
  final int level;
  final String? topTagName;
  final bool isFuture;
}

class ArchiveHeatmap {
  const ArchiveHeatmap({required this.columns, required this.months});

  final List<List<ArchiveHeatmapCell>> columns;
  final List<String> months;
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
  });

  final List<ArchiveHourlyBucket> buckets;
  final String peakWindowLabel;
  final bool hasEnoughData;
  final int? peakStartHour;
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
  static const String fallbackTagName = '静心探索';
  static const int heatmapWeeks = 16;

  ArchiveRangeWindow window(StatsRange range, DateTime now) {
    final DateTime local = now.toLocal();
    final DateTime today = DateTime(local.year, local.month, local.day);
    final DateTime start;
    final DateTime end;
    final DateTime previousStart;
    final DateTime previousEnd;

    switch (range) {
      case StatsRange.day:
        start = today;
        end = _nextDay(today);
        previousStart = _addDays(today, -1);
        previousEnd = today;
      case StatsRange.week:
        start = _startOfWeek(today);
        end = _nextDay(today);
        previousStart = _addDays(start, -7);
        previousEnd = start;
      case StatsRange.month:
        start = DateTime(today.year, today.month, 1);
        end = _nextDay(today);
        previousStart = DateTime(today.year, today.month - 1, 1);
        previousEnd = start;
      case StatsRange.year:
        start = DateTime(today.year, 1, 1);
        end = _nextDay(today);
        previousStart = DateTime(today.year - 1, 1, 1);
        previousEnd = start;
    }

    return ArchiveRangeWindow(
      range: range,
      now: local,
      today: today,
      start: start,
      end: end,
      previousStart: previousStart,
      previousEnd: previousEnd,
      rangeLabel: _rangeLabel(range, start, today),
      periodName: switch (range) {
        StatsRange.day => '今日',
        StatsRange.week => '本周',
        StatsRange.month => '本月',
        StatsRange.year => '今年',
      },
    );
  }

  DateTime sessionTime(FocusSession session) => parseIsoLocal(
    session.endedAt.isNotEmpty ? session.endedAt : session.startedAt,
  );

  int sessionMinutes(FocusSession session) {
    if (session.effectiveSeconds <= 0) return 0;
    final int rounded = (session.effectiveSeconds / 60).round();
    return rounded < 1 ? 1 : rounded;
  }

  String sessionTagId(FocusSession session) =>
      session.tagId ?? fallbackTagId;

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
        sessionDateKey(
          endedAt: session.endedAt,
          startedAt: session.startedAt,
        ),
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
      count: count,
      activeDays: activeDays,
      avgDailyMin: activeDays == 0
          ? 0
          : (totalMinutes / activeDays).round(),
      meters: meters,
      purityPct: count == 0
          ? null
          : (zeroDistraction / count * 100).round(),
      deltaPct: previousMinutes == 0
          ? null
          : ((totalMinutes - previousMinutes) / previousMinutes * 100).round(),
    );
  }

  List<ArchiveTrendItem> buildTrend({
    required List<FocusSession> scoped,
    required ArchiveRangeWindow window,
  }) {
    switch (window.range) {
      case StatsRange.day:
        return List<ArchiveTrendItem>.generate(24, (int hour) {
          final List<FocusSession> bucket = scoped
              .where(
                (FocusSession session) => sessionTime(session).hour == hour,
              )
              .toList(growable: false);
          return ArchiveTrendItem(
            key: 'hour-$hour',
            label: hour % 3 == 0 ? pad2(hour) : '',
            minutes: _sumMinutes(bucket),
            sessionsCount: bucket.length,
            isCurrent: hour == window.now.hour,
          );
        });
      case StatsRange.week:
        return List<ArchiveTrendItem>.generate(7, (int index) {
          final DateTime day = _addDays(window.start, index);
          final String key = dateKey(day);
          final List<FocusSession> bucket = scoped
              .where(
                (FocusSession session) =>
                    dateKey(sessionTime(session)) == key,
              )
              .toList(growable: false);
          return ArchiveTrendItem(
            key: key,
            label: const <String>['一', '二', '三', '四', '五', '六', '日'][index],
            minutes: _sumMinutes(bucket),
            sessionsCount: bucket.length,
            isCurrent: key == dateKey(window.today),
          );
        });
      case StatsRange.month:
        final int weeks = (window.today.day + 6) ~/ 7;
        return List<ArchiveTrendItem>.generate(weeks, (int index) {
          final int fromDay = 1 + index * 7;
          final int toDay = math.min(window.today.day, 7 + index * 7);
          final List<FocusSession> bucket = scoped
              .where((FocusSession session) {
                final int day = sessionTime(session).day;
                return day >= fromDay && day <= toDay;
              })
              .toList(growable: false);
          return ArchiveTrendItem(
            key: 'week-$index',
            label: '${index + 1}周',
            minutes: _sumMinutes(bucket),
            sessionsCount: bucket.length,
            isCurrent:
                window.today.day >= fromDay && window.today.day <= toDay,
          );
        });
      case StatsRange.year:
        return List<ArchiveTrendItem>.generate(12, (int index) {
          final int month = index + 1;
          final List<FocusSession> bucket = scoped
              .where((FocusSession session) {
                final DateTime time = sessionTime(session);
                return time.year == window.today.year &&
                    time.month == month;
              })
              .toList(growable: false);
          return ArchiveTrendItem(
            key: 'month-$month',
            label: '$month月',
            minutes: _sumMinutes(bucket),
            sessionsCount: bucket.length,
            isCurrent: month == window.today.month,
          );
        });
    }
  }

  ArchiveHeatmap buildHeatmap({
    required List<FocusSession> sessions,
    required DateTime today,
    required List<FocusTag> tags,
    required String tagFilter,
  }) {
    final DateTime anchor = DateTime(today.year, today.month, today.day);
    final DateTime start = _addDays(
      _startOfWeek(anchor),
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

    final Map<String, String> tagNameMap = <String, String>{
      for (final FocusTag tag in tags) tag.id: tag.name,
    };
    final List<List<ArchiveHeatmapCell>> columns =
        <List<ArchiveHeatmapCell>>[];
    final List<String> months = <String>[];
    String previousMonthKey = '';

    for (int week = 0; week < heatmapWeeks; week += 1) {
      final DateTime columnStart = _addDays(start, week * 7);
      final String monthKey = '${columnStart.year}-${columnStart.month}';
      months.add(
        week == 0 || monthKey != previousMonthKey
            ? '${columnStart.month}月'
            : '',
      );
      previousMonthKey = monthKey;

      final List<ArchiveHeatmapCell> column = <ArchiveHeatmapCell>[];
      for (int day = 0; day < 7; day += 1) {
        final DateTime date = _addDays(columnStart, day);
        final String key = dateKey(date);
        final bool future = date.isAfter(anchor);
        final int minutes = future ? 0 : (minutesByDate[key] ?? 0);
        final int count = future ? 0 : (countByDate[key] ?? 0);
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

        String? topTagName;
        final Map<String, int>? tagMap = tagMinutesByDate[key];
        if (!future && tagMap != null && tagMap.isNotEmpty) {
          String bestId = '';
          int bestMinutes = -1;
          for (final MapEntry<String, int> entry in tagMap.entries) {
            if (entry.value > bestMinutes) {
              bestMinutes = entry.value;
              bestId = entry.key;
            }
          }
          topTagName = tagNameMap[bestId] ?? fallbackTagName;
        }

        column.add(
          ArchiveHeatmapCell(
            dateKey: key,
            label: formatMonthDay(date),
            minutes: minutes,
            sessionsCount: count,
            level: level,
            topTagName: topTagName,
            isFuture: future,
          ),
        );
      }
      columns.add(column);
    }

    return ArchiveHeatmap(columns: columns, months: months);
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
          name: tagNameMap[entry.key] ?? fallbackTagName,
          minutes: entry.value,
          pct: totalMinutes == 0
              ? 0
              : (entry.value / totalMinutes * 100).round(),
        ),
    ];
  }

  ArchiveHourlyDistribution buildHourly({
    required List<FocusSession> scoped,
  }) {
    final List<int> minutes = List<int>.filled(24, 0);
    final List<int> counts = List<int>.filled(24, 0);
    for (final FocusSession session in scoped) {
      final int hour = sessionTime(session).hour;
      minutes[hour] += sessionMinutes(session);
      counts[hour] += 1;
    }

    int peakHour = 0;
    int peakSum = 0;
    for (int hour = 0; hour < 23; hour += 1) {
      final int sum = minutes[hour] + minutes[hour + 1];
      if (sum > peakSum) {
        peakSum = sum;
        peakHour = hour;
      }
    }
    final bool hasEnoughData = peakSum > 0;

    return ArchiveHourlyDistribution(
      buckets: List<ArchiveHourlyBucket>.generate(
        24,
        (int hour) => ArchiveHourlyBucket(
          hour: hour,
          minutes: minutes[hour],
          sessionsCount: counts[hour],
        ),
      ),
      peakWindowLabel: hasEnoughData
          ? '${pad2(peakHour)}:00–${pad2(peakHour + 2)}:00'
          : '暂无足够记录',
      hasEnoughData: hasEnoughData,
      peakStartHour: hasEnoughData ? peakHour : null,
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
    required StatsRange range,
    required String tagFilter,
    required DateTime now,
  }) {
    final ArchiveRangeWindow window = this.window(range, now);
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
      today: window.today,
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
      summary: buildSummary(
        scoped: periodSessions,
        previous: previousSessions,
      ),
      trendItems: trendItems,
      heatmap: heatmap,
      tagItems: buildTagBreakdown(
        scopedAllTags: allPeriodSessions,
        tags: tags,
      ),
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

  String _rangeLabel(StatsRange range, DateTime start, DateTime today) {
    switch (range) {
      case StatsRange.day:
        return formatMonthDay(today);
      case StatsRange.week:
      case StatsRange.month:
        return '${formatMonthDay(start)}—${formatMonthDay(today)}';
      case StatsRange.year:
        return '${today.year}年';
    }
  }

  DateTime _startOfWeek(DateTime day) =>
      _addDays(day, -(day.weekday - DateTime.monday));

  DateTime _addDays(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  DateTime _nextDay(DateTime day) => _addDays(day, 1);
}