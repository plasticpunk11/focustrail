import 'departure_config.dart';
import 'roam_encounter.dart';
import 'roam_place.dart';
import 'roam_session.dart';
import 'route.dart';

/// 一次漫游会话的完整入参：地点 + 运行期生成的漫游路线 + 合成 Route + 出发配置。
///
/// M2 只负责把该规格经 `RoamSessionOverlay` 传入覆盖层入口；M3 的漫游专注页
/// 直接消费它（不再查 `catalog.routeById`）。
class RoamSessionSpec {
  const RoamSessionSpec({
    required this.place,
    required this.roamRoute,
    required this.route,
    required this.config,
    required this.targetMeters,
    required this.routeSnapshotJson,
  });

  final RoamPlace place;
  final RoamRoute roamRoute;

  /// `RoamRouteResolver.buildRoute` 合成的路线（`id = roam:<placeId>:<seed>`）。
  final Route route;
  final DepartureConfig config;
  final double targetMeters;
  final String routeSnapshotJson;

  String get routeId => route.id;
  String get placeId => place.id;
  String get seed => roamRoute.seed;
  List<RoamEncounterSeed> get encounters => roamRoute.encounters;
  double get distanceMeters => roamRoute.distanceM;
  String? get graphVersion => roamRoute.graphVersion;
  String? get algorithmVersion => roamRoute.algorithmVersion;
}
