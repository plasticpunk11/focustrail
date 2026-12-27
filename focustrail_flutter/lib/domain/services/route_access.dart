import '../models/enums.dart';
import '../models/route.dart';
import '../models/trek.dart';
import '../support/billing_policy.dart';
import 'roam_route_resolver.dart';
import 'trek_progress_engine.dart';

/// 路线可访问性与 trek 查询（多处 UI 共用，避免各自复制 Web 语义）。
abstract final class RouteAccess {
  static const TrekProgressEngine _engine = TrekProgressEngine();

  static bool isUnlocked({
    required Route route,
    required bool isPro,
    required Set<String> unlockedRouteIds,
    bool iapEnabled = kIapEnabled,
  }) => _engine.isRouteUnlocked(
    priceType: route.priceType,
    isPro: isPro,
    unlockedRouteIds: unlockedRouteIds,
    routeId: route.id,
    iapEnabled: iapEnabled,
  );

  /// 详情页使用的既有 trek：优先未完成（active/paused），其次已完成。
  static Trek? existingTrek(List<Trek> treks, String routeId) {
    for (final Trek trek in treks) {
      if (trek.routeId == routeId && trek.status != TrekStatus.finished) {
        return trek;
      }
    }
    for (final Trek trek in treks) {
      if (trek.routeId == routeId && trek.status == TrekStatus.finished) {
        return trek;
      }
    }
    return null;
  }

  /// 官方路线完成集合：漫游合成路线（`roam:` 前缀）不计入完成路线数。
  static Set<String> completedRouteIds(List<Trek> treks) => treks
      .where(
        (Trek trek) =>
            trek.status == TrekStatus.finished &&
            !RoamRouteResolver.isRoamRouteId(trek.routeId),
      )
      .map((Trek trek) => trek.routeId)
      .toSet();
}
