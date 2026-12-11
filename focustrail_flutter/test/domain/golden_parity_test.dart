import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/dev/analytics_engine_reference.dart';
import 'package:focustrail_flutter/domain/models/achievement.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/pending_moment.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/services/achievement_engine.dart';
import 'package:focustrail_flutter/domain/services/narrative_engine.dart';
import 'package:focustrail_flutter/domain/services/settlement_engine.dart';
import 'package:focustrail_flutter/domain/services/streak_engine.dart';
import 'package:focustrail_flutter/domain/services/trek_progress_engine.dart';

import '../helpers/catalog_fixture.dart';

/// 对拍 JSON 深度比较（数字容差 1e-6）。
void expectJson(Object? actual, Object? expected, String path) {
  if (expected == null) {
    expect(actual, isNull, reason: path);
    return;
  }
  if (expected is num) {
    expect(actual, isA<num>(), reason: path);
    expect(
      (actual! as num).toDouble(),
      closeTo(expected.toDouble(), 1e-6),
      reason: path,
    );
    return;
  }
  if (expected is bool) {
    expect(actual, expected, reason: path);
    return;
  }
  if (expected is String) {
    expect(actual, expected, reason: path);
    return;
  }
  if (expected is List) {
    expect(actual, isA<List<Object?>>(), reason: path);
    final List<Object?> actualList = (actual! as List<dynamic>).cast<Object?>();
    expect(actualList.length, expected.length, reason: path);
    for (int i = 0; i < expected.length; i += 1) {
      expectJson(actualList[i], expected[i], '$path[$i]');
    }
    return;
  }
  if (expected is Map) {
    expect(actual, isA<Map<String, dynamic>>(), reason: path);
    final Map<String, dynamic> actualMap = (actual! as Map<dynamic, dynamic>)
        .cast<String, dynamic>();
    final Map<String, dynamic> expectedMap = expected.cast<String, dynamic>();
    for (final String key in expectedMap.keys) {
      expect(actualMap.containsKey(key), isTrue, reason: '$path.$key 缺失');
      expectJson(actualMap[key], expected[key], '$path.$key');
    }
    expect(
      actualMap.keys.where((String k) => !expectedMap.containsKey(k)),
      isEmpty,
      reason: '$path 存在多余键',
    );
    return;
  }
  fail('$path 未支持的类型: ${expected.runtimeType}');
}

