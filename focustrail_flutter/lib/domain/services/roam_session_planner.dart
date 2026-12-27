import 'dart:convert';

import '../models/departure_config.dart';
import '../models/roam_graph.dart';
import '../models/roam_place.dart';
import '../models/roam_session.dart';
import '../models/roam_session_spec.dart';
import '../models/route.dart';
import '../support/roam_policy.dart';
import 'roam_route_resolver.dart';
import 'roam_walk_generator.dart';

/// 把「地点 + 紧凑图 + 出发配置 + 种子」规划成一次漫游会话规格。
///
/// 目标里程 = 计划分钟 × 100 m/min × 1.2；路线由 [RoamWalkGenerator] 现场生成，
/// 再经 [RoamRouteResolver] 合成现有 `Route` 供覆盖层/结算/手账复用。
class RoamSessionPlanner {
  const RoamSessionPlanner({this.generator = const RoamWalkGenerator()});

  final RoamWalkGenerator generator;

  RoamSessionSpec plan({
    required RoamPlace place,
    required RoamGraph graph,
    required DepartureConfig config,
    required String seed,
  }) {
    final double targetMeters = roamTargetMeters(
      mode: config.timerMode,
      durationMinutes: config.durationMinutes,
      pomoPeriod: config.pomodoroFocusMinutes,
    );
    final RoamRoute roamRoute = generator.generate(
      place: place,
      graph: graph,
      seed: seed,
      targetM: targetMeters,
    );
    final Route route = RoamRouteResolver.buildRoute(
      place: place,
      route: roamRoute,
    );
    return RoamSessionSpec(
      place: place,
      roamRoute: roamRoute,
      route: route,
      config: config,
      targetMeters: targetMeters,
      routeSnapshotJson: jsonEncode(roamRoute.toJson()),
    );
  }
}
