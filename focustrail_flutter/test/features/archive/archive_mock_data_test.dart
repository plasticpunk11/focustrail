import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/dev/archive_mock_data.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/services/archive_analytics.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 16, 10, 30);
  final List<FocusSession> sessions = ArchiveMockData.sessions(now);

  test('生成确定性、唯一 id 且不含未来时间', () {
    final List<FocusSession> again = ArchiveMockData.sessions(now);
    expect(again.length, sessions.length);
    expect(again.first.id, sessions.first.id);
    expect(again.last.id, sessions.last.id);

    expect(sessions.length, greaterThan(100));
    final Set<String> ids = <String>{
      for (final FocusSession session in sessions) session.id,
    };
    expect(ids.length, sessions.length);

    for (final FocusSession session in sessions) {
      expect(session.id, startsWith('archive-mock-'));
      final DateTime ended = DateTime.parse(session.endedAt).toLocal();
      final DateTime started = DateTime.parse(session.startedAt).toLocal();
      expect(ended.isAfter(now), isFalse, reason: session.id);
      expect(started.isAfter(ended), isFalse, reason: session.id);
      expect(session.effectiveSeconds, greaterThan(0), reason: session.id);
    }
  });

  test('日 / 周 / 月以及任意过去锚点、自定义区间均有数据', () {
    const ArchiveAnalytics analytics = ArchiveAnalytics();
    for (final ArchivePeriod period in <ArchivePeriod>[
      ArchivePeriod.day,
      ArchivePeriod.week,
      ArchivePeriod.month,
    ]) {
      final ArchiveAnalyticsData data = analytics.buildData(
        sessions: sessions,
        tags: ArchiveMockData.fallbackTags,
        period: period,
        tagFilter: ArchiveAnalytics.allTags,
        now: now,
      );
      expect(data.periodSessions, isNotEmpty, reason: period.name);
      expect(data.tagItems, isNotEmpty, reason: period.name);
      expect(data.hasSessionsInRange, isTrue, reason: period.name);
      expect(data.window.isCurrent, isTrue, reason: period.name);
    }

    final ArchiveAnalyticsData pastDay = analytics.buildData(
      sessions: sessions,
      tags: ArchiveMockData.fallbackTags,
      period: ArchivePeriod.day,
      anchorDate: DateTime(2026, 11, 19),
      tagFilter: ArchiveAnalytics.allTags,
      now: now,
    );
    expect(pastDay.hasSessionsInRange, isTrue);
    expect(pastDay.window.isCurrent, isFalse);
    expect(pastDay.window.heatmapAnchorDate, DateTime(2026, 11, 19));

    final ArchiveAnalyticsData pastWeek = analytics.buildData(
      sessions: sessions,
      tags: ArchiveMockData.fallbackTags,
      period: ArchivePeriod.week,
      anchorDate: DateTime(2026, 10, 15),
      tagFilter: ArchiveAnalytics.allTags,
      now: now,
    );
    expect(pastWeek.hasSessionsInRange, isTrue);

    for (final ArchiveDateRange range in <ArchiveDateRange>[
      ArchiveDateRange(
        start: DateTime(2026, 12, 2),
        end: DateTime(2026, 12, 16),
      ),
      ArchiveDateRange(
        start: DateTime(2026, 8, 28),
        end: DateTime(2026, 12, 16),
      ),
      ArchiveDateRange(
        start: DateTime(2025, 12, 16),
        end: DateTime(2026, 12, 16),
      ),
    ]) {
      final ArchiveAnalyticsData data = analytics.buildData(
        sessions: sessions,
        tags: ArchiveMockData.fallbackTags,
        period: ArchivePeriod.custom,
        customRange: range,
        tagFilter: ArchiveAnalytics.allTags,
        now: now,
      );
      expect(data.periodSessions, isNotEmpty, reason: range.toString());
      expect(data.hasSessionsInRange, isTrue, reason: range.toString());
      expect(
        data.window.heatmapAnchorDate,
        range.end,
        reason: range.toString(),
      );
      expect(data.trendItems.length, greaterThan(0), reason: range.toString());
      expect(
        data.trendItems.length,
        lessThanOrEqualTo(18),
        reason: range.toString(),
      );
    }

    final ArchiveAnalyticsData day = analytics.buildData(
      sessions: sessions,
      tags: ArchiveMockData.fallbackTags,
      period: ArchivePeriod.day,
      tagFilter: ArchiveAnalytics.allTags,
      now: now,
    );
    expect(day.summary.count, 5);
    expect(
      day.tagItems.map((ArchiveTagItem item) => item.tagId).toSet(),
      <String>{'tag-work', 'tag-study', 'tag-read', 'tag-write', 'tag-explore'},
    );
    expect(day.summary.deltaPct, isNotNull);

    final ArchiveAnalyticsData customEmpty = analytics.buildData(
      sessions: sessions,
      tags: ArchiveMockData.fallbackTags,
      period: ArchivePeriod.custom,
      customRange: ArchiveDateRange(
        start: DateTime(2020, 1, 1),
        end: DateTime(2020, 1, 15),
      ),
      tagFilter: ArchiveAnalytics.allTags,
      now: now,
    );
    expect(customEmpty.hasAnySessions, isTrue);
    expect(customEmpty.hasSessionsInRange, isFalse);
    expect(customEmpty.periodSessions, isEmpty);
  });

  test('热力图覆盖 1~4 级强度，且分心次数有零与非零', () {
    const ArchiveAnalytics analytics = ArchiveAnalytics();
    final ArchiveAnalyticsData data = analytics.buildData(
      sessions: sessions,
      tags: ArchiveMockData.fallbackTags,
      period: ArchivePeriod.week,
      tagFilter: ArchiveAnalytics.allTags,
      now: now,
    );
    final Set<int> levels = <int>{
      for (final List<ArchiveHeatmapCell> column in data.heatmap.columns)
        for (final ArchiveHeatmapCell cell in column)
          if (!cell.isDisabled) cell.level,
    };
    expect(levels, containsAll(<int>[0, 1, 2, 3, 4]));

    final Set<int> distractions = <int>{
      for (final FocusSession session in sessions) session.distractCount,
    };
    expect(distractions, contains(0));
    expect(distractions.any((int count) => count > 0), isTrue);
  });
}
