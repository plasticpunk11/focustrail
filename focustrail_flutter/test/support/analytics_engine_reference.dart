// 迁移期「Web 对拍参照物」，非运行时：生产统计唯一走 `ArchiveAnalytics`。
// 仅 `test/domain/analytics_summary_test.dart` 与 `golden_parity_test.dart` 引用。
import 'dart:math' as math;

import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';
import 'package:focustrail_flutter/domain/support/date_key.dart';
import 'package:focustrail_flutter/domain/support/format.dart';

/// 热力图单元格。
///
/// 只产出结构化值（日期键/分钟/等级），展示文案由 UI 按 locale 还原。
class HeatmapCell {
  const HeatmapCell({
    required this.dateKey,
    required this.minutes,
    required this.sessionsCount,
    required this.level,
    required this.topTagName,
  });

  final String dateKey;
  final int minutes;
  final int sessionsCount;
  final int level;
  final String? topTagName;

  Map<String, Object?> toJson() => <String, Object?>{
    'dateKey': dateKey,
    'minutes': minutes,
    'sessionsCount': sessionsCount,
    'level': level,
    'topTagName': topTagName,
  };
}

/// 趋势柱。
///
/// 只产出 `key`（日期键 / `YYYY-MM` / 周起点），轴标签由 UI 格式化。
class TrendBarItem {
  const TrendBarItem({
    required this.key,
    required this.minutes,
    required this.meters,
    required this.sessionsCount,
  });

  final String key;
  final int minutes;
  final double meters;
  final int sessionsCount;

  Map<String, Object?> toJson() => <String, Object?>{
    'key': key,
    'minutes': minutes,
    'meters': meters,
    'sessionsCount': sessionsCount,
  };
}

/// 标签占比项。
class TagBreakdownItem {
  const TagBreakdownItem({
    required this.tagId,
    required this.name,
    required this.minutes,
    required this.meters,
    required this.sessionsCount,
    required this.pct,
  });

  final String tagId;
  final String name;
  final int minutes;
  final double meters;
  final int sessionsCount;
  final int pct;

  Map<String, Object?> toJson() => <String, Object?>{
    'tagId': tagId,
    'name': name,
    'minutes': minutes,
    'meters': meters,
    'sessionsCount': sessionsCount,
    'pct': pct,
  };
}

/// 24 小时分布桶。
class HourlyBucket {
  const HourlyBucket({
    required this.hour,
    required this.minutes,
    required this.sessionsCount,
  });

  final int hour;
  final int minutes;
  final int sessionsCount;

  Map<String, Object?> toJson() => <String, Object?>{
    'hour': hour,
    'minutes': minutes,
    'sessionsCount': sessionsCount,
  };
}

/// 时段分布结果。
///
/// `peakWindowLabel` 只承载纯数字窗口（如 `09:00–11:00`）或空串，
/// 「暂无足够记录」等提示由 UI 按 ARB 兜底。
class HourlyDistribution {
  const HourlyDistribution({
    required this.buckets,
    required this.peakWindowLabel,
  });

  final List<HourlyBucket> buckets;
  final String peakWindowLabel;

  Map<String, Object?> toJson() => <String, Object?>{
    'buckets': buckets.map((HourlyBucket b) => b.toJson()).toList(),
    'peakWindowLabel': peakWindowLabel,
  };
}

/// 分析面板 KPI 汇总（对齐 Web `FocusAnalyticsPanel` 的 `summary` 计算）。
class AnalyticsSummary {
  const AnalyticsSummary({
    required this.totalSec,
    required this.totalMeters,
    required this.count,
    required this.purityPct,
    required this.avgDailyMin,
  });

  final double totalSec;
  final double totalMeters;
  final int count;
  final int purityPct;
  final int avgDailyMin;
}

/// 分析引擎（直译 `utils/analytics.ts`，附录 C.6）。
class AnalyticsEngine {
  const AnalyticsEngine();

  static const String allTags = 'all';
  static const String fallbackTagId = 'tag-explore';

  DateTime _now(DateTime? now) => now == null ? DateTime.now() : now.toLocal();

