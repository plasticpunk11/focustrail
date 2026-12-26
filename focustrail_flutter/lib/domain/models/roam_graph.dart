import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';
import 'route.dart';

/// 漫游 POI 类别（wire 值与烘焙产物 `cat` 一致）。
enum RoamPoiCategory implements WireEnum {
  cafe('cafe'),
  bakery('bakery'),
  bookshop('bookshop'),
  sight('sight'),
  heritage('heritage'),
  museum('museum'),
  park('park'),
  food('food'),
  bar('bar'),
  sweets('sweets'),
  shop('shop'),
  culture('culture');

  const RoamPoiCategory(this.wire);

  @override
  final String wire;

  static RoamPoiCategory fromWire(String value) {
    for (final RoamPoiCategory category in values) {
      if (category.wire == value) return category;
    }
    throw FormatException('未知漫游 POI 类别: $value'); // i18n-ignore: 内部异常消息
  }

  static RoamPoiCategory? fromWireOrNull(String? value) {
    if (value == null) return null;
    for (final RoamPoiCategory category in values) {
      if (category.wire == value) return category;
    }
    return null;
  }

  /// 类别级 ARB 模板 key（`roamShortCafe` 等）。
  String get shortLineKey =>
      'roamShort${wire[0].toUpperCase()}${wire.substring(1)}';
}

class RoamNode {
  const RoamNode({required this.id, required this.lat, required this.lng});

  final String id;
  final double lat;
  final double lng;

  @override
  bool operator ==(Object other) =>
      other is RoamNode &&
      other.id == id &&
      other.lat == lat &&
      other.lng == lng;

  @override
  int get hashCode => deepHash(<Object?>[id, lat, lng]);
}

class RoamPoi {
  const RoamPoi({
    required this.id,
    required this.name,
    this.nameEn,
    required this.category,
    required this.lat,
    required this.lng,
    required this.shortLineKey,
  });

  factory RoamPoi.fromJson(Map<String, dynamic> json) {
    final RoamPoiCategory category = RoamPoiCategory.fromWire(
      jsonString(json['cat'], 'roamPoi.cat'),
    );
    final String? nameEn = jsonStringOrNull(json['nameEn'], 'roamPoi.nameEn');
    return RoamPoi(
      id: jsonString(json['id'], 'roamPoi.id'),
      name: jsonString(json['name'], 'roamPoi.name'),
      nameEn: nameEn,
      category: category,
      lat: jsonDouble(json['lat'], 'roamPoi.lat'),
      lng: jsonDouble(json['lng'], 'roamPoi.lng'),
      shortLineKey:
          jsonStringOrNull(json['line'], 'roamPoi.line') ??
          category.shortLineKey,
    );
  }

  final String id;
  final String name;
  final String? nameEn;
  final RoamPoiCategory category;
  final double lat;
  final double lng;
  final String shortLineKey;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    if (nameEn != null && nameEn != name) 'nameEn': nameEn,
    'cat': category.wire,
    'lat': lat,
    'lng': lng,
    'line': shortLineKey,
  };

  @override
  bool operator ==(Object other) =>
      other is RoamPoi &&
      other.id == id &&
      other.name == name &&
      other.nameEn == nameEn &&
      other.category == category &&
      other.lat == lat &&
      other.lng == lng &&
      other.shortLineKey == shortLineKey;

  @override
  int get hashCode =>
      deepHash(<Object?>[id, name, nameEn, category, lat, lng, shortLineKey]);
}

class RoamEdge {
  const RoamEdge({
    required this.id,
    required this.fromNodeId,
    required this.toNodeId,
    required this.geometry,
    required this.lengthM,
    required this.roadClass,
    this.streetName,
    this.poiIds = const <String>[],
    required this.scenicWeight,
    required this.isDeadEnd,
    this.isBridge = false,
  });

  factory RoamEdge.fromJson(Map<String, dynamic> json) {
    final int from = jsonInt(json['from'], 'roamEdge.from');
    final int to = jsonInt(json['to'], 'roamEdge.to');
    final String encoded = jsonString(json['geom'], 'roamEdge.geom');
    final List<String> poiIds =
        jsonListOrNull(json['pois'], 'roamEdge.pois')
            ?.map((Object? e) => jsonString(e, 'roamEdge.pois[]'))
            .toList(growable: false) ??
        const <String>[];
    return RoamEdge(
      id: jsonString(json['id'], 'roamEdge.id'),
      fromNodeId: 'n$from',
      toNodeId: 'n$to',
      geometry: decodeRoamPolyline(encoded),
      lengthM: jsonDouble(json['len'], 'roamEdge.len'),
      roadClass: jsonString(json['road'], 'roamEdge.road'),
      streetName: jsonStringOrNull(json['name'], 'roamEdge.name'),
      poiIds: poiIds,
      scenicWeight: jsonDouble(json['scenic'], 'roamEdge.scenic'),
      isDeadEnd: json['dead'] == true,
      isBridge: json['bridge'] == true,
    );
  }

  final String id;
  final String fromNodeId;
  final String toNodeId;
  final List<LatLngPoint> geometry;
  final double lengthM;
  final String roadClass;
  final String? streetName;
  final List<String> poiIds;
  final double scenicWeight;
  final bool isDeadEnd;
  final bool isBridge;

  String otherNodeId(String nodeId) =>
      nodeId == fromNodeId ? toNodeId : fromNodeId;

