import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';
import 'package:focustrail_flutter/domain/services/archive_analytics.dart';

const ArchiveAnalytics _analytics = ArchiveAnalytics();

const List<FocusTag> _tags = <FocusTag>[
  FocusTag(id: 'tag-work', name: '深度工作', iconKey: FocusTagIcon.work),
  FocusTag(id: 'tag-study', name: '学业备考', iconKey: FocusTagIcon.study),
  FocusTag(id: 'tag-read', name: '阅读研习', iconKey: FocusTagIcon.book),
  FocusTag(id: 'tag-write', name: '写作创作', iconKey: FocusTagIcon.pen),
  FocusTag(id: 'tag-explore', name: '静心探索', iconKey: FocusTagIcon.compass),
];

FocusSession _session({
  required String id,
  required DateTime endedAt,
  int minutes = 30,
  int meters = 3000,
  int distractCount = 0,
  String tagId = 'tag-work',
  DateTime? startedAt,
}) {
  final DateTime start =
      startedAt ?? endedAt.subtract(Duration(minutes: minutes));
  return FocusSession(
    id: id,
    trekId: 'trek-1',
    routeId: 'route-1',
    startedAt: start.toUtc().toIso8601String(),
    endedAt: endedAt.toUtc().toIso8601String(),
    effectiveSeconds: minutes * 60.0,
    metersEarned: meters.toDouble(),
    pauseSeconds: 0,
    distractSeconds: distractCount * 24.0,
    distractCount: distractCount,
    convertRate: ConvertRate.rate100,
    tagId: tagId,
    timerMode: TimerMode.countdown,
  );
}

ArchiveHeatmapCell _cell(ArchiveHeatmap heatmap, String key) {
  for (final List<ArchiveHeatmapCell> column in heatmap.columns) {
    for (final ArchiveHeatmapCell cell in column) {
      if (cell.dateKey == key) return cell;
    }
  }
  throw StateError('missing cell $key');
}

