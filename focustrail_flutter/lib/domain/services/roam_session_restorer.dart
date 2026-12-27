import 'dart:convert';

import '../models/active_focus_snapshot.dart';
import '../models/roam_graph.dart';
import '../models/roam_place.dart';
import '../models/roam_session.dart';
import '../models/roam_session_spec.dart';
import '../models/route.dart';
import '../support/roam_policy.dart';
import 'roam_route_resolver.dart';
import 'roam_session_planner.dart';

/// 从快照恢复漫游会话规格（首页恢复入口 / 覆盖层重建共用）。
///
/// 优先使用快照里存下的 `routeSnapshotJson`（图/算法版本变化时仍能还原
/// 当时走过的路线坐标）；缺失时按 `routeId` 里的 seed 与当前紧凑图重新生成。
class RoamSessionRestorer {
  const RoamSessionRestorer({this.planner = const RoamSessionPlanner()});

  final RoamSessionPlanner planner;

  RoamSessionSpec? restore({
    required RoamPlace place,
    required RoamGraph? graph,
    required ActiveFocusSnapshot snapshot,
  }) {
    final RoamRouteRef? ref = RoamRouteResolver.parse(snapshot.routeId);
    if (ref == null || ref.placeId != place.id) return null;

    RoamRoute? route;
    final String? raw = snapshot.routeSnapshotJson;
    if (raw != null && raw.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final RoamRoute parsed = RoamRoute.fromJson(decoded);
          if (parsed.placeId == place.id &&
              parsed.seed == ref.seed &&
              parsed.coordinates.length >= 2) {
            route = parsed;
          }
        }
      } on Object {
        route = null;
      }
    }
    if (route == null) {
      if (graph == null) return null;
      final double targetMeters = roamTargetMeters(
        mode: snapshot.config.timerMode,
        durationMinutes: snapshot.config.durationMinutes,
        pomoPeriod: snapshot.config.pomodoroFocusMinutes,
      );
      try {
        route = planner.generator.generate(
          place: place,
          graph: graph,
          seed: ref.seed,
          targetM: targetMeters,
        );
      } on Object {
        return null;
      }
    }

    final Route synthetic = RoamRouteResolver.buildRoute(
      place: place,
      route: route,
    );
    final double targetMeters = roamTargetMeters(
      mode: snapshot.config.timerMode,
      durationMinutes: snapshot.config.durationMinutes,
      pomoPeriod: snapshot.config.pomodoroFocusMinutes,
    );
    return RoamSessionSpec(
      place: place,
      roamRoute: route,
      route: synthetic,
      config: snapshot.config,
      targetMeters: targetMeters,
      routeSnapshotJson: jsonEncode(route.toJson()),
    );
  }
}
