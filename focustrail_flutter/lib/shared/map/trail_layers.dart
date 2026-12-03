import 'dart:math' as math;

import '../../core/utils/geo.dart';
import '../../domain/models/landmark.dart';
import '../../domain/models/milestone.dart';
import '../../domain/models/party.dart';
import '../../domain/models/route.dart';

/// 运行期创建的图层 / 数据源 id（附录 C.8：仅允许 `trail-*` / `hiker-*`）。
abstract final class TrailLayerIds {
  static const String routesSource = 'trail-routes';
  static const String routeBaseSource = 'trail-base';
  static const String remainingSource = 'trail-remaining';
  static const String walkedSource = 'trail-walked';
  static const String milestonesSource = 'trail-milestones';

  static const String routeCasing = 'trail-route-casing';
  static const String routeRemaining = 'trail-route-remaining';
  static const String routeProgress = 'trail-route-progress';
  static const String baseLine = 'trail-base-line';
  static const String remainingLine = 'trail-remaining-line';
  static const String walkedCasing = 'trail-walked-casing';
  static const String walkedLine = 'trail-walked-line';
  static const String milestoneDots = 'trail-milestone-dots';

  /// 点击命中路线时查询的图层。
  static const List<String> hitLayers = <String>[
    routeCasing,
    routeRemaining,
    routeProgress,
    baseLine,
    remainingLine,
    walkedLine,
  ];
}

/// 空 FeatureCollection（清空数据源用）。
Map<String, Object?> emptyFeatureCollection() => <String, Object?>{
  'type': 'FeatureCollection',
  'features': <Object?>[],
};

Map<String, Object?> _feature(
  String type,
  Object coordinates,
  Map<String, Object?> properties,
) => <String, Object?>{
  'type': 'Feature',
  'properties': properties,
  'geometry': <String, Object?>{'type': type, 'coordinates': coordinates},
};

List<double> _lngLat(LatLngPoint point) => <double>[point.lng, point.lat];

/// 探索 / 足迹模式：全部（或筛选后）路线。
Map<String, Object?> buildRoutesGeoJson({
  required List<Route> routes,
  required Set<String> completedRouteIds,
  String? selectedRouteId,
}) {
  final List<Object?> features = <Object?>[];
  for (final Route route in routes) {
    if (route.coordinates.length < 2) continue;
    features.add(
      _feature(
        'LineString',
        route.coordinates.map(_lngLat).toList(growable: false),
        <String, Object?>{
          'routeId': route.id,
          'name': route.name,
          'selected': route.id == selectedRouteId,
          'completed': completedRouteIds.contains(route.id),
        },
      ),
    );
  }
  return <String, Object?>{'type': 'FeatureCollection', 'features': features};
}

/// 单路线底图（未切分的整条轨迹，作为描边）。
Map<String, Object?> buildRouteBaseGeoJson(Route route) {
  if (route.coordinates.length < 2) return emptyFeatureCollection();
  return <String, Object?>{
    'type': 'FeatureCollection',
    'features': <Object?>[
      _feature(
        'LineString',
        route.coordinates.map(_lngLat).toList(growable: false),
        <String, Object?>{'routeId': route.id},
      ),
    ],
  };
}

/// 已走 / 未走分段的 FeatureCollection。
Map<String, Object?> buildSegmentGeoJson(List<List<double>> segment) {
  if (segment.length < 2) return emptyFeatureCollection();
  final List<List<double>> coordinates = segment
      .map((List<double> pair) => <double>[pair[1], pair[0]])
      .toList(growable: false);
  return <String, Object?>{
    'type': 'FeatureCollection',
    'features': <Object?>[
      _feature('LineString', coordinates, const <String, Object?>{}),
    ],
  };
}

/// 里程碑点（仅渲染圆点；名称通过点击提示展示，避免 CJK 字形依赖）。
Map<String, Object?> buildMilestonesGeoJson({
  required Route route,
  required CumulativeTrack track,
  required double walkedMeters,
}) {
  final List<Object?> features = <Object?>[];
  for (final Milestone milestone in route.milestones) {
    final double km = milestone.km;
    final TrackPosition position = getPositionAtMeters(track, km * 1000);
    features.add(
      _feature(
        'Point',
        <double>[position.lng, position.lat],
        <String, Object?>{
          'name': milestone.name,
          'km': km,
          'reached': walkedMeters >= km * 1000 - 1,
        },
      ),
    );
  }
  return <String, Object?>{'type': 'FeatureCollection', 'features': features};
}

