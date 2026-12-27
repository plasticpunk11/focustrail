import '../models/roam_encounter.dart';
import '../models/roam_graph.dart';
import '../models/roam_place.dart';
import '../models/roam_session.dart';
import '../models/route.dart';
import 'roam_encounter_engine.dart';
import 'roam_random.dart';

const Map<String, double> _roadClassWeight = <String, double>{
  'footway': 1.0,
  'pedestrian': 1.0,
  'living_street': 0.95,
  'path': 0.85,
  'residential': 0.8,
  'steps': 0.6,
  'service': 0.55,
  'unclassified': 0.7,
};

/// 紧凑图上的确定性带权随机游走（纯 Dart，可单测）。
class RoamWalkGenerator {
  const RoamWalkGenerator({
    this.encounterPlanner = const RoamEncounterPlanner(),
    this.maxSteps = 20000,
  });

  final RoamEncounterPlanner encounterPlanner;
  final int maxSteps;

  RoamRoute generate({
    required RoamPlace place,
    required RoamGraph graph,
    required String seed,
    required double targetM,
    String? startNodeId,
    String? currentNodeId,
    String? previousEdgeId,
    Set<String> visitedEdgeIds = const <String>{},
  }) {
    if (targetM <= 0) {
      throw ArgumentError.value(
        targetM,
        'targetM',
        'targetM 必须大于 0', // i18n-ignore: 内部异常消息
      );
    }
    final Map<String, RoamNode> nodeById = graph.nodeById;
    final Map<String, List<RoamEdge>> adjacency = <String, List<RoamEdge>>{};
    for (final RoamEdge edge in graph.edges) {
      adjacency.putIfAbsent(edge.fromNodeId, () => <RoamEdge>[]).add(edge);
      adjacency.putIfAbsent(edge.toNodeId, () => <RoamEdge>[]).add(edge);
    }

    final RoamRandom rng = RoamRandom(roamSeedFromString(seed));
    String start;
    if (currentNodeId != null) {
      if (!nodeById.containsKey(currentNodeId)) {
        throw ArgumentError.value(
          currentNodeId,
          'currentNodeId',
          '节点不在图中', // i18n-ignore: 内部异常消息
        );
      }
      start = currentNodeId;
    } else if (startNodeId != null) {
      if (!nodeById.containsKey(startNodeId)) {
        throw ArgumentError.value(
          startNodeId,
          'startNodeId',
          '节点不在图中', // i18n-ignore: 内部异常消息
        );
      }
      start = startNodeId;
    } else {
      final List<String> anchorNodes = place.startAnchorNodeIds
          .where(nodeById.containsKey)
          .toList(growable: false);
      final List<String> fallbackNodes = graph.startNodeIds
          .where(nodeById.containsKey)
          .toList(growable: false);
      final List<String> pool = anchorNodes.isNotEmpty
          ? anchorNodes
          : fallbackNodes;
      if (pool.isEmpty) {
        throw StateError('漫游图没有可用起点'); // i18n-ignore: 内部异常消息
      }
      start = pool[rng.nextInt(pool.length)];
    }

    final Set<String> visited = <String>{...visitedEdgeIds};
    final List<LatLngPoint> coordinates = <LatLngPoint>[];
    final List<String> edgeIds = <String>[];
    final List<String> nodeIds = <String>[start];
    String current = start;
    String? lastEdgeId = previousEdgeId;
    double distanceM = 0;
    int steps = 0;

    while (distanceM < targetM && steps < maxSteps) {
      final List<RoamEdge> incident = adjacency[current] ?? const <RoamEdge>[];
      if (incident.isEmpty) break;
      final List<RoamEdge> forwardCandidates = incident
          .where((RoamEdge edge) => edge.id != lastEdgeId)
          .toList(growable: false);
      // 死路允许原路返回；有其它选择时禁止立即回头。
      final List<RoamEdge> pool = forwardCandidates.isNotEmpty
          ? forwardCandidates
          : (incident.length == 1 ? incident : const <RoamEdge>[]);
      if (pool.isEmpty) break;

      final List<double> weights = <double>[];
      double totalWeight = 0;
      for (final RoamEdge edge in pool) {
        double weight = _roadClassWeight[edge.roadClass] ?? 0.5;
        if (edge.isDeadEnd) weight *= 0.35;
        if (visited.contains(edge.id)) weight *= 0.15;
        weight *= 1.0 + edge.scenicWeight * 0.2;
        if (edge.poiIds.isNotEmpty) weight *= 1.15;
        weight *= 0.6 + rng.nextDouble() * 0.8;
        weights.add(weight);
        totalWeight += weight;
      }
      double target = rng.nextDouble() * totalWeight;
      int chosenIndex = pool.length - 1;
      for (int i = 0; i < pool.length; i += 1) {
        target -= weights[i];
        if (target <= 0) {
          chosenIndex = i;
          break;
        }
      }
      final RoamEdge chosen = pool[chosenIndex];
      final String nextNode = chosen.otherNodeId(current);
      final List<LatLngPoint> geometry = chosen.geometryFrom(current);
      for (final LatLngPoint point in geometry) {
        if (coordinates.isNotEmpty) {
          final LatLngPoint last = coordinates.last;
          if ((last.lat - point.lat).abs() < 1e-9 &&
              (last.lng - point.lng).abs() < 1e-9) {
            continue;
          }
        }
        coordinates.add(point);
      }
      distanceM += chosen.lengthM;
      edgeIds.add(chosen.id);
      nodeIds.add(nextNode);
      visited.add(chosen.id);
      lastEdgeId = chosen.id;
      current = nextNode;
      steps += 1;
    }

    if (coordinates.isEmpty || edgeIds.isEmpty) {
      throw StateError('漫游路线为空'); // i18n-ignore: 内部异常消息
    }

    final RoamRoute base = RoamRoute(
      id: 'roam:${place.id}:$seed',
      placeId: place.id,
      seed: seed,
      targetM: targetM,
      coordinates: List<LatLngPoint>.unmodifiable(coordinates),
      distanceM: distanceM,
      edgeIds: List<String>.unmodifiable(edgeIds),
      nodeIds: List<String>.unmodifiable(nodeIds),
      encounters: const <RoamEncounterSeed>[],
      graphVersion: graph.graphVersion,
      algorithmVersion: kRoamAlgorithmVersion,
    );
    final List<RoamEncounterSeed> encounters = encounterPlanner.plan(
      graph: graph,
      route: base,
    );
    return base.copyWith(encounters: encounters);
  }
}
