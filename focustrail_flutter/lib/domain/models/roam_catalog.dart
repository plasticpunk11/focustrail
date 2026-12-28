import 'dart:math' as math;

import '../support/roam_policy.dart';
import 'roam_encounter.dart';
import 'roam_graph.dart';
import 'roam_place.dart';
import 'roam_session.dart';
import 'route.dart';

/// 漫游数据校验失败（fail-fast）。
class RoamCatalogValidationException implements Exception {
  const RoamCatalogValidationException(this.errors);

  final List<String> errors;

  @override
  String toString() =>
      // i18n-ignore: 内部异常消息
      '漫游数据校验失败:\n${errors.map((String e) => ' - $e').join('\n')}';
}

/// 启动加载一次的只读漫游目录：策展地点 + 每个地点的紧凑步行图。
class RoamCatalog {
  const RoamCatalog({required this.places, required this.graphs});

  final List<RoamPlace> places;
  final Map<String, RoamGraph> graphs;

  RoamPlace? placeById(String id) {
    for (final RoamPlace place in places) {
      if (place.id == id) return place;
    }
    return null;
  }

  RoamGraph? graphFor(String placeId) => graphs[placeId];

  /// 结构性校验；返回全部错误（空表示通过）。
  List<String> validate() {
    final List<String> errors = <String>[];
    if (places.isEmpty) {
      errors.add('places 为空'); // i18n-ignore: 内部异常消息
    }
    final Set<String> placeIds = <String>{};
    for (final RoamPlace place in places) {
      if (!placeIds.add(place.id)) {
        errors.add('漫游地点 id 重复: ${place.id}'); // i18n-ignore: 内部异常消息
      }
      _validatePlace(place, errors);
      final RoamGraph? graph = graphs[place.id];
      if (graph == null) {
        errors.add('${place.id} 缺少紧凑图'); // i18n-ignore: 内部异常消息
        continue;
      }
      _validateGraph(place, graph, errors);
    }
    for (final String placeId in graphs.keys) {
      if (!placeIds.contains(placeId)) {
        errors.add('紧凑图指向未知地点: $placeId'); // i18n-ignore: 内部异常消息
      }
    }
    return errors;
  }

  void validateOrThrow() {
    final List<String> errors = validate();
    if (errors.isNotEmpty) throw RoamCatalogValidationException(errors);
  }