/// 探索 / 足迹模式：全部路线的里程碑途经点（小圆圈）。
///
/// 每个点附带 `routeId`，渲染显隐由图层 `minzoom` 控制。
Map<String, Object?> buildExploreMilestonesGeoJson({
  required List<Route> routes,
}) {
  final List<Object?> features = <Object?>[];
  for (final Route route in routes) {
    if (route.coordinates.length < 2 || route.milestones.isEmpty) continue;
    final CumulativeTrack track = buildCumulativeTrack(
      route.coordinates,
      route.distanceKm,
    );
    for (final Milestone milestone in route.milestones) {
      final TrackPosition position = getPositionAtMeters(
        track,
        milestone.km * 1000,
      );
      features.add(
        _feature(
          'Point',
          <double>[position.lng, position.lat],
          <String, Object?>{
            'routeId': route.id,
            'name': milestone.name,
            'km': milestone.km,
            'reached': false,
          },
        ),
      );
    }
  }
  return <String, Object?>{'type': 'FeatureCollection', 'features': features};
}

/// 标签 / 图钉类型。
enum TrailMarkerKind {
  routePin,
  routeLabel,
  landmark,
  hiker,
  cluster,

  /// 结伴徒步时地图上的队友（含自己）头像。
  teammate,
}

/// 屏幕标签描述：位置由 `toScreenLocation` 换算，样式由 Flutter Widget 渲染。
class TrailMarkerSpec {
  const TrailMarkerSpec({
    required this.id,
    required this.point,
    required this.kind,
    required this.zIndex,
    this.label,
    this.meta,
    this.glyph,
    this.highlighted = false,
    this.completed = false,
    this.isEnd = false,
    this.routeId,
    this.landmarkKind,
    this.clusterCount,
    this.isSelf = false,
    this.avatarId,
    this.statusKey,
  });

  final String id;
  final LatLngPoint point;
  final TrailMarkerKind kind;
  final int zIndex;
  final String? label;
  final String? meta;
  final String? glyph;
  final bool highlighted;

  /// 完成状态：实心（已完成）/ 空心（未探索）由 Widget 区分。
  final bool completed;

  /// 是否为路线终点（`kind == routePin` 时有意义）。
  final bool isEnd;
  final String? routeId;
  final LandmarkKind? landmarkKind;

  /// 聚合簇包含的端点数（仅 `kind == cluster`）。
  final int? clusterCount;

  /// 是否本机自己（仅 `kind == teammate`；决定黑底 / 最上层）。
  final bool isSelf;

  /// 队友虚拟形象变体 id（`dark` / `mid` / `soft` / `plain`）。
  final String? avatarId;

  /// 队友状态名（`focusing` / `resting` / `arrived` / `offline` / `joined`）。
  final String? statusKey;
}

/// 探索 / 足迹：路线起点大圆圈（实心=已完成 / 空心=未探索）。
List<TrailMarkerSpec> buildRouteStartMarkers({
  required List<Route> routes,
  required Set<String> completedRouteIds,
  String? selectedRouteId,
}) {
  final List<TrailMarkerSpec> result = <TrailMarkerSpec>[];
  for (final Route route in routes) {
    if (route.coordinates.isEmpty) continue;
    result.add(_endpointFor(route, completedRouteIds, selectedRouteId, false));
  }
  return result;
}

/// 探索：路线起点 + 终点大圆圈，两端均带光晕。
List<TrailMarkerSpec> buildRouteEndpointMarkers({
  required List<Route> routes,
  required Set<String> completedRouteIds,
  String? selectedRouteId,
}) {
  final List<TrailMarkerSpec> result = <TrailMarkerSpec>[];
  for (final Route route in routes) {
    if (route.coordinates.length < 2) continue;
    result.add(_endpointFor(route, completedRouteIds, selectedRouteId, false));
    result.add(_endpointFor(route, completedRouteIds, selectedRouteId, true));
  }
  return result;
}

