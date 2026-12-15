import 'dart:math' as math;

import '../../../../domain/models/app_state_data.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/trek.dart';
import '../../../../domain/services/route_access.dart';
import '../route_cover_credit.dart';

/// 路线详情页的派生展示数据：解锁态、当前进度与封面署名。
class RouteDetailData {
  const RouteDetailData({
    required this.unlocked,
    required this.existingTrek,
    required this.isCompleted,
    required this.walkedMeters,
    required this.progressPct,
    required this.credit,
    required this.maxEle,
    required this.expandedHeight,
  });

  factory RouteDetailData.from({
    required Route route,
    required List<Trek> treks,
    required AppStateData? appState,
    required Set<String> unlockedIds,
    required double topInset,
    required double heroHeight,
  }) {
    final bool unlocked = RouteAccess.isUnlocked(
      route: route,
      isPro: appState?.isPro ?? false,
      unlockedRouteIds: unlockedIds,
    );
    final Trek? existingTrek = RouteAccess.existingTrek(treks, route.id);
    final double walkedMeters = existingTrek?.walkedMeters ?? 0;
    // totalMeters 为 0 时 NaN.clamp 仍是 NaN，会渲染成 "NaN%"（A3-explore-02）。
    final double progressPct = route.totalMeters <= 0
        ? 0
        : (walkedMeters / route.totalMeters * 100).clamp(0.0, 100.0);
    final double maxEle = route.coordinates.isEmpty
        ? 0
        : route.coordinates.map((LatLngPoint p) => p.ele).reduce(math.max);
    return RouteDetailData(
      unlocked: unlocked,
      existingTrek: existingTrek,
      isCompleted: existingTrek?.status == TrekStatus.finished,
      walkedMeters: walkedMeters,
      progressPct: progressPct,
      credit: routeCoverCredits[route.id],
      maxEle: maxEle,
      expandedHeight: heroHeight + topInset,
    );
  }

  final bool unlocked;
  final Trek? existingTrek;
  final bool isCompleted;
  final double walkedMeters;
  final double progressPct;
  final RouteCoverCredit? credit;
  final double maxEle;
  final double expandedHeight;
}
