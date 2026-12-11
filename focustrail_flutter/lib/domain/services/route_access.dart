import '../domain/models/enums.dart';
import '../domain/models/route.dart';
import '../domain/models/trek.dart';
import '../domain/services/trek_progress_engine.dart';

/// 路线可访问性与 trek 查询（多处 UI 共用，避免各自复制 Web 语义）。
abstract final class RouteAccess {
  static const TrekProgressEngine _engine = TrekProgressEngine();

  static bool isUnlocked({
    required Route route,
    required bool isPro,
    required Set<String> unlockedRouteIds,
  }) => _engine.isRouteUnlocked(
    priceType: route.priceType,
    isPro: isPro,
    unlockedRouteIds: unlockedRouteIds,
    routeId: route.id,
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

  static Set<String> completedRouteIds(List<Trek> treks) => treks
      .where((Trek trek) => trek.status == TrekStatus.finished)
      .map((Trek trek) => trek.routeId)
      .toSet();
}