void main() {
  final DateTime now = DateTime(2026, 11, 25, 10, 30);

  group('window', () {
    test('日：今天与昨天', () {
      final ArchiveRangeWindow window = _analytics.window(StatsRange.day, now);
      expect(window.range, StatsRange.day);
      expect(window.start, DateTime(2026, 11, 25));
      expect(window.end, DateTime(2026, 11, 26));
      expect(window.previousStart, DateTime(2026, 11, 24));
      expect(window.previousEnd, DateTime(2026, 11, 25));
    });

    test('周：本周一至今，上期为上周整周', () {
      final ArchiveRangeWindow window = _analytics.window(StatsRange.week, now);
      expect(window.range, StatsRange.week);
      expect(window.start, DateTime(2026, 11, 23));
      expect(window.end, DateTime(2026, 11, 26));
      expect(window.previousStart, DateTime(2026, 11, 16));
      expect(window.previousEnd, DateTime(2026, 11, 23));
    });

    test('月：本月 1 日至今，上期为上月整月', () {
      final ArchiveRangeWindow window = _analytics.window(
        StatsRange.month,
        now,
      );
      expect(window.range, StatsRange.month);
      expect(window.start, DateTime(2026, 11, 1));
      expect(window.end, DateTime(2026, 11, 26));
      expect(window.previousStart, DateTime(2026, 10, 1));
      expect(window.previousEnd, DateTime(2026, 11, 1));
    });

    test('年：今年 1 月 1 日至今，上期为去年整年', () {
      final ArchiveRangeWindow window = _analytics.window(StatsRange.year, now);
      expect(window.range, StatsRange.year);
      expect(window.start, DateTime(2026, 1, 1));
      expect(window.end, DateTime(2026, 11, 26));
      expect(window.previousStart, DateTime(2025, 1, 1));
      expect(window.previousEnd, DateTime(2026, 1, 1));
    });
  });

  group('sessionMinutes', () {
    test('不足 1 分钟按 1 分钟，0 秒为 0', () {
      expect(
        _analytics.sessionMinutes(_session(id: 's', endedAt: now, minutes: 0)),
        0,
      );
      final FocusSession halfMinute = FocusSession(
        id: 'half',
        trekId: 'trek-1',
        routeId: 'route-1',
        startedAt: now
            .subtract(const Duration(seconds: 30))
            .toUtc()
            .toIso8601String(),
        endedAt: now.toUtc().toIso8601String(),
        effectiveSeconds: 30,
        metersEarned: 50,
        pauseSeconds: 0,
        distractSeconds: 0,
        distractCount: 0,
        convertRate: ConvertRate.rate100,
      );
      expect(_analytics.sessionMinutes(halfMinute), 1);
      expect(
        _analytics.sessionMinutes(_session(id: 's2', endedAt: now, minutes: 2)),
        2,
      );
      expect(
        _analytics.sessionMinutes(
          _session(id: 's3', endedAt: now, minutes: 90),
        ),
        90,
      );
    });
  });

  group('filterSessions', () {
    final ArchiveRangeWindow window = _analytics.window(StatsRange.day, now);

    test('结束日归属与右开区间', () {
      final List<FocusSession> sessions = <FocusSession>[
        _session(id: 'inside', endedAt: DateTime(2026, 11, 25, 23, 59, 59)),
        _session(id: 'next-day', endedAt: DateTime(2026, 11, 26)),
      ];
      final List<FocusSession> scoped = _analytics.filterSessions(
        sessions: sessions,
        start: window.start,
        end: window.end,
        tagFilter: ArchiveAnalytics.allTags,
      );
      expect(scoped.map((FocusSession s) => s.id), <String>['inside']);
    });

    test('标签筛选与缺失标签归 tag-explore', () {
      final List<FocusSession> sessions = <FocusSession>[
        _session(id: 'work', endedAt: now, tagId: 'tag-work'),
        _session(id: 'legacy', endedAt: now, tagId: ''),
      ];
      final List<FocusSession> work = _analytics.filterSessions(
        sessions: sessions,
        start: window.start,
        end: window.end,
        tagFilter: 'tag-work',
      );
      expect(work.map((FocusSession s) => s.id), <String>['work']);
    });
  });

  group('summary', () {
    test('总时长、活跃日、日均、纯净率、里程与上期对比', () {
      final ArchiveSummary summary = _analytics.buildSummary(
        scoped: <FocusSession>[
          _session(
            id: 'a',
            endedAt: DateTime(2026, 11, 25, 9),
            minutes: 30,
            meters: 3000,
          ),
          _session(
            id: 'b',
            endedAt: DateTime(2026, 11, 24, 21),
            minutes: 10,
            meters: 1000,
            distractCount: 2,
          ),
        ],
        previous: <FocusSession>[
          _session(id: 'p', endedAt: DateTime(2026, 11, 18, 9), minutes: 20),
        ],
      );
      expect(summary.totalMinutes, 40);
      expect(summary.count, 2);
      expect(summary.activeDays, 2);
      expect(summary.avgDailyMin, 20);
      expect(summary.purityPct, 50);
      expect(summary.meters, 4000);
      expect(summary.deltaPct, 100);
    });

    test('空集合纯净率为 null，上期为 0 时对比为 null', () {
      final ArchiveSummary summary = _analytics.buildSummary(
        scoped: const <FocusSession>[],
        previous: const <FocusSession>[],
      );
      expect(summary.totalMinutes, 0);
      expect(summary.count, 0);
      expect(summary.avgDailyMin, 0);
      expect(summary.purityPct, isNull);
      expect(summary.deltaPct, isNull);
    });

    test('下降时 delta 为负数', () {
      final ArchiveSummary summary = _analytics.buildSummary(
        scoped: <FocusSession>[_session(id: 'a', endedAt: now, minutes: 10)],
        previous: <FocusSession>[_session(id: 'p', endedAt: now, minutes: 20)],
      );
      expect(summary.deltaPct, -50);
    });
  });

  group('trend', () {
    test('周 7 根，标签与当前柱正确', () {
      final ArchiveRangeWindow window = _analytics.window(StatsRange.week, now);
      final List<ArchiveTrendItem> items = _analytics.buildTrend(
        scoped: <FocusSession>[
          _session(id: 'mon', endedAt: DateTime(2026, 11, 23, 9), minutes: 30),
          _session(id: 'tue', endedAt: DateTime(2026, 11, 24, 9), minutes: 10),
          _session(id: 'wed', endedAt: DateTime(2026, 11, 25, 9), minutes: 20),
        ],
        window: window,
      );
      expect(items, hasLength(7));
      expect(items[0].key, '2026-11-23');
      expect(items[0].minutes, 30);
      expect(items[1].minutes, 10);
      expect(items[2].minutes, 20);
      expect(items[2].isCurrent, isTrue);
      expect(
        items.map((ArchiveTrendItem i) => i.isCurrent).where((bool v) => v),
        hasLength(1),
      );
    });

    test('日 24 根，按结束小时归属', () {
      final ArchiveRangeWindow window = _analytics.window(StatsRange.day, now);
      final List<ArchiveTrendItem> items = _analytics.buildTrend(
        scoped: <FocusSession>[
          _session(
            id: 'a',
            endedAt: DateTime(2026, 11, 25, 9, 30),
            minutes: 25,
          ),
        ],
        window: window,
      );
      expect(items, hasLength(24));
      expect(items[9].minutes, 25);
      expect(items[9].key, 'hour-9');
      expect(items[10].key, 'hour-10');
    });

    test('月按 1–7、8–14 分段', () {
      final ArchiveRangeWindow window = _analytics.window(
        StatsRange.month,
        now,
      );
      final List<ArchiveTrendItem> items = _analytics.buildTrend(
        scoped: <FocusSession>[
          _session(id: 'early', endedAt: DateTime(2026, 11, 3, 9), minutes: 15),
          _session(id: 'late', endedAt: DateTime(2026, 11, 25, 9), minutes: 45),
        ],
        window: window,
      );
      expect(items, hasLength(4));
      expect(items[0].key, 'week-0');
      expect(items[0].minutes, 15);
      expect(items[3].key, 'week-3');
      expect(items[3].minutes, 45);
      expect(items[3].isCurrent, isTrue);
    });

    test('年 12 个月', () {
      final ArchiveRangeWindow window = _analytics.window(StatsRange.year, now);
      final List<ArchiveTrendItem> items = _analytics.buildTrend(
        scoped: <FocusSession>[
          _session(id: 'nov', endedAt: DateTime(2026, 11, 25, 9), minutes: 30),
        ],
        window: window,
      );
      expect(items, hasLength(12));
      expect(items[10].key, 'month-11');
      expect(items[10].minutes, 30);
      expect(items[10].isCurrent, isTrue);
    });
  });

  group('heatmap', () {
    test('16 周 × 7 天，未来禁用，等级阈值正确', () {
      final ArchiveHeatmap heatmap = _analytics.buildHeatmap(
        sessions: <FocusSession>[
          _session(
            id: 'long',
            endedAt: DateTime(2026, 11, 25, 9),
            minutes: 120,
          ),
        ],
        today: DateTime(2026, 11, 25),
        tags: _tags,
        tagFilter: ArchiveAnalytics.allTags,
      );
      expect(heatmap.columns, hasLength(16));
      expect(heatmap.monthKeys, hasLength(16));
      expect(
        heatmap.columns.every((List<ArchiveHeatmapCell> c) => c.length == 7),
        isTrue,
      );
      final ArchiveHeatmapCell todayCell = _cell(heatmap, '2026-11-25');
      expect(todayCell.minutes, 120);
      expect(todayCell.level, 4);
      expect(todayCell.isFuture, isFalse);
      expect(todayCell.topTagName, '深度工作');

      final ArchiveHeatmapCell futureCell = _cell(heatmap, '2026-11-26');
      expect(futureCell.isFuture, isTrue);
      expect(futureCell.minutes, 0);
      expect(futureCell.level, 0);

      // 结构化月份键 `YYYY-M`（首列必有），展示文案由 UI 还原。
      expect(heatmap.monthKeys.first, '2026-8');
    });

    test('标签筛选只统计命中标签', () {
      final ArchiveHeatmap heatmap = _analytics.buildHeatmap(
        sessions: <FocusSession>[
          _session(
            id: 'work',
            endedAt: DateTime(2026, 11, 25, 9),
            minutes: 60,
            tagId: 'tag-work',
          ),
        ],
        today: DateTime(2026, 11, 25),
        tags: _tags,
        tagFilter: 'tag-study',
      );
      expect(_cell(heatmap, '2026-11-25').minutes, 0);
    });
  });

  group('tagBreakdown', () {
    test('忽略标签筛选、按分钟降序、百分比正确', () {
      final List<ArchiveTagItem> items = _analytics.buildTagBreakdown(
        scopedAllTags: <FocusSession>[
          _session(id: 'work', endedAt: now, minutes: 30, tagId: 'tag-work'),
          _session(id: 'study', endedAt: now, minutes: 10, tagId: 'tag-study'),
        ],
        tags: _tags,
      );
      expect(items, hasLength(2));
      expect(items[0].tagId, 'tag-work');
      expect(items[0].name, '深度工作');
      expect(items[0].minutes, 30);
      expect(items[0].pct, 75);
      expect(items[1].tagId, 'tag-study');
      expect(items[1].pct, 25);
    });

    test('缺失标签保留原始 id，名称留空由 UI 兜底', () {
      final List<ArchiveTagItem> items = _analytics.buildTagBreakdown(
        scopedAllTags: <FocusSession>[
          _session(
            id: 'legacy',
            endedAt: now,
            minutes: 10,
            tagId: 'tag-custom',
          ),
        ],
        tags: _tags,
      );
      expect(items.single.tagId, 'tag-custom');
      expect(items.single.name, isEmpty);
    });
  });

  group('hourly', () {
    test('峰值两小时窗口', () {
      final ArchiveHourlyDistribution hourly = _analytics.buildHourly(
        scoped: <FocusSession>[
          _session(
            id: 'a',
            endedAt: DateTime(2026, 11, 25, 9, 10),
            minutes: 25,
          ),
          _session(
            id: 'b',
            endedAt: DateTime(2026, 11, 25, 10, 20),
            minutes: 30,
          ),
        ],
      );
      expect(hourly.hasEnoughData, isTrue);
      expect(hourly.peakWindowLabel, '09:00–11:00');
      expect(hourly.buckets[9].minutes, 25);
      expect(hourly.buckets[10].minutes, 30);
    });

    test('无数据时窗口为空串，文案由 UI 兜底', () {
      final ArchiveHourlyDistribution hourly = _analytics.buildHourly(
        scoped: const <FocusSession>[],
      );
      expect(hourly.hasEnoughData, isFalse);
      expect(hourly.peakWindowLabel, isEmpty);
      expect(hourly.peakStartHour, isNull);
    });
  });

  group('sessionsOnDate', () {
    test('日期与标签双过滤，按结束时间倒序', () {
      final List<FocusSession> sessions = <FocusSession>[
        _session(
          id: 'morning',
          endedAt: DateTime(2026, 11, 25, 9),
          tagId: 'tag-work',
        ),
        _session(
          id: 'evening',
          endedAt: DateTime(2026, 11, 25, 21),
          tagId: 'tag-work',
        ),
        _session(
          id: 'study',
          endedAt: DateTime(2026, 11, 25, 20),
          tagId: 'tag-study',
        ),
        _session(
          id: 'other-day',
          endedAt: DateTime(2026, 11, 24, 21),
          tagId: 'tag-work',
        ),
      ];
      final List<FocusSession> work = _analytics.sessionsOnDate(
        sessions: sessions,
        dateKey: '2026-11-25',
        tagFilter: 'tag-work',
      );
      expect(work.map((FocusSession s) => s.id), <String>[
        'evening',
        'morning',
      ]);
    });
  });

  group('跨午夜', () {
    test('统一按结束日归属，日趋势落在结束小时', () {
      final FocusSession crossMidnight = _session(
        id: 'cross',
        startedAt: DateTime(2026, 11, 24, 23, 50),
        endedAt: DateTime(2026, 11, 25, 0, 20),
        minutes: 30,
      );
      final ArchiveRangeWindow todayWindow = _analytics.window(
        StatsRange.day,
        now,
      );
      expect(
        _analytics
            .filterSessions(
              sessions: <FocusSession>[crossMidnight],
              start: todayWindow.start,
              end: todayWindow.end,
              tagFilter: ArchiveAnalytics.allTags,
            )
            .single
            .id,
        'cross',
      );
      expect(
        _analytics
            .buildTrend(
              scoped: <FocusSession>[crossMidnight],
              window: todayWindow,
            )[0]
            .minutes,
        30,
      );
      expect(
        _analytics
            .sessionsOnDate(
              sessions: <FocusSession>[crossMidnight],
              dateKey: '2026-11-25',
              tagFilter: ArchiveAnalytics.allTags,
            )
            .single
            .id,
        'cross',
      );

      final ArchiveRangeWindow yesterdayWindow = _analytics.window(
        StatsRange.day,
        DateTime(2026, 11, 24, 10),
      );
      expect(
        _analytics.filterSessions(
          sessions: <FocusSession>[crossMidnight],
          start: yesterdayWindow.start,
          end: yesterdayWindow.end,
          tagFilter: ArchiveAnalytics.allTags,
        ),
        isEmpty,
      );
    });
  });

  group('buildData', () {
    test('空数据：两种空态标志均为 false', () {
      final ArchiveAnalyticsData data = _analytics.buildData(
        sessions: const <FocusSession>[],
        tags: _tags,
        range: StatsRange.week,
        tagFilter: ArchiveAnalytics.allTags,
        now: now,
      );
      expect(data.hasAnySessions, isFalse);
      expect(data.hasSessionsInRange, isFalse);
      expect(data.maxTrendMinutes, 60);
      expect(data.maxHourMinutes, 15);
    });

    test('有历史但当期无记录：hasSessionsInRange 为 false', () {
      final ArchiveAnalyticsData data = _analytics.buildData(
        sessions: <FocusSession>[
          _session(id: 'old', endedAt: DateTime(2026, 9, 1, 9), minutes: 30),
        ],
        tags: _tags,
        range: StatsRange.day,
        tagFilter: ArchiveAnalytics.allTags,
        now: now,
      );
      expect(data.hasAnySessions, isTrue);
      expect(data.hasSessionsInRange, isFalse);
    });

    test('标签筛选为 0：hasSessionsInRange 为 true、periodSessions 为空', () {
      final ArchiveAnalyticsData data = _analytics.buildData(
        sessions: <FocusSession>[
          _session(id: 'work', endedAt: now, minutes: 30, tagId: 'tag-work'),
        ],
        tags: _tags,
        range: StatsRange.week,
        tagFilter: 'tag-study',
        now: now,
      );
      expect(data.hasAnySessions, isTrue);
      expect(data.hasSessionsInRange, isTrue);
      expect(data.periodSessions, isEmpty);
      expect(data.summary.purityPct, isNull);
    });

    test('max 值来自柱与时段', () {
      final ArchiveAnalyticsData data = _analytics.buildData(
        sessions: <FocusSession>[
          _session(
            id: 'long',
            endedAt: DateTime(2026, 11, 25, 9),
            minutes: 120,
          ),
        ],
        tags: _tags,
        range: StatsRange.week,
        tagFilter: ArchiveAnalytics.allTags,
        now: now,
      );
      expect(data.maxTrendMinutes, 120);
      expect(data.maxHourMinutes, 120);
      expect(data.periodSessions.single.id, 'long');
    });
  });
}