  DateTime _midnight(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  DateTime _addDays(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  DateTime _sessionTime(FocusSession s) =>
      parseIsoLocal(s.endedAt.isNotEmpty ? s.endedAt : s.startedAt);

  String _sessionTagId(FocusSession s) => s.tagId ?? fallbackTagId;

  /// 范围 + 标签筛选。
  List<FocusSession> filterSessionsByRangeAndTag(
    List<FocusSession> sessions,
    StatsRange range,
    String tagFilter, {
    DateTime? now,
  }) {
    final DateTime today = _midnight(_now(now));
    final DateTime cutoff = switch (range) {
      StatsRange.day => _addDays(today, -13),
      StatsRange.week => _addDays(today, -7 * 8 + 1),
      StatsRange.month => DateTime(today.year, today.month - 5, 1),
      StatsRange.year => DateTime(today.year, 1, 1),
    };

    return sessions
        .where((FocusSession s) {
          if (tagFilter != allTags && _sessionTagId(s) != tagFilter) {
            return false;
          }
          return !_sessionTime(s).isBefore(cutoff);
        })
        .toList(growable: false);
  }

  /// KPI 汇总：累计专注 / 里程产出 / 活跃日均 / 零分心纯净率。
  AnalyticsSummary buildSummary({
    required List<FocusSession> sessions,
    required StatsRange range,
    required String tagFilter,
    DateTime? now,
  }) {
    final List<FocusSession> scoped = filterSessionsByRangeAndTag(
      sessions,
      range,
      tagFilter,
      now: now,
    );
    final double totalSec = scoped.fold<double>(
      0,
      (double acc, FocusSession s) => acc + s.effectiveSeconds,
    );
    final double totalMeters = scoped.fold<double>(
      0,
      (double acc, FocusSession s) => acc + s.metersEarned,
    );
    final int count = scoped.length;
    final int zeroDistract = scoped
        .where((FocusSession s) => s.distractCount == 0)
        .length;
    final int purityPct = count > 0
        ? (zeroDistract / count * 100).round()
        : 100;

    final int spanDays = switch (range) {
      StatsRange.day => 14,
      StatsRange.week => 56,
      StatsRange.month => 180,
      StatsRange.year => 365,
    };
    final int activeDays = <String>{
      for (final FocusSession s in scoped) dateKey(_sessionTime(s)),
    }.length;
    final int avgDailyMin = activeDays > 0
        ? (totalSec / 60 / math.max(1, math.min(spanDays, activeDays))).round()
        : 0;

    return AnalyticsSummary(
      totalSec: totalSec,
      totalMeters: totalMeters,
      count: count,
      purityPct: purityPct,
      avgDailyMin: avgDailyMin,
    );
  }

  /// 16 周 × 7 天热力网格（末尾对齐本周周六）。
  List<List<HeatmapCell>> buildHeatmapGrid({
    required List<FocusSession> sessions,
    required Map<String, int> dailyMinutesByDate,
    required List<FocusTag> focusTags,
    required String tagFilter,
    int weeks = 16,
    DateTime? now,
  }) {
    final Map<String, int> byDateMinutes = <String, int>{};
    final Map<String, int> byDateCount = <String, int>{};
    final Map<String, Map<String, int>> byDateTagMinutes =
        <String, Map<String, int>>{};

    for (final FocusSession session in sessions) {
      final String tagId = _sessionTagId(session);
      if (tagFilter != allTags && tagId != tagFilter) continue;
      final String key = dateKey(_sessionTime(session));
      final int mins = (session.effectiveSeconds / 60).round();
      byDateMinutes.update(key, (int v) => v + mins, ifAbsent: () => mins);
      byDateCount.update(key, (int v) => v + 1, ifAbsent: () => 1);
      final Map<String, int> tagMap = byDateTagMinutes.putIfAbsent(
        key,
        () => <String, int>{},
      );
      tagMap.update(tagId, (int v) => v + mins, ifAbsent: () => mins);
    }

    if (tagFilter == allTags) {
      for (final MapEntry<String, int> entry in dailyMinutesByDate.entries) {
        if ((byDateMinutes[entry.key] ?? 0) < entry.value) {
          byDateMinutes[entry.key] = entry.value;
        }
      }
    }

    final DateTime today = _midnight(_now(now));
    final int totalDays = weeks * 7;
    final int jsDayOfWeek = today.weekday % 7;
    final DateTime start = _addDays(
      today,
      -(totalDays - 1 - (6 - jsDayOfWeek)),
    );

    final Map<String, String> tagNameMap = <String, String>{
      for (final FocusTag tag in focusTags) tag.id: tag.name,
    };
    final List<List<HeatmapCell>> columns = <List<HeatmapCell>>[];

    for (int w = 0; w < weeks; w += 1) {
      final List<HeatmapCell> column = <HeatmapCell>[];
      for (int d = 0; d < 7; d += 1) {
        final DateTime cur = _addDays(start, w * 7 + d);
        final String key = dateKey(cur);
        final bool isFuture = cur.isAfter(today);
        final int minutes = isFuture ? 0 : (byDateMinutes[key] ?? 0);
        final int sessionsCount = isFuture ? 0 : (byDateCount[key] ?? 0);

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
        final Map<String, int>? tagMap = byDateTagMinutes[key];
        if (tagMap != null && tagMap.isNotEmpty) {
          String bestId = '';
          int bestMinutes = -1;
          for (final MapEntry<String, int> entry in tagMap.entries) {
            if (entry.value > bestMinutes) {
              bestMinutes = entry.value;
              bestId = entry.key;
            }
          }
          topTagName = tagNameMap[bestId] ?? '';
        }

        column.add(
          HeatmapCell(
            dateKey: key,
            minutes: minutes,
            sessionsCount: sessionsCount,
            level: level,
            topTagName: topTagName,
          ),
        );
      }
      columns.add(column);
    }
    return columns;
  }

  /// 趋势柱（day 14 / week 8 / month 6 / year 12）。
  List<TrendBarItem> buildTrendBars({
    required List<FocusSession> sessions,
    required Map<String, int> dailyMinutesByDate,
    required StatsRange range,
    required String tagFilter,
    DateTime? now,
  }) {
    final DateTime today = _midnight(_now(now));
    final List<FocusSession> filtered = sessions
        .where(
          (FocusSession s) =>
              tagFilter == allTags || _sessionTagId(s) == tagFilter,
        )
        .toList(growable: false);

    if (range == StatsRange.day) {
      final List<TrendBarItem> items = <TrendBarItem>[];
      for (int i = 13; i >= 0; i -= 1) {
        final DateTime d = _addDays(today, -i);
        final String key = dateKey(d);
        final List<FocusSession> daySessions = filtered
            .where((FocusSession s) => dateKey(_sessionTime(s)) == key)
            .toList(growable: false);
        final int sessMins = daySessions.fold<int>(
          0,
          (int acc, FocusSession s) => acc + (s.effectiveSeconds / 60).round(),
        );
        final int fallbackMins = tagFilter == allTags
            ? (dailyMinutesByDate[key] ?? 0)
            : 0;
        items.add(
          TrendBarItem(
            key: key,
            minutes: sessMins > fallbackMins ? sessMins : fallbackMins,
            meters: daySessions.fold<double>(
              0,
              (double acc, FocusSession s) => acc + s.metersEarned,
            ),
            sessionsCount: daySessions.length,
          ),
        );
      }
      return items;
    }

    if (range == StatsRange.week) {
      final List<TrendBarItem> items = <TrendBarItem>[];
      for (int w = 7; w >= 0; w -= 1) {
        final DateTime end = _addDays(today, -w * 7);
        final DateTime start = _addDays(end, -6);

        final List<FocusSession> weekSessions = filtered
            .where((FocusSession s) {
              final DateTime dt = _midnight(_sessionTime(s));
              return !dt.isBefore(start) && !dt.isAfter(end);
            })
            .toList(growable: false);

        int mins = weekSessions.fold<int>(
          0,
          (int acc, FocusSession s) => acc + (s.effectiveSeconds / 60).round(),
        );
        if (tagFilter == allTags) {
          int dailySum = 0;
          for (int k = 0; k < 7; k += 1) {
            dailySum += dailyMinutesByDate[dateKey(_addDays(start, k))] ?? 0;
          }
          if (dailySum > mins) {
            mins = dailySum;
          }
        }

        items.add(
          TrendBarItem(
            key: dateKey(start),
            minutes: mins,
            meters: weekSessions.fold<double>(
              0,
              (double acc, FocusSession s) => acc + s.metersEarned,
            ),
            sessionsCount: weekSessions.length,
          ),
        );
      }
      return items;
    }

    if (range == StatsRange.month) {
      final List<TrendBarItem> items = <TrendBarItem>[];
      for (int m = 5; m >= 0; m -= 1) {
        final DateTime d = DateTime(today.year, today.month - m, 1);
        final String ym = '${d.year}-${pad2(d.month)}';
        final List<FocusSession> monthSessions = filtered
            .where((FocusSession s) => dateKey(_sessionTime(s)).startsWith(ym))
            .toList(growable: false);
        items.add(
          TrendBarItem(
            key: ym,
            minutes: monthSessions.fold<int>(
              0,
              (int acc, FocusSession s) =>
                  acc + (s.effectiveSeconds / 60).round(),
            ),
            meters: monthSessions.fold<double>(
              0,
              (double acc, FocusSession s) => acc + s.metersEarned,
            ),
            sessionsCount: monthSessions.length,
          ),
        );
      }
      return items;
    }

    final int year = today.year;
    final List<TrendBarItem> items = <TrendBarItem>[];
    for (int m = 0; m < 12; m += 1) {
      final String ym = '$year-${pad2(m + 1)}';
      final List<FocusSession> monthSessions = filtered
          .where((FocusSession s) => dateKey(_sessionTime(s)).startsWith(ym))
          .toList(growable: false);
      items.add(
        TrendBarItem(
          key: ym,
          minutes: monthSessions.fold<int>(
            0,
            (int acc, FocusSession s) =>
                acc + (s.effectiveSeconds / 60).round(),
          ),
          meters: monthSessions.fold<double>(
            0,
            (double acc, FocusSession s) => acc + s.metersEarned,
          ),
          sessionsCount: monthSessions.length,
        ),
      );
    }
    return items;
  }

  /// 标签占比（分钟降序，稳定排序）。
  List<TagBreakdownItem> buildTagBreakdown({
    required List<FocusSession> sessions,
    required List<FocusTag> focusTags,
    required StatsRange range,
    DateTime? now,
  }) {
    final List<FocusSession> scoped = filterSessionsByRangeAndTag(
      sessions,
      range,
      allTags,
      now: now,
    );
    final Map<String, _TagAggregate> map = <String, _TagAggregate>{};
    for (final FocusSession s in scoped) {
      final String id = _sessionTagId(s);
      final _TagAggregate prev =
          map[id] ?? const _TagAggregate(minutes: 0, meters: 0, count: 0);
      map[id] = _TagAggregate(
        minutes:
            prev.minutes +
            (1 > (s.effectiveSeconds / 60).round()
                ? 1
                : (s.effectiveSeconds / 60).round()),
        meters: prev.meters + s.metersEarned,
        count: prev.count + 1,
      );
    }

    int totalMinutes = map.values.fold<int>(
      0,
      (int acc, _TagAggregate v) => acc + v.minutes,
    );
    if (totalMinutes == 0) totalMinutes = 1;

    final Map<String, String> tagNameMap = <String, String>{
      for (final FocusTag tag in focusTags) tag.id: tag.name,
    };

    final List<TagBreakdownItem> items = <TagBreakdownItem>[];
    for (final MapEntry<String, _TagAggregate> entry in map.entries) {
      items.add(
        TagBreakdownItem(
          tagId: entry.key,
          name: tagNameMap[entry.key] ?? '',
          minutes: entry.value.minutes,
          meters: entry.value.meters,
          sessionsCount: entry.value.count,
          pct: (entry.value.minutes / totalMinutes * 100).round(),
        ),
      );
    }

    final List<int> indexes = List<int>.generate(items.length, (int i) => i);
    indexes.sort((int a, int b) {
      final int cmp = items[b].minutes.compareTo(items[a].minutes);
      return cmp != 0 ? cmp : a.compareTo(b);
    });
    return indexes.map((int i) => items[i]).toList(growable: false);
  }

  /// 24 小时分布 + 峰值 2 小时窗口。
  HourlyDistribution buildHourlyDistribution({
    required List<FocusSession> sessions,
    required StatsRange range,
    required String tagFilter,
    DateTime? now,
  }) {
    final List<FocusSession> scoped = filterSessionsByRangeAndTag(
      sessions,
      range,
      tagFilter,
      now: now,
    );
    final List<int> minutes = List<int>.filled(24, 0);
    final List<int> counts = List<int>.filled(24, 0);

    for (final FocusSession s in scoped) {
      final DateTime d = parseIsoLocal(
        s.startedAt.isNotEmpty ? s.startedAt : s.endedAt,
      );
      final int h = d.hour;
      minutes[h] += 1 > (s.effectiveSeconds / 60).round()
          ? 1
          : (s.effectiveSeconds / 60).round();
      counts[h] += 1;
    }

    int bestHour = 9;
    int bestSum = -1;
    for (int h = 0; h < 23; h += 1) {
      final int sum = minutes[h] + minutes[h + 1];
      if (sum > bestSum) {
        bestSum = sum;
        bestHour = h;
      }
    }

    return HourlyDistribution(
      buckets: List<HourlyBucket>.generate(
        24,
        (int hour) => HourlyBucket(
          hour: hour,
          minutes: minutes[hour],
          sessionsCount: counts[hour],
        ),
      ),
      peakWindowLabel: bestSum > 0
          ? '${pad2(bestHour)}:00–${pad2(bestHour + 2)}:00'
          : '',
    );
  }
}

class _TagAggregate {
  const _TagAggregate({
    required this.minutes,
    required this.meters,
    required this.count,
  });

  final int minutes;
  final double meters;
  final int count;
}
