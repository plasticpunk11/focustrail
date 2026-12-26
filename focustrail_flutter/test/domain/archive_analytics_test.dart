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

  group('ArchiveDateRange', () {
    test('值相等与含首尾天数', () {
      final ArchiveDateRange a = ArchiveDateRange(
        start: DateTime(2026, 12, 3),
        end: DateTime(2026, 12, 17),
      );
      final ArchiveDateRange b = ArchiveDateRange(
        start: DateTime(2026, 12, 3),
        end: DateTime(2026, 12, 17),
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.dayCount, 15);
      expect(
        ArchiveDateRange(
          start: DateTime(2026, 12, 3),
          end: DateTime(2026, 12, 4),
        ).dayCount,
        2,
      );
      expect(
        ArchiveDateRange(
          start: DateTime(2025, 12, 26),
          end: DateTime(2026, 1, 5),
        ).dayCount,
        11,
      );
    });

    test('dayCount 用 UTC 日历日差，跨夏令时仍为自然日数', () {
      // 以 DST 切换日（如 2026-03-08）构造区间：本地差可能因 23 小时而不准。
      final ArchiveDateRange dstRange = ArchiveDateRange(
        start: DateTime(2026, 3, 6),
        end: DateTime(2026, 3, 12),
      );
      expect(dstRange.dayCount, 7);
    });
  });

  group('window：日/周/月', () {
    test('当前日/周/月：窗口到明天，上期截断到当前时刻', () {
      final ArchiveRangeWindow day = _analytics.window(ArchivePeriod.day, now);
      expect(day.isCurrent, isTrue);
      expect(day.endsToday, isTrue);
      expect(day.start, DateTime(2026, 11, 25));
      expect(day.end, DateTime(2026, 11, 26));
      expect(day.previousStart, DateTime(2026, 11, 24));
      expect(day.previousEnd, DateTime(2026, 11, 24, 10, 30));
      expect(day.heatmapAnchorDate, DateTime(2026, 11, 25));
      expect(day.anchorDate, isNull);

      final ArchiveRangeWindow week = _analytics.window(
        ArchivePeriod.week,
        now,
      );
      expect(week.start, DateTime(2026, 11, 23));
      expect(week.end, DateTime(2026, 11, 26));
      expect(week.previousStart, DateTime(2026, 11, 16));
      expect(week.previousEnd, DateTime(2026, 11, 18, 10, 30));
      expect(week.heatmapAnchorDate, DateTime(2026, 11, 25));

      final ArchiveRangeWindow month = _analytics.window(
        ArchivePeriod.month,
        now,
      );
      expect(month.start, DateTime(2026, 11, 1));
      expect(month.end, DateTime(2026, 11, 26));
      expect(month.previousStart, DateTime(2026, 10, 1));
      expect(month.previousEnd, DateTime(2026, 10, 25, 10, 30));
    });

    test('过去日/周/月：完整周期对完整上一期，日历锚点为周期末日', () {
      final ArchiveRangeWindow day = _analytics.window(
        ArchivePeriod.day,
        now,
        anchorDate: DateTime(2026, 11, 20),
      );
      expect(day.isCurrent, isFalse);
      expect(day.start, DateTime(2026, 11, 20));
      expect(day.end, DateTime(2026, 11, 21));
      expect(day.previousStart, DateTime(2026, 11, 19));
      expect(day.previousEnd, DateTime(2026, 11, 20));
      expect(day.heatmapAnchorDate, DateTime(2026, 11, 20));
      expect(day.endsToday, isFalse);

      final ArchiveRangeWindow week = _analytics.window(
        ArchivePeriod.week,
        now,
        anchorDate: DateTime(2026, 11, 19),
      );
      expect(week.start, DateTime(2026, 11, 16));
      expect(week.end, DateTime(2026, 11, 23));
      expect(week.previousStart, DateTime(2026, 11, 9));
      expect(week.previousEnd, DateTime(2026, 11, 16));
      expect(week.heatmapAnchorDate, DateTime(2026, 11, 22));

      final ArchiveRangeWindow month = _analytics.window(
        ArchivePeriod.month,
        now,
        anchorDate: DateTime(2026, 10, 15),
      );
      expect(month.start, DateTime(2026, 10, 1));
      expect(month.end, DateTime(2026, 11, 1));
      expect(month.previousStart, DateTime(2026, 9, 1));
      expect(month.previousEnd, DateTime(2026, 10, 1));
      expect(month.heatmapAnchorDate, DateTime(2026, 10, 31));
    });

    test('跨年周与月末夹取', () {
      final ArchiveRangeWindow crossYear = _analytics.window(
        ArchivePeriod.week,
        DateTime(2026, 1, 8, 12),
        anchorDate: DateTime(2025, 12, 31),
      );
      expect(crossYear.start, DateTime(2025, 12, 29));
      expect(crossYear.end, DateTime(2026, 1, 5));
      expect(crossYear.previousStart, DateTime(2025, 12, 22));
      expect(crossYear.previousEnd, DateTime(2025, 12, 29));

      expect(
        ArchiveAnalytics.previousAnchor(
          ArchivePeriod.month,
          DateTime(2026, 1, 31),
        ),
        DateTime(2025, 12, 31),
      );
      expect(
        ArchiveAnalytics.previousAnchor(
          ArchivePeriod.month,
          DateTime(2026, 3, 31),
        ),
        DateTime(2026, 2, 28),
      );
      expect(
        ArchiveAnalytics.previousAnchor(
          ArchivePeriod.month,
          DateTime(2024, 3, 31),
        ),
        DateTime(2024, 2, 29),
      );
      expect(
        ArchiveAnalytics.nextAnchor(ArchivePeriod.month, DateTime(2026, 1, 31)),
        DateTime(2026, 2, 28),
      );
      expect(
        ArchiveAnalytics.previousAnchor(
          ArchivePeriod.week,
          DateTime(2026, 11, 25),
        ),
        DateTime(2026, 11, 18),
      );
    });

    test('anchor 归一：未来或包含今天时归 null；非 custom 拒绝 customRange', () {
      expect(
        _analytics
            .window(ArchivePeriod.day, now, anchorDate: DateTime(2026, 11, 26))
            .anchorDate,
        isNull,
      );
      expect(
        _analytics
            .window(ArchivePeriod.week, now, anchorDate: DateTime(2026, 11, 25))
            .isCurrent,
        isTrue,
      );
      expect(
        ArchiveAnalytics.normalizeAnchor(
          ArchivePeriod.month,
          DateTime(2026, 11, 3),
          now,
        ),
        isNull,
      );
      expect(
        ArchiveAnalytics.normalizeAnchor(
          ArchivePeriod.month,
          DateTime(2026, 10, 31),
          now,
        ),
        DateTime(2026, 10, 31),
      );
      expect(
        () => _analytics.window(
          ArchivePeriod.week,
          now,
          customRange: ArchiveDateRange(
            start: DateTime(2026, 11, 1),
            end: DateTime(2026, 11, 2),
          ),
        ),
        throwsArgumentError,
      );
    });
  });

  group('window：自定义区间', () {
    test('2 天、15 天、跨月、跨年、366 天与前 N 天对比', () {
      final ArchiveRangeWindow two = _analytics.window(
        ArchivePeriod.custom,
        now,
        customRange: ArchiveDateRange(
          start: DateTime(2026, 11, 23),
          end: DateTime(2026, 11, 24),
        ),
      );
      expect(two.isCustom, isTrue);
      expect(two.isCurrent, isFalse);
      expect(two.anchorDate, isNull);
      expect(two.start, DateTime(2026, 11, 23));
      expect(two.end, DateTime(2026, 11, 25));
      expect(two.previousStart, DateTime(2026, 11, 21));
      expect(two.previousEnd, DateTime(2026, 11, 23));
      expect(two.heatmapAnchorDate, DateTime(2026, 11, 24));

      final ArchiveRangeWindow fifteen = _analytics.window(
        ArchivePeriod.custom,
        now,
        customRange: ArchiveDateRange(
          start: DateTime(2026, 11, 3),
          end: DateTime(2026, 11, 17),
        ),
      );
      expect(fifteen.previousStart, DateTime(2026, 10, 19));
      expect(fifteen.previousEnd, DateTime(2026, 11, 3));
      expect(fifteen.endsToday, isFalse);

      final ArchiveRangeWindow endToday = _analytics.window(
        ArchivePeriod.custom,
        now,
        customRange: ArchiveDateRange(
          start: DateTime(2026, 11, 19),
          end: DateTime(2026, 11, 25),
        ),
      );
      expect(endToday.endsToday, isTrue);
      expect(endToday.end, DateTime(2026, 11, 26));
      expect(endToday.heatmapAnchorDate, DateTime(2026, 11, 25));

      final ArchiveDateRange crossYear = ArchiveDateRange(
        start: DateTime(2025, 12, 26),
        end: DateTime(2026, 1, 5),
      );
      expect(
        _analytics
            .window(ArchivePeriod.custom, now, customRange: crossYear)
            .previousStart,
        DateTime(2025, 12, 15),
      );

      final ArchiveDateRange yearSpan = ArchiveDateRange(
        start: DateTime(2025, 11, 25),
        end: DateTime(2026, 11, 25),
      );
      expect(yearSpan.dayCount, 366);
      final ArchiveRangeWindow maxWindow = _analytics.window(
        ArchivePeriod.custom,
        now,
        customRange: yearSpan,
      );
      expect(maxWindow.previousStart, DateTime(2024, 11, 24));
      expect(maxWindow.previousEnd, DateTime(2025, 11, 25));
    });

    test('非法区间抛 ArgumentError', () {
      expect(
        () => _analytics.window(ArchivePeriod.custom, now),
        throwsArgumentError,
      );
      expect(
        () => _analytics.window(
          ArchivePeriod.custom,
          now,
          customRange: ArchiveDateRange(
            start: DateTime(2026, 11, 25),
            end: DateTime(2026, 11, 25),
          ),
        ),
        throwsArgumentError,
      );
      expect(
        () => _analytics.window(
          ArchivePeriod.custom,
          now,
          customRange: ArchiveDateRange(
            start: DateTime(2025, 11, 24),
            end: DateTime(2026, 11, 25),
          ),
        ),
        throwsArgumentError,
      );
      expect(
        () => _analytics.window(
          ArchivePeriod.custom,
          now,
          customRange: ArchiveDateRange(
            start: DateTime(2026, 11, 24),
            end: DateTime(2026, 11, 26),
          ),
        ),
        throwsArgumentError,
      );
      expect(
        () => _analytics.window(
          ArchivePeriod.custom,
          now,
          customRange: ArchiveDateRange(
            start: DateTime(2026, 11, 24),
            end: DateTime(2026, 11, 20),
          ),
        ),
        throwsArgumentError,
      );
      expect(
        () => _analytics.window(
          ArchivePeriod.custom,
          now,
          customRange: ArchiveDateRange(
            start: DateTime(2026, 11, 25, 12),
            end: DateTime(2026, 11, 25),
          ),
        ),
        throwsArgumentError,
      );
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
    final ArchiveRangeWindow window = _analytics.window(ArchivePeriod.day, now);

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
    test('总时长、活跃日、日均、纯净率、里程、previousTotalMinutes 与对比', () {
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
      expect(summary.previousTotalMinutes, 20);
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
      expect(summary.previousTotalMinutes, 0);
      expect(summary.count, 0);
      expect(summary.avgDailyMin, 0);
      expect(summary.purityPct, isNull);
      expect(summary.deltaPct, isNull);
    });

    test('下降与持平', () {
      final ArchiveSummary down = _analytics.buildSummary(
        scoped: <FocusSession>[_session(id: 'a', endedAt: now, minutes: 10)],
        previous: <FocusSession>[_session(id: 'p', endedAt: now, minutes: 20)],
      );
      expect(down.deltaPct, -50);
      final ArchiveSummary same = _analytics.buildSummary(
        scoped: <FocusSession>[_session(id: 'a', endedAt: now, minutes: 20)],
        previous: <FocusSession>[_session(id: 'p', endedAt: now, minutes: 20)],
      );
      expect(same.deltaPct, 0);
    });
  });

  group('trend', () {
    test('周 7 根，过去完整周无当前柱', () {
      final ArchiveRangeWindow window = _analytics.window(
        ArchivePeriod.week,
        now,
      );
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
      expect(items[0].startDate, DateTime(2026, 11, 23));
      expect(items[0].endDate, DateTime(2026, 11, 23));
      expect(items[0].minutes, 30);
      expect(items[1].minutes, 10);
      expect(items[2].minutes, 20);
      expect(items[2].isCurrent, isTrue);
      expect(
        items.map((ArchiveTrendItem i) => i.isCurrent).where((bool v) => v),
        hasLength(1),
      );

      final ArchiveRangeWindow past = _analytics.window(
        ArchivePeriod.week,
        now,
        anchorDate: DateTime(2026, 11, 19),
      );
      final List<ArchiveTrendItem> pastItems = _analytics.buildTrend(
        scoped: const <FocusSession>[],
        window: past,
      );
      expect(pastItems, hasLength(7));
      expect(pastItems.every((ArchiveTrendItem i) => !i.isCurrent), isTrue);
    });

    test('日 24 根，按开始小时归档', () {
      final ArchiveRangeWindow window = _analytics.window(
        ArchivePeriod.day,
        now,
      );
      final List<ArchiveTrendItem> items = _analytics.buildTrend(
        scoped: <FocusSession>[
          _session(
            id: 'a',
            startedAt: DateTime(2026, 11, 25, 8, 45),
            endedAt: DateTime(2026, 11, 25, 9, 30),
            minutes: 45,
          ),
        ],
        window: window,
      );
      expect(items, hasLength(24));
      expect(items[8].minutes, 45);
      expect(items[8].key, 'hour-8');
      expect(items[8].bucketUnit, 'hour');
      expect(items[8].startDate, DateTime(2026, 11, 25));
      expect(items[9].minutes, 0);
      expect(items[10].key, 'hour-10');
    });

    test('当月分桶到 today，过去完整月按天数分桶', () {
      final ArchiveRangeWindow current = _analytics.window(
        ArchivePeriod.month,
        now,
      );
      final List<ArchiveTrendItem> items = _analytics.buildTrend(
        scoped: <FocusSession>[
          _session(id: 'early', endedAt: DateTime(2026, 11, 3, 9), minutes: 15),
          _session(id: 'late', endedAt: DateTime(2026, 11, 25, 9), minutes: 45),
        ],
        window: current,
      );
      expect(items, hasLength(4));
      expect(items[0].startDate, DateTime(2026, 11, 1));
      expect(items[0].endDate, DateTime(2026, 11, 7));
      expect(items[0].key, 'week-0');
      expect(items[0].minutes, 15);
      expect(items[3].startDate, DateTime(2026, 11, 22));
      expect(items[3].endDate, DateTime(2026, 11, 25));
      expect(items[3].minutes, 45);
      expect(items[3].isCurrent, isTrue);

      final ArchiveRangeWindow past = _analytics.window(
        ArchivePeriod.month,
        now,
        anchorDate: DateTime(2026, 10, 15),
      );
      final List<ArchiveTrendItem> pastItems = _analytics.buildTrend(
        scoped: <FocusSession>[
          _session(id: 'last', endedAt: DateTime(2026, 10, 30, 9), minutes: 25),
        ],
        window: past,
      );
      expect(pastItems, hasLength(5));
      expect(pastItems[4].startDate, DateTime(2026, 10, 29));
      expect(pastItems[4].endDate, DateTime(2026, 10, 31));
      expect(pastItems[4].minutes, 25);
      expect(pastItems.every((ArchiveTrendItem i) => !i.isCurrent), isTrue);

      // 11 月过去完整月最后一桶为 29–30。
      final ArchiveRangeWindow nov = _analytics.window(
        ArchivePeriod.month,
        DateTime(2026, 12, 5),
        anchorDate: DateTime(2026, 11, 15),
      );
      final List<ArchiveTrendItem> novItems = _analytics.buildTrend(
        scoped: const <FocusSession>[],
        window: nov,
      );
      expect(novItems, hasLength(5));
      expect(novItems[4].startDate, DateTime(2026, 11, 29));
      expect(novItems[4].endDate, DateTime(2026, 11, 30));
    });

    test('自定义 2–31 天按日、32–120 天按 7 天段、121–366 天按自然月裁剪', () {
      ArchiveRangeWindow customWindow(ArchiveDateRange range) =>
          _analytics.window(ArchivePeriod.custom, now, customRange: range);

      final ArchiveRangeWindow days = customWindow(
        ArchiveDateRange(
          start: DateTime(2026, 11, 19),
          end: DateTime(2026, 11, 25),
        ),
      );
      final List<ArchiveTrendItem> dayItems = _analytics.buildTrend(
        scoped: <FocusSession>[
          _session(id: 'd', endedAt: DateTime(2026, 11, 21, 9), minutes: 40),
        ],
        window: days,
      );
      expect(dayItems, hasLength(7));
      expect(dayItems[0].key, 'day-2026-11-19');
      expect(dayItems[2].minutes, 40);
      expect(dayItems[6].isCurrent, isTrue);
      expect(dayItems[6].bucketUnit, 'day');

      // 45 天 → 7 段，末段 45 - 6*7 = 3 天。
      final ArchiveRangeWindow spans = customWindow(
        ArchiveDateRange(
          start: DateTime(2026, 10, 12),
          end: DateTime(2026, 11, 25),
        ),
      );
      final List<ArchiveTrendItem> spanItems = _analytics.buildTrend(
        scoped: const <FocusSession>[],
        window: spans,
      );
      expect(spanItems, hasLength(7));
      expect(spanItems[0].key, 'span-0');
      expect(spanItems[0].startDate, DateTime(2026, 10, 12));
      expect(spanItems[0].endDate, DateTime(2026, 10, 18));
      expect(spanItems[6].startDate, DateTime(2026, 11, 23));
      expect(spanItems[6].endDate, DateTime(2026, 11, 25));
      expect(spanItems[6].bucketUnit, 'range');
      expect(ArchiveAnalytics.customTrendBucketCount(spans.customRange!), 7);

      // 120 天 → 18 段（上限 18）。
      expect(
        ArchiveAnalytics.customTrendBucketCount(
          ArchiveDateRange(
            start: DateTime(2026, 7, 29),
            end: DateTime(2026, 11, 25),
          ),
        ),
        18,
      );

      // 121 天跨 5 个自然月，首尾残月裁剪。
      final ArchiveDateRange months = ArchiveDateRange(
        start: DateTime(2026, 7, 28),
        end: DateTime(2026, 11, 25),
      );
      final ArchiveRangeWindow monthWindow = customWindow(months);
      final List<ArchiveTrendItem> monthItems = _analytics.buildTrend(
        scoped: <FocusSession>[
          _session(id: 'oct', endedAt: DateTime(2026, 10, 5, 9), minutes: 55),
        ],
        window: monthWindow,
      );
      expect(monthItems, hasLength(5));
      expect(monthItems[0].key, 'month-2026-07');
      expect(monthItems[0].startDate, DateTime(2026, 7, 28));
      expect(monthItems[0].endDate, DateTime(2026, 7, 31));
      expect(monthItems[1].startDate, DateTime(2026, 8, 1));
      expect(monthItems[1].endDate, DateTime(2026, 8, 31));
      expect(monthItems[3].key, 'month-2026-10');
      expect(monthItems[3].minutes, 55);
      expect(monthItems[4].startDate, DateTime(2026, 11, 1));
      expect(monthItems[4].endDate, DateTime(2026, 11, 25));
      expect(monthItems[4].isCurrent, isTrue);

      // 跨年 366 天 → 最多 13 个自然月桶。
      expect(
        ArchiveAnalytics.customTrendBucketCount(
          ArchiveDateRange(
            start: DateTime(2025, 12, 26),
            end: DateTime(2026, 12, 26),
          ),
        ),
        13,
      );
    });
  });

  group('heatmap', () {
    test('16 周 × 7 天，超出锚点禁用，等级阈值与 topTagId 正确', () {
      final ArchiveHeatmap heatmap = _analytics.buildHeatmap(
        sessions: <FocusSession>[
          _session(
            id: 'long',
            endedAt: DateTime(2026, 11, 25, 9),
            minutes: 120,
          ),
        ],
        anchorDate: DateTime(2026, 11, 25),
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
      expect(todayCell.isDisabled, isFalse);
      expect(todayCell.topTagId, 'tag-work');

      final ArchiveHeatmapCell futureCell = _cell(heatmap, '2026-11-26');
      expect(futureCell.isDisabled, isTrue);
      expect(futureCell.minutes, 0);
      expect(futureCell.level, 0);

      expect(heatmap.monthKeys.first, '2026-8');
    });

    test('锚点跟随周期末日，晚于锚点的格子禁用，标签筛选生效', () {
      final ArchiveHeatmap heatmap = _analytics.buildHeatmap(
        sessions: <FocusSession>[
          _session(
            id: 'work',
            endedAt: DateTime(2026, 11, 20, 9),
            minutes: 60,
            tagId: 'tag-work',
          ),
          _session(
            id: 'study',
            endedAt: DateTime(2026, 11, 24, 9),
            minutes: 60,
            tagId: 'tag-study',
          ),
        ],
        anchorDate: DateTime(2026, 11, 20),
        tags: _tags,
        tagFilter: ArchiveAnalytics.allTags,
      );
      expect(_cell(heatmap, '2026-11-20').minutes, 60);
      expect(_cell(heatmap, '2026-11-21').isDisabled, isTrue);
      expect(_cell(heatmap, '2026-11-22').isDisabled, isTrue);
      expect(_cell(heatmap, '2026-11-22').minutes, 0);

      final ArchiveHeatmap filtered = _analytics.buildHeatmap(
        sessions: <FocusSession>[
          _session(
            id: 'work',
            endedAt: DateTime(2026, 11, 25, 9),
            minutes: 60,
            tagId: 'tag-work',
          ),
        ],
        anchorDate: DateTime(2026, 11, 25),
        tags: _tags,
        tagFilter: 'tag-study',
      );
      expect(_cell(filtered, '2026-11-25').minutes, 0);
      expect(_cell(filtered, '2026-11-25').topTagId, isNull);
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
    test('按开始小时统计；满足 5 段 / 3 天门槛才给峰值窗口，平局优先首小时有值', () {
      final ArchiveHourlyDistribution hourly = _analytics.buildHourly(
        scoped: <FocusSession>[
          _session(
            id: 'a',
            startedAt: DateTime(2026, 11, 21, 9, 10),
            endedAt: DateTime(2026, 11, 21, 9, 35),
            minutes: 25,
          ),
          _session(
            id: 'b',
            startedAt: DateTime(2026, 11, 21, 10, 0),
            endedAt: DateTime(2026, 11, 21, 10, 30),
            minutes: 30,
          ),
          _session(
            id: 'c',
            startedAt: DateTime(2026, 11, 22, 9, 0),
            endedAt: DateTime(2026, 11, 22, 9, 30),
            minutes: 10,
          ),
          _session(
            id: 'd',
            startedAt: DateTime(2026, 11, 23, 14, 0),
            endedAt: DateTime(2026, 11, 23, 14, 30),
            minutes: 10,
          ),
          _session(
            id: 'e',
            startedAt: DateTime(2026, 11, 24, 15, 0),
            endedAt: DateTime(2026, 11, 24, 15, 30),
            minutes: 10,
          ),
        ],
      );
      expect(hourly.hasEnoughData, isTrue);
      expect(hourly.sampleCount, 5);
      expect(hourly.distinctDays, 4);
      expect(hourly.peakWindowLabel, '09:00–11:00');
      expect(hourly.buckets[9].minutes, 35);
      expect(hourly.buckets[10].minutes, 30);
    });

    test('不足 5 段或不足 3 天不给峰值', () {
      final List<FocusSession> fiveSameDay = List<FocusSession>.generate(
        5,
        (int i) => _session(
          id: 's-$i',
          startedAt: DateTime(2026, 11, 25, 9 + i, 0),
          endedAt: DateTime(2026, 11, 25, 9 + i, 30),
          minutes: 30,
        ),
      );
      final ArchiveHourlyDistribution sameDay = _analytics.buildHourly(
        scoped: fiveSameDay,
      );
      expect(sameDay.hasEnoughData, isFalse);
      expect(sameDay.peakStartHour, isNull);
      expect(sameDay.peakWindowLabel, isEmpty);

      final ArchiveHourlyDistribution empty = _analytics.buildHourly(
        scoped: const <FocusSession>[],
      );
      expect(empty.hasEnoughData, isFalse);
      expect(empty.peakWindowLabel, isEmpty);
      expect(empty.peakStartHour, isNull);
    });

    test('平局优先首小时时长更大的窗口', () {
      // 9 时=0，10 时=30，11 时=0；[9,10] 与 [10,11] 同为 30，优先 [10,11]。
      final ArchiveHourlyDistribution hourly = _analytics.buildHourly(
        scoped: <FocusSession>[
          for (int day = 21; day <= 25; day += 1)
            _session(
              id: 's-$day',
              startedAt: DateTime(2026, 11, day, 10, 0),
              endedAt: DateTime(2026, 11, day, 10, 30),
              minutes: 30,
            ),
        ],
      );
      expect(hourly.hasEnoughData, isTrue);
      expect(hourly.peakStartHour, 10);
      expect(hourly.peakWindowLabel, '10:00–12:00');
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
    test('日期按结束日归属，小时按开始小时统计', () {
      final FocusSession crossMidnight = _session(
        id: 'cross',
        startedAt: DateTime(2026, 11, 24, 23, 50),
        endedAt: DateTime(2026, 11, 25, 0, 20),
        minutes: 30,
      );
      final ArchiveRangeWindow todayWindow = _analytics.window(
        ArchivePeriod.day,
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
      // 日趋势落在 startedAt.hour = 23。
      expect(
        _analytics
            .buildTrend(
              scoped: <FocusSession>[crossMidnight],
              window: todayWindow,
            )[23]
            .minutes,
        30,
      );
      expect(
        _analytics
            .buildHourly(scoped: <FocusSession>[crossMidnight])
            .buckets[23]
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
        ArchivePeriod.day,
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
        period: ArchivePeriod.week,
        tagFilter: ArchiveAnalytics.allTags,
        now: now,
      );
      expect(data.hasAnySessions, isFalse);
      expect(data.hasSessionsInRange, isFalse);
      expect(data.summary.purityPct, isNull);
      expect(data.summary.deltaPct, isNull);
      expect(data.maxTrendMinutes, 60);
      expect(data.maxHourMinutes, 15);
    });

    test('有历史但当期无记录：hasSessionsInRange 为 false', () {
      final ArchiveAnalyticsData data = _analytics.buildData(
        sessions: <FocusSession>[
          _session(id: 'old', endedAt: DateTime(2026, 9, 1, 9), minutes: 30),
        ],
        tags: _tags,
        period: ArchivePeriod.day,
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
        period: ArchivePeriod.week,
        tagFilter: 'tag-study',
        now: now,
      );
      expect(data.hasAnySessions, isTrue);
      expect(data.hasSessionsInRange, isTrue);
      expect(data.periodSessions, isEmpty);
      expect(data.summary.purityPct, isNull);
    });

    test('自定义区间与前 N 天对比、日历锚点取结束日', () {
      final ArchiveAnalyticsData data = _analytics.buildData(
        sessions: <FocusSession>[
          _session(id: 'in', endedAt: DateTime(2026, 11, 10, 9), minutes: 45),
          _session(id: 'prev', endedAt: DateTime(2026, 11, 1, 9), minutes: 30),
          _session(id: 'out', endedAt: DateTime(2026, 11, 22, 9), minutes: 80),
        ],
        tags: _tags,
        period: ArchivePeriod.custom,
        customRange: ArchiveDateRange(
          start: DateTime(2026, 11, 3),
          end: DateTime(2026, 11, 17),
        ),
        tagFilter: ArchiveAnalytics.allTags,
        now: now,
      );
      expect(data.periodSessions.map((FocusSession s) => s.id), <String>['in']);
      expect(data.summary.totalMinutes, 45);
      expect(data.summary.previousTotalMinutes, 30);
      expect(data.summary.deltaPct, 50);
      expect(data.window.heatmapAnchorDate, DateTime(2026, 11, 17));
      expect(_cell(data.heatmap, '2026-11-18').isDisabled, isTrue);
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
        period: ArchivePeriod.week,
        tagFilter: ArchiveAnalytics.allTags,
        now: now,
      );
      expect(data.maxTrendMinutes, 120);
      expect(data.maxHourMinutes, 120);
      expect(data.periodSessions.single.id, 'long');
    });
  });
}