void main() {
  final Map<String, dynamic> fixture =
      jsonDecode(
            File('test/fixtures/golden_expectations.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
  final TrailCatalog catalog = loadCatalogFromDisk();
  const SettlementEngine settlement = SettlementEngine();
  const TrekProgressEngine progress = TrekProgressEngine();
  final NarrativeEngine narrative = NarrativeEngine(catalog: catalog);
  const AnalyticsEngine analytics = AnalyticsEngine();
  final DateTime anchor = DateTime.parse(fixture['anchorLocal'] as String);

  group('领域引擎语义基线', () {
    /// 结算引擎语义不变量，以 fixture 中的输入矩阵驱动
    /// （routeId / effectiveSeconds / convertRate / prevWalked / prevHits）。
    ///
    /// 旧实现逐字段对拍已删除的 legacy Node 引擎输出；对拍源头不存在后，
    /// 改为按引擎契约独立推导期望值——固定换算、封顶不丢失、
    /// justFinished 边界、里程碑补发、奇遇与纪念品发放。
    test(
      '结算语义不变量（${(fixture['settlement'] as List<dynamic>).length} 组输入矩阵）',
      () {
        for (final dynamic raw
            in (fixture['settlement'] as List<dynamic>).cast<Object?>()) {
          final Map<String, dynamic> testCase = raw! as Map<String, dynamic>;
          final String caseKey = testCase['caseKey'] as String;
          final Route route = catalog.requireRoute(
            testCase['routeId'] as String,
          );
          final double effectiveSeconds = (testCase['effectiveSeconds'] as num)
              .toDouble();
          final ConvertRate rate = ConvertRate.fromWire(
            (testCase['convertRate'] as num).toInt(),
          );
          final Set<int> prevHits =
              (testCase['prevHitMilestoneIndices'] as List<dynamic>)
                  .cast<int>()
                  .toSet();
          final double prevWalked = (testCase['prevWalkedMeters'] as num)
              .toDouble();

          // 里程档位已废弃：按档位显式给出会话里程，验证结算矩阵本身。
          final SettlementNumbers numbers = settlement.compute(
            route: route,
            effectiveSeconds: effectiveSeconds,
            sessionMeters: effectiveSeconds / 60 * rate.metersPerMinute,
            prevWalkedMeters: prevWalked,
            prevHitMilestoneIndices: prevHits,
          );

          // 固定换算规则：新增里程只由有效时长 × 档位决定。
          expect(
            numbers.metersEarned,
            closeTo(effectiveSeconds / 60 * rate.metersPerMinute, 1e-6),
            reason: '$caseKey metersEarned',
          );
          expect(
            numbers.rawNewMeters,
            closeTo(prevWalked + numbers.metersEarned, 1e-6),
            reason: '$caseKey rawNewMeters',
          );
          expect(
            numbers.totalRouteMeters,
            closeTo(route.totalMeters, 1e-6),
            reason: '$caseKey totalRouteMeters',
          );
          // 封顶不丢失：new + overflow == raw，且 new 不越过路线总长。
          expect(
            numbers.newWalkedMeters + numbers.overflowMeters,
            closeTo(numbers.rawNewMeters, 1e-6),
            reason: '$caseKey 封顶守恒',
          );
          expect(
            numbers.newWalkedMeters,
            lessThanOrEqualTo(route.totalMeters + 1e-9),
            reason: '$caseKey newWalkedMeters 越过路线总长',
          );
          expect(
            numbers.overflowMeters,
            greaterThanOrEqualTo(0),
            reason: '$caseKey overflowMeters',
          );

          // justFinished：恰好这一次跨过终点才触发。
          expect(
            numbers.justFinished,
            prevWalked < route.totalMeters - 1e-9 &&
                numbers.newWalkedMeters >= route.totalMeters - 1e-9,
            reason: '$caseKey justFinished',
          );

          // 里程碑：只补发未命中过、且新进度已达阈值的索引。
          final Set<int> expectedHits = <int>{
            for (int idx = 0; idx < route.milestones.length; idx += 1)
              if (!prevHits.contains(idx) &&
                  numbers.newWalkedMeters >=
                      route.milestones[idx].thresholdMeters)
                idx,
          };
          expect(
            numbers.newlyHitMilestoneIndices.toSet(),
            expectedHits,
            reason: '$caseKey newlyHitMilestoneIndices',
          );

          // 奇遇补发：新增命中的里程碑上的路线奇遇。
          final List<String> encounterIds = progress
              .newlyUnlockedEncounters(
                route: route,
                allEncounters: catalog.encounters,
                newWalkedMeters: numbers.newWalkedMeters,
                ownedEncounterIds: const <String>{},
              )
              .map((enc) => enc.id)
              .toList();
          final Set<String> expectedEncounterIds = <String>{
            for (final enc in catalog.encounters)
              if (enc.routeId == route.id &&
                  numbers.newlyHitMilestoneIndices.contains(enc.milestoneIndex))
                enc.id,
          };
          expect(
            encounterIds.toSet(),
            expectedEncounterIds,
            reason: '$caseKey newlyUnlockedEncounterIds',
          );

          // 纪念品：只有完成且未拥有时发放。
          expect(
            settlement.souvenirToAward(
              route: route,
              justFinished: numbers.justFinished,
              obtainedSouvenirIds: const <String>{},
            ),
            numbers.justFinished ? route.souvenir.id : isNull,
            reason: '$caseKey souvenirId',
          );

          // 结算有效时长：非放弃原样透传。
          expect(
            settlement.effectiveSecondsForSettlement(
              effectiveSeconds: effectiveSeconds,
              abandoned: false,
            ),
            effectiveSeconds,
            reason: '$caseKey effectiveSeconds',
          );

          // 确定性：同输入两次计算完全一致。
          final SettlementNumbers again = settlement.compute(
            route: route,
            effectiveSeconds: effectiveSeconds,
            sessionMeters: effectiveSeconds / 60 * rate.metersPerMinute,
            prevWalkedMeters: prevWalked,
            prevHitMilestoneIndices: prevHits,
          );
          expect(again.toJson(), numbers.toJson(), reason: '$caseKey 确定性');
        }
      },
    );

    test('叙事 pick：600 秒门槛 / 480 秒间隔 / 上限 4 段', () {
      final Route route = catalog.requireRoute('wugongshan-classic');

      PendingMoment? pick(double seconds, int count) {
        final List<PendingMoment> existing = List<PendingMoment>.generate(
          count,
          (int i) => PendingMoment(
            id: 'pending-$i',
            kind: MomentKind.photo,
            triggerMeters: 0,
            milestoneName: route.id,
            elevationM: 1000,
            weather: '固定天气',
            briefHint: '',
            segmentIndex: i % 4,
            triggeredAtIso: anchor.toUtc().toIso8601String(),
            momentIndex: i,
            triggerEffectiveSeconds: i == 0 ? 600 : 600 + (i - 1) * 480.0,
          ),
        );
        return narrative.pickPendingMomentIfDue(
          route: route,
          effectiveSeconds: seconds,
          currentWalkedMeters: route.totalMeters * 0.3,
          currentElevationM: 1200,
          existingMoments: existing,
          now: anchor,
        );
      }

      expect(pick(599, 0), isNull);
      expect(pick(600, 0), isNotNull);
      expect(pick(1000, 0), isNotNull);
      expect(pick(1000, 1), isNull, reason: '距上一段不足 480 秒');
      expect(pick(1080, 1), isNotNull);
      expect(pick(1080, 4), isNull, reason: '上限 4 段');
    });

    test('叙事 assemble：每段拾光同时产出照片与手记', () {
      final Route route = catalog.requireRoute('wugongshan-classic');
      final MomentOutputs outputs = narrative.assembleMomentOutputs(
        route: route,
        pendingMoments: const <PendingMoment>[],
        focusTag: null,
        effectiveSeconds: 600,
        sessionId: 'sess-test',
        abandoned: false,
        now: anchor,
      );
      expect(outputs.journals, hasLength(1));
      expect(outputs.photos, hasLength(1));
      expect(outputs.moments, hasLength(1));
      expect(outputs.moments.first.photo, same(outputs.photos.first));
      expect(outputs.journals.first.content.contains('（海拔约'), isFalse);
      expect(outputs.journals.first.content.contains('专注'), isFalse);

      final MomentOutputs tooShort = narrative.assembleMomentOutputs(
        route: route,
        pendingMoments: const <PendingMoment>[],
        focusTag: null,
        effectiveSeconds: 599,
        sessionId: 'sess-test',
        abandoned: false,
        now: anchor,
      );
      expect(tooShort.isEmpty, isTrue);
    });

    test('分析范围/趋势/时段/标签/热力 与 Web 一致', () {
      final Map<String, dynamic> data =
          fixture['analytics'] as Map<String, dynamic>;
      final List<FocusSession> sessions = (data['sessions'] as List<dynamic>)
          .map((dynamic e) => FocusSession.fromJson(e as Map<String, dynamic>))
          .toList();
      final Map<String, int> daily = <String, int>{
        for (final MapEntry<String, dynamic> entry
            in (data['dailyMinutesByDate'] as Map<String, dynamic>).entries)
          entry.key: (entry.value as num).toInt(),
      };

      expect(
        progress.deriveDailyMinutes(sessions),
        daily,
        reason: 'dailyMinutesByDate',
      );

      for (final dynamic raw
          in (data['ranges'] as List<dynamic>).cast<Object?>()) {
        final Map<String, dynamic> rangeCase = raw! as Map<String, dynamic>;
        final StatsRange range = StatsRange.fromWire(
          rangeCase['range'] as String,
        );
        final String tagFilter = rangeCase['tagFilter'] as String;
        final String key = '${rangeCase['range']}/$tagFilter';

        final List<String> ids = analytics
            .filterSessionsByRangeAndTag(
              sessions,
              range,
              tagFilter,
              now: anchor,
            )
            .map((s) => s.id)
            .toList();
        expectJson(ids, rangeCase['filteredSessionIds'], '$key.filtered');
        expectJson(
          analytics
              .buildTrendBars(
                sessions: sessions,
                dailyMinutesByDate: daily,
                range: range,
                tagFilter: tagFilter,
                now: anchor,
              )
              .map((b) => b.toJson())
              .toList(),
          rangeCase['trendBars'],
          '$key.trend',
        );
        expectJson(
          analytics
              .buildHourlyDistribution(
                sessions: sessions,
                range: range,
                tagFilter: tagFilter,
                now: anchor,
              )
              .toJson(),
          rangeCase['hourly'],
          '$key.hourly',
        );
      }

      for (final dynamic raw
          in (data['tagBreakdown'] as List<dynamic>).cast<Object?>()) {
        final Map<String, dynamic> caseData = raw! as Map<String, dynamic>;
        final StatsRange range = StatsRange.fromWire(
          caseData['range'] as String,
        );
        expectJson(
          analytics
              .buildTagBreakdown(
                sessions: sessions,
                focusTags: catalog.focusTags,
                range: range,
                now: anchor,
              )
              .map((e) => e.toJson())
              .toList(),
          caseData['items'],
          'tagBreakdown/${caseData['range']}',
        );
      }

      for (final dynamic raw
          in (data['heatmaps'] as List<dynamic>).cast<Object?>()) {
        final Map<String, dynamic> caseData = raw! as Map<String, dynamic>;
        final List<List<HeatmapCell>> columns = analytics.buildHeatmapGrid(
          sessions: sessions,
          dailyMinutesByDate: daily,
          focusTags: catalog.focusTags,
          tagFilter: caseData['tagFilter'] as String,
          now: anchor,
        );
        expectJson(
          columns
              .map(
                (List<HeatmapCell> col) =>
                    col.map((HeatmapCell c) => c.toJson()).toList(),
              )
              .toList(),
          caseData['columns'],
          'heatmap/${caseData['tagFilter']}',
        );
      }
    });

    test('成就与连续天数一致', () {
      final Map<String, dynamic> data =
          fixture['achievements'] as Map<String, dynamic>;
      final List<Map<String, dynamic>> result = const AchievementEngine()
          .progress(
            definitions: catalog.achievements,
            sessions: List<FocusSession>.generate(
              (data['sessionsCount'] as num).toInt(),
              (int i) => FocusSession(
                id: 's$i',
                trekId: 't$i',
                routeId: 'wugongshan-classic',
                startedAt: '2026-11-21T09:00:00.000Z',
                endedAt: '2026-11-21T09:25:00.000Z',
                effectiveSeconds: 1500,
                metersEarned: 2500,
                pauseSeconds: 0,
                distractSeconds: 0,
                // 13 个零分心 + 3 个分心，与 Web seed 一致。
                distractCount: i < 13 ? 0 : 1,
                convertRate: ConvertRate.rate100,
              ),
            ),
            completedTreks: List<Trek>.generate(
              (data['completedTrekCount'] as num).toInt(),
              (int i) => Trek(
                id: 'done-$i',
                routeId: 'wugongshan-classic',
                status: TrekStatus.finished,
                walkedMeters: 1000,
                focusSecondsTotal: 600,
                distractionCount: 0,
                abandonCount: 0,
                startedAt: '2026-11-20T09:00:00.000Z',
                updatedAt: '2026-11-21T09:00:00.000Z',
                finishedAt: '2026-11-21T09:00:00.000Z',
                hitMilestoneIndices: const <int>[0],
              ),
            ),
            totalFocusSeconds: (data['totalFocusSeconds'] as num).toDouble(),
            totalWalkedMeters: (data['totalWalkedMeters'] as num).toDouble(),
          )
          .map((AchievementProgress p) => p.toJson())
          .toList();
      // completedTreks 只使用长度，构造一个长度正确的列表即可。
      expectJson(result, data['expected'], 'achievements');

      const StreakEngine streaks = StreakEngine();
      for (final dynamic raw
          in (fixture['streaks'] as List<dynamic>).cast<Object?>()) {
        final Map<String, dynamic> c = raw! as Map<String, dynamic>;
        expect(
          streaks.nextStreakDays(
            lastActiveDate: c['lastActiveDate'] as String,
            currentStreakDays: (c['current'] as num).toInt(),
            today: c['today'] as String,
            yesterday: c['yesterday'] as String,
          ),
          (c['expected'] as num).toInt(),
        );
      }
    });
  });
}
