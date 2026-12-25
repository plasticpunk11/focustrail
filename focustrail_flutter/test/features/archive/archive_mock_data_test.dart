import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/services/archive_analytics.dart';
import 'package:focustrail_flutter/features/archive/dev/archive_mock_data.dart';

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

  test('日 / 周 / 月 / 年均有数据，且今天的标签覆盖全部内置标签', () {
    const ArchiveAnalytics analytics = ArchiveAnalytics();
    for (final StatsRange range in StatsRange.values) {
      final ArchiveAnalyticsData data = analytics.buildData(
        sessions: sessions,
        tags: ArchiveMockData.fallbackTags,
        range: range,
        tagFilter: ArchiveAnalytics.allTags,
        now: now,
      );
      expect(data.periodSessions, isNotEmpty, reason: range.name);
      expect(data.tagItems, isNotEmpty, reason: range.name);
      expect(data.hasSessionsInRange, isTrue, reason: range.name);
    }

    final ArchiveAnalyticsData day = analytics.buildData(
      sessions: sessions,
      tags: ArchiveMockData.fallbackTags,
      range: StatsRange.day,
      tagFilter: ArchiveAnalytics.allTags,
      now: now,
    );
    expect(day.summary.count, 5);
    expect(
      day.tagItems.map((ArchiveTagItem item) => item.tagId).toSet(),
      <String>{'tag-work', 'tag-study', 'tag-read', 'tag-write', 'tag-explore'},
    );
    expect(day.summary.deltaPct, isNotNull);

    final ArchiveAnalyticsData year = analytics.buildData(
      sessions: sessions,
      tags: ArchiveMockData.fallbackTags,
      range: StatsRange.year,
      tagFilter: ArchiveAnalytics.allTags,
      now: now,
    );
    expect(year.summary.deltaPct, isNotNull);
  });

  test('热力图覆盖 1~4 级强度，且分心次数有零与非零', () {
    const ArchiveAnalytics analytics = ArchiveAnalytics();
    final ArchiveAnalyticsData data = analytics.buildData(
      sessions: sessions,
      tags: ArchiveMockData.fallbackTags,
      range: StatsRange.week,
      tagFilter: ArchiveAnalytics.allTags,
      now: now,
    );
    final Set<int> levels = <int>{
      for (final List<ArchiveHeatmapCell> column in data.heatmap.columns)
        for (final ArchiveHeatmapCell cell in column)
          if (!cell.isFuture) cell.level,
    };
    expect(levels, containsAll(<int>[0, 1, 2, 3, 4]));

    final Set<int> distractions = <int>{
      for (final FocusSession session in sessions) session.distractCount,
    };
    expect(distractions, contains(0));
    expect(distractions.any((int count) => count > 0), isTrue);
  });
}