  List<LatLngPoint> geometryFrom(String nodeId) {
    if (nodeId == fromNodeId) return geometry;
    return geometry.reversed.toList(growable: false);
  }

  @override
  bool operator ==(Object other) =>
      other is RoamEdge &&
      other.id == id &&
      other.fromNodeId == fromNodeId &&
      other.toNodeId == toNodeId &&
      deepListEquals(other.geometry, geometry) &&
      other.lengthM == lengthM &&
      other.roadClass == roadClass &&
      other.streetName == streetName &&
      deepListEquals(other.poiIds, poiIds) &&
      other.scenicWeight == scenicWeight &&
      other.isDeadEnd == isDeadEnd &&
      other.isBridge == isBridge;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    fromNodeId,
    toNodeId,
    geometry,
    lengthM,
    roadClass,
    streetName,
    poiIds,
    scenicWeight,
    isDeadEnd,
    isBridge,
  ]);
}

class RoamGraph {
  const RoamGraph({
    required this.placeId,
    required this.graphVersion,
    required this.nodes,
    required this.edges,
    required this.pois,
    required this.startNodeIds,
  });

  factory RoamGraph.fromJson(Map<String, dynamic> json) {
    final List<Object?> rawNodes = jsonList(json['nodes'], 'roamGraph.nodes');
    final List<RoamNode> nodes = <RoamNode>[];
    for (int i = 0; i < rawNodes.length; i += 1) {
      final List<Object?> pair = jsonList(rawNodes[i], 'roamGraph.nodes[$i]');
      if (pair.length != 2) {
        throw FormatException(
          'roamGraph.nodes[$i] 应为 [lat, lng]', // i18n-ignore: 内部异常消息
        );
      }
      nodes.add(
        RoamNode(
          id: 'n$i',
          lat: jsonDouble(pair[0], 'roamGraph.nodes[$i][0]'),
          lng: jsonDouble(pair[1], 'roamGraph.nodes[$i][1]'),
        ),
      );
    }
    final List<RoamEdge> edges = jsonList(json['edges'], 'roamGraph.edges')
        .map((Object? e) => RoamEdge.fromJson(jsonMap(e, 'roamGraph.edges[]')))
        .toList(growable: false);
    final List<RoamPoi> pois =
        jsonListOrNull(json['pois'], 'roamGraph.pois')
            ?.map(
              (Object? e) => RoamPoi.fromJson(jsonMap(e, 'roamGraph.pois[]')),
            )
            .toList(growable: false) ??
        const <RoamPoi>[];
    final List<String> startNodeIds =
        jsonListOrNull(json['startNodeIds'], 'roamGraph.startNodeIds')
            ?.map((Object? e) => 'n${jsonInt(e, 'roamGraph.startNodeIds[]')}')
            .toList(growable: false) ??
        const <String>[];
    return RoamGraph(
      placeId: jsonString(json['placeId'], 'roamGraph.placeId'),
      graphVersion: jsonString(json['graphVersion'], 'roamGraph.graphVersion'),
      nodes: nodes,
      edges: edges,
      pois: pois,
      startNodeIds: startNodeIds,
    );
  }

  final String placeId;
  final String graphVersion;
  final List<RoamNode> nodes;
  final List<RoamEdge> edges;
  final List<RoamPoi> pois;
  final List<String> startNodeIds;

  Map<String, RoamNode> get nodeById => <String, RoamNode>{
    for (final RoamNode node in nodes) node.id: node,
  };

  Map<String, RoamEdge> get edgeById => <String, RoamEdge>{
    for (final RoamEdge edge in edges) edge.id: edge,
  };

  Map<String, RoamPoi> get poiById => <String, RoamPoi>{
    for (final RoamPoi poi in pois) poi.id: poi,
  };

  @override
  bool operator ==(Object other) =>
      other is RoamGraph &&
      other.placeId == placeId &&
      other.graphVersion == graphVersion &&
      deepListEquals(other.nodes, nodes) &&
      deepListEquals(other.edges, edges) &&
      deepListEquals(other.pois, pois) &&
      deepListEquals(other.startNodeIds, startNodeIds);

  @override
  int get hashCode => deepHash(<Object?>[
    placeId,
    graphVersion,
    nodes,
    edges,
    pois,
    startNodeIds,
  ]);
}

/// 解码烘焙产物中的 1e6 精度 polyline（与 `tools/roam_geo.mjs` 对齐）。
List<LatLngPoint> decodeRoamPolyline(String encoded, {double factor = 1e6}) {
  final List<LatLngPoint> points = <LatLngPoint>[];
  int index = 0;
  int lat = 0;
  int lng = 0;
  int readValue() {
    int shift = 0;
    int result = 0;
    int byte;
    do {
      if (index >= encoded.length) {
        throw const FormatException('roam polyline 截断'); // i18n-ignore: 内部异常消息
      }
      byte = encoded.codeUnitAt(index) - 63;
      index += 1;
      result |= (byte & 0x1f) << shift;
      shift += 5;
    } while (byte >= 0x20);
    return (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
  }

  while (index < encoded.length) {
    lat += readValue();
    lng += readValue();
    points.add(LatLngPoint(lat: lat / factor, lng: lng / factor, ele: 0));
  }
  return List<LatLngPoint>.unmodifiable(points);
}
