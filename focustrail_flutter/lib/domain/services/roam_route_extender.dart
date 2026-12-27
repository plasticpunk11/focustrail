import '../models/roam_encounter.dart';
import '../models/roam_graph.dart';
import '../models/roam_place.dart';
import '../models/roam_session.dart';
import '../models/route.dart';
import 'roam_walk_generator.dart';

/// 走超预生成路线时从当前节点继续延伸（不折返、不自动结算）。
///
/// 延伸段用派生种子（`<seed>:ext:<已走边数>`）保证同输入可复现；已走边降权、
/// 禁止立即回头（死路除外）；延伸后重新规划 encounter（前缀与旧路线一致，
/// 新 encounter 的 `atM` 落在旧里程之后）。
class RoamRouteExtender {
  const RoamRouteExtender({this.generator = const RoamWalkGenerator()});

  final RoamWalkGenerator generator;

  RoamRoute? extend({
    required RoamPlace place,
    required RoamGraph graph,
    required RoamRoute route,
    required double additionalMeters,
  }) {
    if (additionalMeters <= 0 || route.nodeIds.isEmpty) return null;
    final String lastNode = route.nodeIds.last;
    if (!graph.nodeById.containsKey(lastNode)) return null;
    final RoamRoute extension;
    try {
      extension = generator.generate(
        place: place,
        graph: graph,
        seed: '${route.seed}:ext:${route.edgeIds.length}',
        targetM: additionalMeters,
        currentNodeId: lastNode,
        previousEdgeId: route.edgeIds.isEmpty ? null : route.edgeIds.last,
        visitedEdgeIds: route.edgeIds.toSet(),
      );
    } on Object {
      return null;
    }
    if (extension.edgeIds.isEmpty) return null;

    final List<LatLngPoint> coordinates = <LatLngPoint>[...route.coordinates];
    for (final LatLngPoint point in extension.coordinates) {
      if (coordinates.isNotEmpty) {
        final LatLngPoint last = coordinates.last;
        if ((last.lat - point.lat).abs() < 1e-9 &&
            (last.lng - point.lng).abs() < 1e-9) {
          continue;
        }
      }
      coordinates.add(point);
    }
    final List<String> edgeIds = <String>[
      ...route.edgeIds,
      ...extension.edgeIds,
    ];
    final List<String> nodeIds = <String>[
      ...route.nodeIds,
      ...extension.nodeIds.skip(1),
    ];
    final RoamRoute combined = route.copyWith(
      targetM: route.targetM + additionalMeters,
      coordinates: List<LatLngPoint>.unmodifiable(coordinates),
      distanceM: route.distanceM + extension.distanceM,
      edgeIds: List<String>.unmodifiable(edgeIds),
      nodeIds: List<String>.unmodifiable(nodeIds),
    );
    final List<RoamEncounterSeed> encounters = generator.encounterPlanner.plan(
      graph: graph,
      route: combined,
    );
    return combined.copyWith(encounters: encounters);
  }
}
