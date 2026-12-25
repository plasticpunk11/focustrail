import '../../domain/support/date_key.dart';
import '../models/enums.dart';
import '../models/focus_session.dart';
import '../models/journal_entry.dart';
import '../models/route.dart';
import '../models/settlement_result.dart';
import '../models/trek.dart';
import '../models/trip_photo.dart';
import 'focus_store.dart';
import 'settlement_engine.dart';
import 'streak_engine.dart';

/// 一次结算的纯计算产物：平台层拿到后各自决定如何持久化 / 发流。
///
/// IO（drift）与 Web（内存）的 `settle` 曾逐字内联这段编排，
/// 差异只在「读 treks / appState」与「写回」两端。抽出后新增结算口径
/// 只改这一处，两端天然一致。
class FocusSettlementComputation {
  const FocusSettlementComputation({
    required this.session,
    required this.updatedTrek,
    required this.result,
    required this.nextStreakDays,
    required this.today,
  });

  final FocusSession session;
  final Trek updatedTrek;
  final SettlementResult result;
  final int nextStreakDays;
  final String today;
}

/// 从结算请求 + 当前 treks + appState 快照算出完整结算，不做任何 I/O。
FocusSettlementComputation computeFocusSettlement({
  required SettlementRequest request,
  required List<Trek> treks,
  required String lastActiveDate,
  required int currentStreakDays,
  required DateTime now,
}) {
  const SettlementEngine settlement = SettlementEngine();
  const StreakEngine streak = StreakEngine();

  final DateTime localNow = now.toLocal();
  final String nowIso = localNow.toUtc().toIso8601String();
  final Trek? targetTrek = findTargetTrek(treks, request.route.id);
  final double prevWalkedMeters = targetTrek?.walkedMeters ?? 0;
  final Set<int> prevHits = <int>{
    ...(targetTrek?.hitMilestoneIndices ?? const <int>[0]),
  };

  final double effectiveSeconds = settlement.effectiveSecondsForSettlement(
    effectiveSeconds: request.effectiveSeconds,
    abandoned: request.abandoned,
  );
  final SettlementNumbers numbers = settlement.compute(
    route: request.route,
    effectiveSeconds: effectiveSeconds,
    sessionMeters: request.sessionMeters,
    prevWalkedMeters: prevWalkedMeters,
    prevHitMilestoneIndices: prevHits,
  );

  final String trekId =
      targetTrek?.id ?? 'trek-${localNow.microsecondsSinceEpoch}';
  final FocusSession session = settlement.buildSession(
    id: 'sess-${localNow.microsecondsSinceEpoch}',
    trekId: trekId,
    routeId: request.route.id,
    startedAt: request.startedAtIso,
    endedAt: nowIso,
    effectiveSeconds: effectiveSeconds,
    metersEarned: numbers.metersEarned,
    pauseSeconds: request.pauseSeconds,
    distractSeconds: request.distractSeconds,
    distractCount: request.distractCount,
    tagId: request.config.tagId,
    planOccurrenceId: request.config.planOccurrenceId,
    timerMode: request.config.timerMode,
    plannedSeconds: request.config.plannedSeconds,
  );
  final Trek updatedTrek = settlement.buildTrekAfterSettlement(
    targetTrek: targetTrek,
    route: request.route,
    numbers: numbers,
    session: session,
    abandoned: request.abandoned,
    now: localNow,
  );

  final String today = todayKey(now: localNow);
  final int nextStreak = streak.nextStreakDays(
    lastActiveDate: lastActiveDate,
    currentStreakDays: currentStreakDays,
    today: today,
    yesterday: yesterdayKey(now: localNow),
  );

  return FocusSettlementComputation(
    session: session,
    updatedTrek: updatedTrek,
    today: today,
    nextStreakDays: nextStreak,
    result: SettlementResult(
      session: session,
      route: request.route,
      prevWalkedMeters: numbers.prevWalkedMeters,
      newWalkedMeters: numbers.newWalkedMeters,
      newlyHitMilestones: settlement.newlyHitMilestones(
        route: request.route,
        numbers: numbers,
      ),
      newlyGeneratedJournals: const <JournalEntry>[],
      newlyCapturedPhotos: const <TripPhoto>[],
      justFinished: numbers.justFinished,
      overflowMeters: numbers.overflowMeters,
    ),
  );
}

/// 定位结算目标 trek：active 优先，否则取第一个 paused。
Trek? findTargetTrek(List<Trek> treks, String routeId) {
  Trek? paused;
  for (final Trek trek in treks) {
    if (trek.routeId != routeId) continue;
    if (trek.status == TrekStatus.active) return trek;
    if (trek.status == TrekStatus.paused) paused ??= trek;
  }
  return paused;
}

/// 付费路线 id 集合（免费路线由 RouteAccess 按 priceType 覆盖，不落库）。
Set<String> paidRouteIds(Iterable<Route> routes) => <String>{
  for (final Route route in routes)
    if (route.priceType != RoutePriceType.free) route.id,
};