  void _validatePlace(RoamPlace place, List<String> errors) {
    if (place.name.isEmpty ||
        place.englishName.isEmpty ||
        place.region.isEmpty ||
        place.blurb.isEmpty ||
        place.bestTime.isEmpty) {
      errors.add('${place.id} 缺少策展文案'); // i18n-ignore: 内部异常消息
    }
    if (place.tags.isEmpty) {
      errors.add('${place.id} 缺少标签'); // i18n-ignore: 内部异常消息
    }
    if (!_validLat(place.centerLat) || !_validLng(place.centerLng)) {
      errors.add('${place.id} 中心坐标越界'); // i18n-ignore: 内部异常消息
    }
    if (place.radiusM <= 0) {
      errors.add('${place.id} 半径必须大于 0'); // i18n-ignore: 内部异常消息
    }
    if (!_validLat(place.south) ||
        !_validLat(place.north) ||
        !_validLng(place.west) ||
        !_validLng(place.east) ||
        place.south >= place.north ||
        place.west >= place.east) {
      errors.add('${place.id} bbox 非法'); // i18n-ignore: 内部异常消息
    } else if (!place.contains(place.centerLat, place.centerLng)) {
      errors.add('${place.id} 中心不在 bbox 内'); // i18n-ignore: 内部异常消息
    }
    if (!place.graphAsset.startsWith('assets/data/roam/graphs/')) {
      errors.add(
        // i18n-ignore: 内部异常消息
        '${place.id} graphAsset 路径非法: ${place.graphAsset}',
      );
    }
    if (place.startAnchors.length < 2) {
      errors.add('${place.id} 至少需要 2 个起点锚点'); // i18n-ignore: 内部异常消息
    }
    final Set<String> anchorIds = <String>{};
    for (final RoamStartAnchor anchor in place.startAnchors) {
      if (!anchorIds.add(anchor.id)) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} 起点锚点 id 重复: ${anchor.id}',
        );
      }
      if (!_validLat(anchor.lat) || !_validLng(anchor.lng)) {
        errors.add('${place.id} 起点锚点坐标越界: ${anchor.id}'); // i18n-ignore: 内部异常消息
      } else if (!place.contains(anchor.lat, anchor.lng)) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} 起点锚点不在 bbox 内: ${anchor.id}',
        );
      }
      if (anchor.nodeId == null || anchor.nodeId!.isEmpty) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} 起点锚点缺少 nodeId: ${anchor.id}',
        );
      }
    }
    for (final RoamRouteSeed route in place.curatedRoutes) {
      _validateCuratedRoute(place, route, errors);
    }
  }

  void _validateCuratedRoute(
    RoamPlace place,
    RoamRouteSeed route,
    List<String> errors,
  ) {
    if (route.id.isEmpty || route.name.isEmpty || route.seed.isEmpty) {
      errors.add('${place.id} 精选路线缺少标识'); // i18n-ignore: 内部异常消息
    }
    if (route.coordinates.length < 2) {
      errors.add('${place.id} 精选路线 ${route.id} 坐标不足'); // i18n-ignore: 内部异常消息
    }
    if (route.distanceM <= 0 || route.targetM <= 0) {
      errors.add('${place.id} 精选路线 ${route.id} 里程非法'); // i18n-ignore: 内部异常消息
    }
    double lastAtM = -1;
    for (final RoamEncounterSeed encounter in route.encounters) {
      if (encounter.atM <= lastAtM) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} 精选路线 ${route.id} encounter atM 未严格递增',
        );
      }
      if (encounter.atM < 0 || encounter.atM > route.distanceM) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} 精选路线 ${route.id} encounter atM 越界',
        );
      }
      if (encounter.offsetM > kRoamMaxPoiDistanceM + 1e-6) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} 精选路线 ${route.id} encounter 距轨迹超过 50m',
        );
      }
      lastAtM = encounter.atM;
    }
  }

  void _validateGraph(RoamPlace place, RoamGraph graph, List<String> errors) {
    if (graph.placeId != place.id) {
      errors.add(
        // i18n-ignore: 内部异常消息
        '${place.id} 紧凑图 placeId 不匹配: ${graph.placeId}',
      );
    }
    if (place.graphVersion != null &&
        graph.graphVersion != place.graphVersion) {
      errors.add(
        // i18n-ignore: 内部异常消息
        '${place.id} 紧凑图 graphVersion 不匹配: ${graph.graphVersion}',
      );
    }
    if (graph.nodes.isEmpty) {
      errors.add('${place.id} 紧凑图没有节点'); // i18n-ignore: 内部异常消息
    }
    if (graph.edges.isEmpty) {
      errors.add('${place.id} 紧凑图没有边'); // i18n-ignore: 内部异常消息
    }
    if (graph.pois.isEmpty) {
      errors.add('${place.id} 紧凑图没有 POI'); // i18n-ignore: 内部异常消息
    }

    final Map<String, RoamNode> nodeById = <String, RoamNode>{};
    for (final RoamNode node in graph.nodes) {
      if (nodeById.containsKey(node.id)) {
        errors.add('${place.id} 节点 id 重复: ${node.id}'); // i18n-ignore: 内部异常消息
      }
      nodeById[node.id] = node;
      if (!_validLat(node.lat) || !_validLng(node.lng)) {
        errors.add('${place.id} 节点坐标越界: ${node.id}'); // i18n-ignore: 内部异常消息
      } else if (!place.contains(node.lat, node.lng)) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} 节点不在 bbox 内: ${node.id}',
        );
      }
    }

    final Map<String, RoamPoi> poiById = <String, RoamPoi>{};
    for (final RoamPoi poi in graph.pois) {
      if (poiById.containsKey(poi.id)) {
        errors.add('${place.id} POI id 重复: ${poi.id}'); // i18n-ignore: 内部异常消息
      }
      poiById[poi.id] = poi;
      if (poi.name.isEmpty || poi.shortLineKey.isEmpty) {
        errors.add('${place.id} POI 缺少名称或模板: ${poi.id}'); // i18n-ignore: 内部异常消息
      }
      if (!_validLat(poi.lat) || !_validLng(poi.lng)) {
        errors.add('${place.id} POI 坐标越界: ${poi.id}'); // i18n-ignore: 内部异常消息
      } else if (!place.contains(poi.lat, poi.lng)) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} POI 不在 bbox 内: ${poi.id}',
        );
      }
    }

    final Set<String> edgeIds = <String>{};
    final Set<String> referencedPoiIds = <String>{};
    final Map<String, List<String>> adjacency = <String, List<String>>{};
    for (final RoamEdge edge in graph.edges) {
      if (!edgeIds.add(edge.id)) {
        errors.add('${place.id} 边 id 重复: ${edge.id}'); // i18n-ignore: 内部异常消息
      }
      final RoamNode? from = nodeById[edge.fromNodeId];
      final RoamNode? to = nodeById[edge.toNodeId];
      if (from == null || to == null) {
        errors.add('${place.id} 边端点不存在: ${edge.id}'); // i18n-ignore: 内部异常消息
      }
      if (edge.geometry.length < 2) {
        errors.add('${place.id} 边几何不足 2 点: ${edge.id}'); // i18n-ignore: 内部异常消息
      } else {
        if (from != null && !_samePoint(edge.geometry.first, from)) {
          errors.add(
            // i18n-ignore: 内部异常消息
            '${place.id} 边起点与节点不连续: ${edge.id}',
          );
        }
        if (to != null && !_samePoint(edge.geometry.last, to)) {
          errors.add(
            // i18n-ignore: 内部异常消息
            '${place.id} 边终点与节点不连续: ${edge.id}',
          );
        }
        for (final LatLngPoint point in edge.geometry) {
          if (!_validLat(point.lat) || !_validLng(point.lng)) {
            errors.add(
              // i18n-ignore: 内部异常消息
              '${place.id} 边几何坐标越界: ${edge.id}',
            );
            break;
          }
        }
      }
      if (edge.lengthM <= 0) {
        errors.add('${place.id} 边长度必须大于 0: ${edge.id}'); // i18n-ignore: 内部异常消息
      }
      if (edge.roadClass.isEmpty) {
        errors.add('${place.id} 边缺少道路等级: ${edge.id}'); // i18n-ignore: 内部异常消息
      }
      for (final String poiId in edge.poiIds) {
        final RoamPoi? poi = poiById[poiId];
        if (poi == null) {
          errors.add(
            // i18n-ignore: 内部异常消息
            '${place.id} 边 ${edge.id} 引用未知 POI: $poiId',
          );
          continue;
        }
        referencedPoiIds.add(poiId);
        if (edge.geometry.length >= 2 &&
            _distanceToPolylineMeters(poi.lat, poi.lng, edge.geometry) >
                kRoamMaxPoiDistanceM + 1e-6) {
          errors.add(
            // i18n-ignore: 内部异常消息
            '${place.id} POI $poiId 距边 ${edge.id} 超过 50m',
          );
        }
      }
      adjacency
          .putIfAbsent(edge.fromNodeId, () => <String>[])
          .add(edge.toNodeId);
      adjacency
          .putIfAbsent(edge.toNodeId, () => <String>[])
          .add(edge.fromNodeId);
    }

    for (final RoamPoi poi in graph.pois) {
      if (!referencedPoiIds.contains(poi.id)) {
        errors.add('${place.id} POI 未吸附到任何边: ${poi.id}'); // i18n-ignore: 内部异常消息
      }
    }

    for (final String nodeId in graph.startNodeIds) {
      if (!nodeById.containsKey(nodeId)) {
        errors.add('${place.id} 图起点节点不存在: $nodeId'); // i18n-ignore: 内部异常消息
      }
    }
    for (final RoamStartAnchor anchor in place.startAnchors) {
      final String? nodeId = anchor.nodeId;
      if (nodeId == null) continue;
      if (!nodeById.containsKey(nodeId)) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} 起点锚点 ${anchor.id} 指向未知节点: $nodeId',
        );
      } else if (!graph.startNodeIds.contains(nodeId)) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} 起点锚点 ${anchor.id} 不在图起点列表: $nodeId',
        );
      }
    }

    if (nodeById.isNotEmpty && graph.edges.isNotEmpty) {
      final String start = graph.startNodeIds.isNotEmpty
          ? graph.startNodeIds.first
          : nodeById.keys.first;
      final Set<String> visited = <String>{start};
      final List<String> queue = <String>[start];
      while (queue.isNotEmpty) {
        final String current = queue.removeLast();
        for (final String next in adjacency[current] ?? const <String>[]) {
          if (visited.add(next)) queue.add(next);
        }
      }
      if (visited.length != nodeById.length) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '${place.id} 紧凑图不连通（${visited.length}/${nodeById.length}）',
        );
      }
    }
  }

  static bool _validLat(double value) => value >= -90 && value <= 90;
  static bool _validLng(double value) => value >= -180 && value <= 180;

  static bool _samePoint(LatLngPoint point, RoamNode node) =>
      (point.lat - node.lat).abs() < 1e-5 &&
      (point.lng - node.lng).abs() < 1e-5;

  static double _distanceToPolylineMeters(
    double lat,
    double lng,
    List<LatLngPoint> geometry,
  ) {
    final double kx = math.cos(lat * math.pi / 180) * 111320;
    const double ky = 110540;
    double best = double.infinity;
    for (int i = 0; i < geometry.length - 1; i += 1) {
      final LatLngPoint a = geometry[i];
      final LatLngPoint b = geometry[i + 1];
      final double ax = (a.lng - lng) * kx;
      final double ay = (a.lat - lat) * ky;
      final double bx = (b.lng - lng) * kx;
      final double by = (b.lat - lat) * ky;
      final double dx = bx - ax;
      final double dy = by - ay;
      final double len2 = dx * dx + dy * dy;
      final double t = len2 == 0 ? 0 : ((-ax * dx) + (-ay * dy)) / len2;
      final double clamped = t.clamp(0.0, 1.0);
      final double cx = ax + clamped * dx;
      final double cy = ay + clamped * dy;
      final double distance = math.sqrt(cx * cx + cy * cy);
      if (distance < best) best = distance;
    }
    return best;
  }
}
