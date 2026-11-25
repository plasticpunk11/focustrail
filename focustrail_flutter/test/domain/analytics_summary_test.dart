import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/services/analytics_engine.dart';

FocusSession _session({
  required String id,
  required DateTime endedAt,
  required double seconds,
  required double meters,
  int distractCount = 0,
  String tagId = 'tag-work',
}) {
  final DateTime endedUtc = endedAt.toUtc();
  return FocusSession(
    id: id,
    trekId: 'trek-1',
    routeId: 'wugongshan-classic',
    startedAt: endedUtc
        .subtract(Duration(seconds: seconds.round()))
        .toIso8601String(),
    endedAt: endedUtc.toIso8601String(),
    effectiveSeconds: seconds,
    metersEarned: meters,
    pauseSeconds: 0,
    distractSeconds: distractCount * 24,
    distractCount: distractCount,
    convertRate: ConvertRate.rate100,
    tagId: tagId,
    timerMode: TimerMode.countdown,
  );
}

void main() {
  const AnalyticsEngine engine = AnalyticsEngine();
  final DateTime now = DateTime(2026, 11, 22, 10);

  test('buildSummary：累计专注/里程、纯净率、活跃日均（对齐 Web）', () {
    final List<FocusSession> sessions = <FocusSession>[
      _session(id: 's1', endedAt: now, seconds: 1800, meters: 3000),
      _session(
        id: 's2',
        endedAt: DateTime(2026, 11, 21, 21),
        seconds: 600,
        meters: 1000,
        distractCount: 2,
      ),
    ];

    final AnalyticsSummary summary = engine.buildSummary(
      sessions: sessions,
      range: StatsRange.week,
      tagFilter: AnalyticsEngine.allTags,
      now: now,
    );

    expect(summary.count, 2);
    expect(summary.totalSec, 2400);
    expect(summary.totalMeters, 4000);
    // 1 次零分心 / 2 次会话 = 50%
    expect(summary.purityPct, 50);
    // 2400s / 60 / min(56 天跨度, 2 个活跃日) = 20 分钟
    expect(summary.avgDailyMin, 20);
  });

  test('buildSummary：空集合纯净率 100%、日均 0', () {
    final AnalyticsSummary summary = engine.buildSummary(
      sessions: const <FocusSession>[],
      range: StatsRange.day,
      tagFilter: AnalyticsEngine.allTags,
      now: now,
    );
    expect(summary.count, 0);
    expect(summary.totalSec, 0);
    expect(summary.purityPct, 100);
    expect(summary.avgDailyMin, 0);
  });

  test('buildSummary：标签筛选只统计命中标签，缺失标签归 tag-explore', () {
    final List<FocusSession> sessions = <FocusSession>[
      _session(id: 's1', endedAt: now, seconds: 1200, meters: 2000),
      _session(
        id: 's2',
        endedAt: now,
        seconds: 600,
        meters: 1000,
        tagId: 'tag-explore',
      ),
    ];

    final AnalyticsSummary filtered = engine.buildSummary(
      sessions: sessions,
      range: StatsRange.week,
      tagFilter: 'tag-explore',
      now: now,
    );
    expect(filtered.count, 1);
    expect(filtered.totalSec, 600);
    // 600s / 60 / min(56, 1) = 10 分钟
    expect(filtered.avgDailyMin, 10);
  });
}
