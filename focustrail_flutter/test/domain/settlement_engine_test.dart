import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/services/settlement_engine.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  const SettlementEngine engine = SettlementEngine();
  final Route route = loadCatalogFromDisk().requireRoute('gedisi-canyon');
  final DateTime now = DateTime(2026, 11, 21, 10);

  FocusSession session({
    String trekId = 'trek-1',
    double effective = 600,
    int distract = 1,
  }) => engine.buildSession(
    id: 'sess-1',
    trekId: trekId,
    routeId: route.id,
    startedAt: '2026-11-21T09:00:00.000Z',
    endedAt: '2026-11-21T09:10:00.000Z',
    effectiveSeconds: effective,
    metersEarned: effective / 60 * 100,
    pauseSeconds: 5,
    distractSeconds: 12,
    distractCount: distract,
    tagId: 'tag-work',
    planOccurrenceId: 'b1@2026-11-21',
    plannedSeconds: 600,
  );

  group('SettlementEngine 辅助口径', () {
    test('会话时长下限：正常结束至少 1 秒，放弃按原值', () {
      expect(
        engine.effectiveSecondsForSettlement(
          effectiveSeconds: 0,
          abandoned: false,
        ),
        1,
      );
      expect(
        engine.effectiveSecondsForSettlement(
          effectiveSeconds: 0,
          abandoned: true,
        ),
        0,
      );
    });

    test('纪念品仅在首次完成时发放', () {
      expect(
        engine.souvenirToAward(
          route: route,
          justFinished: true,
          obtainedSouvenirIds: const <String>{},
        ),
        route.souvenir.id,
      );
      expect(
        engine.souvenirToAward(
          route: route,
          justFinished: true,
          obtainedSouvenirIds: <String>{route.souvenir.id},
        ),
        isNull,
      );
      expect(
        engine.souvenirToAward(
          route: route,
          justFinished: false,
          obtainedSouvenirIds: const <String>{},
        ),
        isNull,
      );
    });

    test('旧快照结算使用迁移后的实际会话里程', () {
      final SettlementNumbers numbers = engine.compute(
        route: route,
        effectiveSeconds: 660,
        sessionMeters: 600,
      );
      expect(numbers.metersEarned, 600);
      expect(numbers.newWalkedMeters, 600);
    });

    test('当日分钟数累加', () {
      expect(
        engine.nextDailyMinutes(prevMinutes: 30, effectiveSeconds: 1500),
        55,
      );
    });

    test('buildSession 字段直译', () {
      final FocusSession s = session();
      expect(s.timerMode, TimerMode.countdown);
      expect(s.tagId, 'tag-work');
      expect(s.planOccurrenceId, 'b1@2026-11-21');
      expect(s.plannedSeconds, 600);
      expect(s.pauseSeconds, 5);
      expect(s.endedAt, '2026-11-21T09:10:00.000Z');
    });
  });

  group('SettlementEngine.buildTrekAfterSettlement', () {
    test('既有 trek：累加并更新命中 / 完成状态', () {
      final Trek before = Trek(
        id: 'trek-1',
        routeId: route.id,
        status: TrekStatus.paused,
        walkedMeters: 9000,
        focusSecondsTotal: 300,
        distractionCount: 2,
        abandonCount: 1,
        startedAt: '2026-11-20T09:00:00.000Z',
        updatedAt: '2026-11-20T09:00:00.000Z',
        hitMilestoneIndices: const <int>[0, 1],
      );
      final SettlementNumbers numbers = engine.compute(
        route: route,
        effectiveSeconds: 600,
        prevWalkedMeters: before.walkedMeters,
        prevHitMilestoneIndices: before.hitMilestoneIndices.toSet(),
      );
      final FocusSession s = session();
      final Trek after = engine.buildTrekAfterSettlement(
        targetTrek: before,
        route: route,
        numbers: numbers,
        session: s,
        abandoned: false,
        now: now,
      );

      expect(after.status, TrekStatus.finished);
      expect(after.walkedMeters, route.totalMeters);
      expect(after.focusSecondsTotal, 900);
      expect(after.distractionCount, 3);
      expect(after.abandonCount, 1);
      expect(after.finishedAt, now.toUtc().toIso8601String());
      expect(after.hitMilestoneIndices, <int>[0, 1, 2]);
    });

    test('无既有 trek：新建并保留 hit 0', () {
      final SettlementNumbers numbers = engine.compute(
        route: route,
        effectiveSeconds: 120,
      );
      final FocusSession s = session(trekId: 'trek-new', effective: 120);
      final Trek after = engine.buildTrekAfterSettlement(
        targetTrek: null,
        route: route,
        numbers: numbers,
        session: s,
        abandoned: true,
        now: now,
      );
      expect(after.id, 'trek-new');
      expect(after.status, TrekStatus.active);
      expect(after.focusSecondsTotal, 120);
      expect(after.abandonCount, 1);
      expect(after.walkedMeters, 200);
      expect(after.hitMilestoneIndices, <int>[0]);
    });
  });
}
