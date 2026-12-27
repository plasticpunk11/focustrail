import '../../domain/support/date_key.dart';
import '../models/enums.dart';
import '../models/focus_session.dart';
import '../models/route.dart';
import '../models/trek.dart';
import '../support/billing_policy.dart';
import 'roam_route_resolver.dart';

/// 路线选择结果（免费版搁置上限）。
///
/// 拒绝原因只给结构化标志；具体提示文案由 UI 用 ARB 还原。
class TrekSelectionResult {
  const TrekSelectionResult({
    required this.ok,
    required this.treks,
    this.pausedLimitReached = false,
  });

  final bool ok;
  final List<Trek> treks;

  /// 触发免费版搁置上限（UI 据此还原提示文案）。
  final bool pausedLimitReached;
}

/// 里程换算、里程碑命中、搁置上限、trek 聚合。
class TrekProgressEngine {
  const TrekProgressEngine();

  List<int> newlyHitMilestoneIndices({
    required Route route,
    required Set<int> prevHitIndices,
    required double newWalkedMeters,
  }) {
    final List<int> result = <int>[];
    for (int idx = 0; idx < route.milestones.length; idx += 1) {
      if (!prevHitIndices.contains(idx) &&
          newWalkedMeters >= route.milestones[idx].thresholdMeters) {
        result.add(idx);
      }
    }
    return result;
  }

  bool isRouteUnlocked({
    required RoutePriceType priceType,
    required bool isPro,
    required Set<String> unlockedRouteIds,
    required String routeId,
    bool iapEnabled = kIapEnabled,
  }) {
    // 明确免费策略（ADR-0011）：未接入真实 IAP 时全部路线免费开放。
    if (!iapEnabled) return true;
    if (priceType == RoutePriceType.free) return true;
    if (isPro) return true;
    return unlockedRouteIds.contains(routeId);
  }

  int pausedCount(List<Trek> treks) =>
      treks.where((Trek t) => t.status == TrekStatus.paused).length;

  /// 已完成官方路线（过滤 `roam:` 合成路线；漫游有独立统计口径）。
  List<Trek> completedTreks(List<Trek> treks) {
    final List<Trek> finished = treks
        .where(
          (Trek t) =>
              t.status == TrekStatus.finished &&
              !RoamRouteResolver.isRoamRouteId(t.routeId),
        )
        .toList();
    finished.sort((Trek a, Trek b) {
      final String aKey = a.finishedAt ?? a.updatedAt;
      final String bKey = b.finishedAt ?? b.updatedAt;
      return bKey.compareTo(aKey);
    });
    return finished;
  }

  List<Trek> pausedTreks(List<Trek> treks) =>
      treks.where((Trek t) => t.status == TrekStatus.paused).toList();

  double totalWalkedMeters(List<Trek> treks) =>
      treks.fold<double>(0, (double sum, Trek t) => sum + t.walkedMeters);

  double totalFocusSeconds(List<Trek> treks) =>
      treks.fold<double>(0, (double sum, Trek t) => sum + t.focusSecondsTotal);

  /// 单次会话折算的整分钟数（全局唯一口径）。
  ///
  /// 有效时长 <= 0 记 0；不足 1 分钟的会话记 1 分钟（与档案统计一致，
  /// 避免「档案 1 分钟、首页 0 分钟」的同事实两数字）。
  int sessionMinutes(FocusSession session) {
    if (session.effectiveSeconds <= 0) return 0;
    final int rounded = (session.effectiveSeconds / 60).round();
    return rounded < 1 ? 1 : rounded;
  }

  /// 按本地 `endedAt` 日期分组求和（跨午夜归结束日）。
  Map<String, int> deriveDailyMinutes(List<FocusSession> sessions) {
    final Map<String, int> result = <String, int>{};
    for (final FocusSession session in sessions) {
      final String key = sessionDateKey(
        endedAt: session.endedAt,
        startedAt: session.startedAt,
      );
      final int minutes = sessionMinutes(session);
      result.update(key, (int v) => v + minutes, ifAbsent: () => minutes);
    }
    return result;
  }

  /// 选择 / 恢复路线；拒绝时返回文案，且不改变 treks。
  TrekSelectionResult selectOrResumeRoute({
    required List<Trek> treks,
    required String routeId,
    required bool isPro,
    required DateTime now,
    bool iapEnabled = kIapEnabled,
  }) {
    final Trek? existing = _firstWhereOrNull(
      treks,
      (Trek t) =>
          t.routeId == routeId &&
          (t.status == TrekStatus.paused || t.status == TrekStatus.active),
    );
    final Trek? currentActive = _firstWhereOrNull(
      treks,
      (Trek t) => t.status == TrekStatus.active,
    );

    // 明确免费策略（ADR-0011）下取消免费版 3 条搁置上限。
    if (iapEnabled &&
        !isPro &&
        currentActive != null &&
        currentActive.routeId != routeId &&
        existing == null &&
        pausedCount(treks) >= 3) {
      return TrekSelectionResult(
        ok: false,
        treks: treks,
        pausedLimitReached: true,
      );
    }

    final String nowIso = now.toUtc().toIso8601String();
    bool foundTarget = false;
    final List<Trek> updated = <Trek>[];
    for (final Trek trek in treks) {
      if (trek.routeId == routeId &&
          (trek.status == TrekStatus.paused ||
              trek.status == TrekStatus.active)) {
        foundTarget = true;
        updated.add(
          trek.copyWith(status: TrekStatus.active, updatedAt: nowIso),
        );
      } else if (trek.status == TrekStatus.active && trek.routeId != routeId) {
        updated.add(
          trek.copyWith(status: TrekStatus.paused, updatedAt: nowIso),
        );
      } else {
        updated.add(trek);
      }
    }

    if (!foundTarget) {
      updated.insert(
        0,
        Trek(
          id: 'trek-${now.millisecondsSinceEpoch}',
          routeId: routeId,
          status: TrekStatus.active,
          walkedMeters: 0,
          focusSecondsTotal: 0,
          distractionCount: 0,
          abandonCount: 0,
          startedAt: nowIso,
          updatedAt: nowIso,
          hitMilestoneIndices: const <int>[0],
        ),
      );
    }
    return TrekSelectionResult(ok: true, treks: updated);
  }

  /// 重走已完成路线：现有 active 置 paused，新建 0 里程 trek。
  List<Trek> restartCompletedRoute({
    required List<Trek> treks,
    required String routeId,
    required DateTime now,
  }) {
    final String nowIso = now.toUtc().toIso8601String();
    final List<Trek> updated = treks
        .map(
          (Trek t) => t.status == TrekStatus.active
              ? t.copyWith(status: TrekStatus.paused, updatedAt: nowIso)
              : t,
        )
        .toList();
    updated.insert(
      0,
      Trek(
        id: 'trek-${now.millisecondsSinceEpoch}',
        routeId: routeId,
        status: TrekStatus.active,
        walkedMeters: 0,
        focusSecondsTotal: 0,
        distractionCount: 0,
        abandonCount: 0,
        startedAt: nowIso,
        updatedAt: nowIso,
        hitMilestoneIndices: const <int>[0],
      ),
    );
    return updated;
  }

  Trek? _firstWhereOrNull(List<Trek> list, bool Function(Trek) test) {
    for (final Trek item in list) {
      if (test(item)) return item;
    }
    return null;
  }
}
