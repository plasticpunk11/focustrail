import 'dart:math' as math;

import '../models/enums.dart';
import '../models/focus_session.dart';
import '../models/milestone.dart';
import '../models/route.dart';
import '../models/trek.dart';

/// 结算数值结果（附录 C.1）。
class SettlementNumbers {
  const SettlementNumbers({
    required this.metersEarned,
    required this.prevWalkedMeters,
    required this.rawNewMeters,
    required this.overflowMeters,
    required this.newWalkedMeters,
    required this.totalRouteMeters,
    required this.justFinished,
    required this.newlyHitMilestoneIndices,
  });

  final double metersEarned;
  final double prevWalkedMeters;
  final double rawNewMeters;
  final double overflowMeters;
  final double newWalkedMeters;
  final double totalRouteMeters;
  final bool justFinished;
  final List<int> newlyHitMilestoneIndices;

  Map<String, Object?> toJson() => <String, Object?>{
    'metersEarned': metersEarned,
    'prevWalkedMeters': prevWalkedMeters,
    'rawNewMeters': rawNewMeters,
    'overflowMeters': overflowMeters,
    'newWalkedMeters': newWalkedMeters,
    'totalRouteMeters': totalRouteMeters,
    'justFinished': justFinished,
    'newlyHitMilestoneIndices': newlyHitMilestoneIndices,
  };
}

/// 结算引擎：只做纯计算，不触碰数据库。
class SettlementEngine {
  const SettlementEngine();

  /// 正常结束会话时长下限为 1 秒；放弃按原值。
  double effectiveSecondsForSettlement({
    required double effectiveSeconds,
    required bool abandoned,
  }) => abandoned ? effectiveSeconds : math.max(effectiveSeconds, 1.0);

  SettlementNumbers compute({
    required Route route,
    required double effectiveSeconds,
    ConvertRate? convertRate,
    double? sessionMeters,
    double prevWalkedMeters = 0,
    Set<int> prevHitMilestoneIndices = const <int>{0},
  }) {
    final double totalRouteMeters = route.totalMeters;
    final int metersPerMinute =
        convertRate?.metersPerMinute ?? kMetersPerFocusMinute;
    final double metersEarned =
        sessionMeters ?? effectiveSeconds / 60 * metersPerMinute;
    final double rawNewMeters = prevWalkedMeters + metersEarned;
    final double overflowMeters = math.max(
      0.0,
      rawNewMeters - totalRouteMeters,
    );
    final double newWalkedMeters = math.min(totalRouteMeters, rawNewMeters);
    final bool justFinished =
        prevWalkedMeters < totalRouteMeters &&
        newWalkedMeters >= totalRouteMeters;

    final List<int> newlyHit = <int>[];
    for (int idx = 0; idx < route.milestones.length; idx += 1) {
      final Milestone milestone = route.milestones[idx];
      if (!prevHitMilestoneIndices.contains(idx) &&
          newWalkedMeters >= milestone.thresholdMeters) {
        newlyHit.add(idx);
      }
    }

    return SettlementNumbers(
      metersEarned: metersEarned,
      prevWalkedMeters: prevWalkedMeters,
      rawNewMeters: rawNewMeters,
      overflowMeters: overflowMeters,
      newWalkedMeters: newWalkedMeters,
      totalRouteMeters: totalRouteMeters,
      justFinished: justFinished,
      newlyHitMilestoneIndices: newlyHit,
    );
  }

  List<Milestone> newlyHitMilestones({
    required Route route,
    required SettlementNumbers numbers,
  }) => numbers.newlyHitMilestoneIndices
      .map((int idx) => route.milestones[idx])
      .toList(growable: false);

  /// 完成后发放纪念品（已拥有则不重复发放）。
  String? souvenirToAward({
    required Route route,
    required bool justFinished,
    required Set<String> obtainedSouvenirIds,
  }) {
    if (!justFinished) return null;
    if (obtainedSouvenirIds.contains(route.souvenir.id)) return null;
    return route.souvenir.id;
  }

  /// 当日累计分钟（`prev + round(effective/60)`）。
  int nextDailyMinutes({
    required int prevMinutes,
    required double effectiveSeconds,
  }) => prevMinutes + (effectiveSeconds / 60).round();

  FocusSession buildSession({
    required String id,
    required String trekId,
    required String routeId,
    required String startedAt,
    required String endedAt,
    required double effectiveSeconds,
    required double metersEarned,
    required double pauseSeconds,
    required double distractSeconds,
    required int distractCount,
    ConvertRate? convertRate,
    String? tagId,
    String? planOccurrenceId,
    TimerMode timerMode = TimerMode.countdown,
    double? plannedSeconds,
  }) => FocusSession(
    id: id,
    trekId: trekId,
    routeId: routeId,
    startedAt: startedAt,
    endedAt: endedAt,
    effectiveSeconds: effectiveSeconds,
    metersEarned: metersEarned,
    pauseSeconds: pauseSeconds,
    distractSeconds: distractSeconds,
    distractCount: distractCount,
    convertRate: convertRate ?? ConvertRate.rate100,
    tagId: tagId,
    planOccurrenceId: planOccurrenceId,
    timerMode: timerMode,
    plannedSeconds: plannedSeconds,
  );

  /// 结算后目标 trek（目标不存在则新建）；字段更新口径与 Web store 一致。
  Trek buildTrekAfterSettlement({
    required Trek? targetTrek,
    required Route route,
    required SettlementNumbers numbers,
    required FocusSession session,
    required bool abandoned,
    required DateTime now,
  }) {
    final String nowIso = now.toUtc().toIso8601String();
    if (targetTrek == null) {
      final Set<int> hits = <int>{0, ...numbers.newlyHitMilestoneIndices};
      return Trek(
        id: session.trekId,
        routeId: route.id,
        status: numbers.justFinished ? TrekStatus.finished : TrekStatus.active,
        walkedMeters: numbers.newWalkedMeters,
        focusSecondsTotal: session.effectiveSeconds,
        distractionCount: session.distractCount,
        abandonCount: abandoned ? 1 : 0,
        startedAt: session.startedAt,
        updatedAt: nowIso,
        finishedAt: numbers.justFinished ? nowIso : null,
        hitMilestoneIndices: hits.toList(growable: false),
      );
    }

    final Set<int> hits = <int>{
      ...targetTrek.hitMilestoneIndices,
      ...numbers.newlyHitMilestoneIndices,
    };
    return targetTrek.copyWith(
      status: numbers.justFinished ? TrekStatus.finished : TrekStatus.active,
      walkedMeters: numbers.newWalkedMeters,
      focusSecondsTotal:
          targetTrek.focusSecondsTotal + session.effectiveSeconds,
      distractionCount: targetTrek.distractionCount + session.distractCount,
      abandonCount: targetTrek.abandonCount + (abandoned ? 1 : 0),
      updatedAt: nowIso,
      finishedAt: numbers.justFinished ? nowIso : targetTrek.finishedAt,
      hitMilestoneIndices: hits.toList(growable: false),
    );
  }
}