TrailMarkerSpec _endpointFor(
  Route route,
  Set<String> completedRouteIds,
  String? selectedRouteId,
  bool isEnd,
) {
  final bool completed = completedRouteIds.contains(route.id);
  final bool selected = route.id == selectedRouteId;
  return TrailMarkerSpec(
    id: 'pin-${route.id}${isEnd ? '-end' : ''}',
    point: isEnd ? route.coordinates.last : route.coordinates.first,
    kind: TrailMarkerKind.routePin,
    zIndex: selected ? 400 : 100,
    highlighted: selected,
    completed: completed,
    isEnd: isEnd,
    routeId: route.id,
  );
}

/// Web Mercator 世界像素尺寸（maplibre 512px 基准瓦片）。
double _worldSizeForZoom(double zoom) => 512.0 * math.pow(2, zoom).toDouble();

double _mercatorX(double lng, double worldSize) =>
    (lng + 180) / 360 * worldSize;

double _mercatorY(double lat, double worldSize) {
  final double clamped = lat.clamp(-85.0, 85.0);
  final double sinLat = math.sin(clamped * math.pi / 180);
  return (0.5 - math.log((1 + sinLat) / (1 - sinLat)) / (4 * math.pi)) *
      worldSize;
}

/// 单条路线的待展示端点（起 / 终）。
class _EndpointRef {
  const _EndpointRef(this.route, this.isEnd);

  final Route route;
  final bool isEnd;

  LatLngPoint get point =>
      isEnd ? route.coordinates.last : route.coordinates.first;
}

/// 探索模式端点 LOD：`zoom < 5` 时按屏幕 72px 网格聚合，其余逐条显示起终点。
///
/// 选中路线永远单独成点，避免被聚合吞掉。
List<TrailMarkerSpec> buildRouteEndpointMarkersLod({
  required List<Route> routes,
  required Set<String> completedRouteIds,
  String? selectedRouteId,
  required double zoom,
  double cellPx = 72,
}) {
  if (zoom >= 5) {
    return buildRouteEndpointMarkers(
      routes: routes,
      completedRouteIds: completedRouteIds,
      selectedRouteId: selectedRouteId,
    );
  }

  final List<TrailMarkerSpec> result = <TrailMarkerSpec>[];
  final List<_EndpointRef> singles = <_EndpointRef>[];
  final Map<String, List<_EndpointRef>> cells = <String, List<_EndpointRef>>{};
  final double worldSize = _worldSizeForZoom(zoom);

  for (final Route route in routes) {
    if (route.coordinates.length < 2) continue;
    final bool selected = route.id == selectedRouteId;
    final List<_EndpointRef> endpoints = <_EndpointRef>[
      _EndpointRef(route, false),
      _EndpointRef(route, true),
    ];
    for (final _EndpointRef endpoint in endpoints) {
      if (selected) {
        singles.add(endpoint);
        continue;
      }
      final LatLngPoint start = endpoint.point;
      final double x = _mercatorX(start.lng, worldSize);
      final double y = _mercatorY(start.lat, worldSize);
      final String key = '${(x / cellPx).floor()}:${(y / cellPx).floor()}';
      cells.putIfAbsent(key, () => <_EndpointRef>[]).add(endpoint);
    }
  }

  for (final List<_EndpointRef> group in cells.values) {
    if (group.length == 1) {
      final _EndpointRef endpoint = group.first;
      result.add(
        _endpointFor(
          endpoint.route,
          completedRouteIds,
          selectedRouteId,
          endpoint.isEnd,
        ),
      );
      continue;
    }
    double lat = 0;
    double lng = 0;
    double ele = 0;
    for (final _EndpointRef endpoint in group) {
      lat += endpoint.point.lat;
      lng += endpoint.point.lng;
      ele += endpoint.point.ele;
    }
    result.add(
      TrailMarkerSpec(
        id:
            'cluster-${group.first.route.id}-${group.first.isEnd}'
            '-${group.length}',
        point: LatLngPoint(
          lat: lat / group.length,
          lng: lng / group.length,
          ele: ele / group.length,
        ),
        kind: TrailMarkerKind.cluster,
        zIndex: 300,
        label: '${group.length}',
        clusterCount: group.length,
      ),
    );
  }

  for (final _EndpointRef endpoint in singles) {
    result.add(
      _endpointFor(
        endpoint.route,
        completedRouteIds,
        selectedRouteId,
        endpoint.isEnd,
      ),
    );
  }
  return result;
}

/// 概览地名标签（探索 zoom < 8 / 足迹仅已完成）。
List<TrailMarkerSpec> buildRouteLabelMarkers({
  required List<Route> routes,
  required Map<String, String> shortLabels,
  String? selectedRouteId,
  Set<String> completedRouteIds = const <String>{},
  bool completedOnly = false,
}) {
  final List<TrailMarkerSpec> result = <TrailMarkerSpec>[];
  for (final Route route in routes) {
    if (route.coordinates.isEmpty) continue;
    if (completedOnly && !completedRouteIds.contains(route.id)) continue;
    final bool selected = route.id == selectedRouteId;
    result.add(
      TrailMarkerSpec(
        id: 'label-${route.id}',
        point: route.coordinates.first,
        kind: TrailMarkerKind.routeLabel,
        zIndex: selected ? 450 : 120,
        label: shortLabels[route.id] ?? '${route.name} · ${route.region}',
        highlighted: selected,
        routeId: route.id,
      ),
    );
  }
  return result;
}

/// 地标徽标（峰 ▲ / 水 ≈ / 垭口 ◆ / 村镇 ●）。
List<TrailMarkerSpec> buildLandmarkMarkers(List<TrailLandmark> landmarks) {
  final List<TrailMarkerSpec> result = <TrailMarkerSpec>[];
  for (final TrailLandmark landmark in landmarks) {
    result.add(
      TrailMarkerSpec(
        id: landmark.id,
        point: LatLngPoint(lat: landmark.lat, lng: landmark.lng, ele: 0),
        kind: TrailMarkerKind.landmark,
        zIndex: 180,
        label: landmark.name,
        meta: landmark.eleM == null ? null : '${landmark.eleM!.round()}m',
        glyph: switch (landmark.kind) {
          LandmarkKind.peak => '▲',
          LandmarkKind.water => '≈',
          LandmarkKind.pass => '◆',
          LandmarkKind.town => '●',
        },
        landmarkKind: landmark.kind,
      ),
    );
  }
  return result;
}

/// 徒步者当前位置（脉冲由 Widget 动画实现，对齐 Web 的 `hiker-pulse-ring`）。
TrailMarkerSpec buildHikerMarker(TrackPosition position) => TrailMarkerSpec(
  id: 'hiker',
  point: LatLngPoint(lat: position.lat, lng: position.lng, ele: position.ele),
  kind: TrailMarkerKind.hiker,
  zIndex: 500,
);
/// 结伴徒步地图上的一个成员（自己或队友），位置由【本场】`runWalkedMeters`
/// 换算，绝不叠加历史 `Trek.walkedMeters`。
class TrailTeammate {
  const TrailTeammate({
    required this.memberId,
    required this.nickname,
    required this.avatarId,
    required this.runWalkedMeters,
    required this.status,
    this.isSelf = false,
  });

  final String memberId;
  final String nickname;
  final String avatarId;
  final double runWalkedMeters;
  final TeammateStatus status;
  final bool isSelf;
}

/// 结伴徒步：为每个成员按【本场】里程定位，生成地图头像标记。
///
/// 自己 zIndex 最高（永远在最上层），队友按里程错开。
List<TrailMarkerSpec> buildTeammateMarkers({
  required List<TrailTeammate> teammates,
  required CumulativeTrack track,
}) {
  final List<TrailMarkerSpec> result = <TrailMarkerSpec>[];
  for (final TrailTeammate mate in teammates) {
    final TrackPosition position = getPositionAtMeters(
      track,
      mate.runWalkedMeters,
    );
    result.add(
      TrailMarkerSpec(
        id: 'teammate-${mate.memberId}',
        point: LatLngPoint(
          lat: position.lat,
          lng: position.lng,
          ele: position.ele,
        ),
        kind: TrailMarkerKind.teammate,
        zIndex: mate.isSelf ? 520 : 480,
        label: mate.nickname,
        avatarId: mate.avatarId,
        statusKey: mate.status.name,
        isSelf: mate.isSelf,
      ),
    );
  }
  return result;
}
