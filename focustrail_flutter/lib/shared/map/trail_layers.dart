import 'dart:math' as math;

import '../../domain/models/landmark.dart';
import '../../domain/models/map_region.dart';
import '../../domain/models/milestone.dart';
import '../../domain/models/party.dart';
import '../../domain/models/roam_place.dart';
import '../../domain/models/route.dart';
import '../../domain/services/track_geometry.dart';
import 'map_pin_layout.dart';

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

/// 轨迹线型：**第二编码通道**（已走实线 / 未走虚线），不依赖颜色。
///
/// 色觉模拟结果见 `test/shared/map/style_contrast_test.dart`：
/// 红绿色盲下「橙实线 vs 棕点线」的亮度对比接近 1.0，线型是唯一可靠的区分，
/// 因此未走线不得改成实线，改样式时要同时核对 `FocusTrailMetrics.remainingDash`。
abstract final class TrailLineStyle {
  /// 未走线（探索/足迹）：虚线。
  static const List<double> remainingDash = <double>[5, 6];

  /// 已走/选中线：实线（MapLibre 不设 dasharray 即实线）。
  static const List<double> solid = <double>[];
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
///
/// [densifiedPoints] 可选：专注页传入插值后的点，使描边与已走/未走分段
/// 共用同一份几何（12 点插值成约 111 点，路线才有蜿蜒形态）。省略时
/// 用原始坐标（探索/预览/回放等保持原样）。
Map<String, Object?> buildRouteBaseGeoJson(
  Route route, {
  List<LatLngPoint>? densifiedPoints,
}) {
  final List<LatLngPoint> points = densifiedPoints ?? route.coordinates;
  if (points.length < 2) return emptyFeatureCollection();
  return <String, Object?>{
    'type': 'FeatureCollection',
    'features': <Object?>[
      _feature(
        'LineString',
        points.map(_lngLat).toList(growable: false),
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

/// 漫游图层载荷：不渲染底图路线 / 剩余虚线 / 里程碑，只保留已走轨迹。
class RoamLayerPayloads {
  const RoamLayerPayloads({
    required this.routeBase,
    required this.remaining,
    required this.walked,
    required this.milestones,
  });

  final Map<String, Object?> routeBase;
  final Map<String, Object?> remaining;
  final Map<String, Object?> walked;
  final Map<String, Object?> milestones;
}

RoamLayerPayloads buildRoamLayerPayloads({
  required CumulativeTrack track,
  required double walkedMeters,
}) {
  final SplitTrack split = splitTrackAtMeters(track, walkedMeters);
  return RoamLayerPayloads(
    routeBase: emptyFeatureCollection(),
    remaining: emptyFeatureCollection(),
    walked: buildSegmentGeoJson(split.walked),
    milestones: emptyFeatureCollection(),
  );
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

  /// 全球视角：地区入口胶囊（地区名 + 条数）。
  regionCapsule,

  /// 结伴徒步时地图上的队友（含自己）头像。
  teammate,

  /// 探索页 Polaroid 照片 Pin 卡（2D 与 3D 共用同一版式）。
  pinCard,

  /// 漫游地点（放大后：琥珀光晕 + 地点名）。
  roamPlace,

  /// 漫游地点远缩放聚合胶囊（“漫游地点” + 数量）。
  roamCluster,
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
    this.loop = false,
    this.routeId,
    this.landmarkKind,
    this.clusterCount,
    this.region,
    this.isSelf = false,
    this.avatarId,
    this.statusKey,
    this.boundsMinLat,
    this.boundsMinLng,
    this.boundsMaxLat,
    this.boundsMaxLng,
    this.bearing,
    this.imageAsset,
    this.distanceKm,
    this.roamPlaceId,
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

  /// 是否环线/近似环线（首尾几乎重合）：只画一个「起止合一」环标，不出终点旗。
  final bool loop;
  final String? routeId;
  final LandmarkKind? landmarkKind;

  /// 聚合簇包含的端点数（仅 `kind == cluster`）。
  final int? clusterCount;

  /// 大区（仅 `kind == regionCapsule`）：稳定 id 的来源，展示名由 UI 层按此解析；
  /// 未登记大区的国家胶囊为 null，此时 [label] 是该国家在内容层的译名。
  final MapRegion? region;

  /// 是否本机自己（仅 `kind == teammate`；决定黑底 / 最上层）。
  final bool isSelf;

  /// 队友虚拟形象变体 id（`dark` / `mid` / `soft` / `plain`）。
  final String? avatarId;

  /// 队友状态名（`focusing` / `resting` / `arrived` / `offline` / `joined`）。
  final String? statusKey;

  /// 地区胶囊下钻包围盒（仅 `kind == regionCapsule`）。
  final double? boundsMinLat;
  final double? boundsMinLng;
  final double? boundsMaxLat;
  final double? boundsMaxLng;

  /// 前进方向方位角（仅 `kind == hiker`，用于朝向箭头旋转）。
  final double? bearing;

  /// 封面图资产路径（仅 `kind == pinCard`）。
  final String? imageAsset;

  /// 路线里程（仅 `kind == pinCard`，UI 按 ARB 格式化单位）。
  final double? distanceKm;

  /// 漫游地点 id（仅 `kind == roamPlace` / `roamCluster`）。
  final String? roamPlaceId;
}

/// 漫游地点显示地点名的最小 zoom；低于该值聚合为“漫游地点”胶囊。
const double kRoamPlaceNameMinZoom = 6.0;

/// 漫游地点标记：远缩放聚合为“漫游地点”胶囊，放大后显示地点名。
///
/// [clustered] 为 true 时每个地点先出一个 `roamCluster` 规格，投影后再按屏幕
/// 距离聚合；为 false 时直接出 `roamPlace`（琥珀光晕 + 地点名）。
List<TrailMarkerSpec> buildRoamPlaceMarkers({
  required List<RoamPlace> places,
  required Map<String, String> labels,
  String? selectedRoamPlaceId,
  required bool clustered,
}) {
  final List<TrailMarkerSpec> result = <TrailMarkerSpec>[];
  for (final RoamPlace place in places) {
    final bool selected = place.id == selectedRoamPlaceId;
    result.add(
      TrailMarkerSpec(
        id: 'roam-${place.id}',
        point: LatLngPoint(lat: place.centerLat, lng: place.centerLng, ele: 0),
        kind: clustered
            ? TrailMarkerKind.roamCluster
            : TrailMarkerKind.roamPlace,
        zIndex: selected ? 520 : 350,
        label: labels[place.id] ?? place.name,
        highlighted: selected,
        roamPlaceId: place.id,
        clusterCount: 1,
        boundsMinLat: place.south,
        boundsMinLng: place.west,
        boundsMaxLat: place.north,
        boundsMaxLng: place.east,
      ),
    );
  }
  return result;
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

/// 探索：路线起点 + 终点；环线只出「起止合一」单点；`includeEnd=false`（Z1 区域层）只出起点。
List<TrailMarkerSpec> buildRouteEndpointMarkers({
  required List<Route> routes,
  required Set<String> completedRouteIds,
  String? selectedRouteId,
  bool includeEnd = true,
}) {
  final List<TrailMarkerSpec> result = <TrailMarkerSpec>[];
  for (final Route route in routes) {
    if (route.coordinates.length < 2) continue;
    final bool isLoop = routeIsLoop(route);
    result.add(
      _endpointFor(
        route,
        completedRouteIds,
        selectedRouteId,
        false,
        loop: isLoop,
      ),
    );
    if (!isLoop && includeEnd) {
      result.add(_endpointFor(route, completedRouteIds, selectedRouteId, true));
    }
  }
  return result;
}

TrailMarkerSpec _endpointFor(
  Route route,
  Set<String> completedRouteIds,
  String? selectedRouteId,
  bool isEnd, {
  bool loop = false,
}) {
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
    loop: loop,
    routeId: route.id,
  );
}

/// 探索：Polaroid 照片 Pin 卡（每路线一张，取坐标中点作为锚点）。
///
/// 短名优先用内容层短地名的第一段；封面直接用 `route.coverImage`
/// （16:9 大图裁切到卡片方框）。2D 与 3D 用同一份短名/里程来源。
List<TrailMarkerSpec> buildRoutePinMarkers({
  required List<Route> routes,
  required Map<String, String> pinLabels,
  String? selectedRouteId,
}) {
  final List<TrailMarkerSpec> result = <TrailMarkerSpec>[];
  for (final Route route in routes) {
    if (route.coordinates.isEmpty) continue;
    final LatLngPoint mid = route.coordinates[route.coordinates.length ~/ 2];
    final bool selected = route.id == selectedRouteId;
    result.add(
      TrailMarkerSpec(
        id: 'pin-card-${route.id}',
        point: mid,
        kind: TrailMarkerKind.pinCard,
        zIndex: selected ? 900 : 300,
        label: pinLabelFor(
          placeLabel: pinLabels[route.id],
          routeName: route.name,
        ),
        highlighted: selected,
        routeId: route.id,
        imageAsset: route.coverImage,
        distanceKm: route.distanceKm,
      ),
    );
  }
  return result;
}

/// 环线/近似环线判定：首尾距离 < max(250m, 全长×3%)。
bool routeIsLoop(Route route) {
  if (route.coordinates.length < 2) return false;
  final LatLngPoint a = route.coordinates.first;
  final LatLngPoint b = route.coordinates.last;
  final double d = _distanceMeters(a, b);
  return d < math.max(250.0, route.distanceKm * 1000 * 0.03);
}

double _distanceMeters(LatLngPoint a, LatLngPoint b) {
  final double kx = math.cos((a.lat + b.lat) / 2 * math.pi / 180) * 111320;
  final double dx = (a.lng - b.lng) * kx;
  final double dy = (a.lat - b.lat) * 110540;
  return math.sqrt(dx * dx + dy * dy);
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
    final bool isLoop = routeIsLoop(route);
    final List<_EndpointRef> endpoints = <_EndpointRef>[
      _EndpointRef(route, false),
      if (!isLoop) _EndpointRef(route, true),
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
          loop: routeIsLoop(endpoint.route),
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
        loop: routeIsLoop(endpoint.route),
      ),
    );
  }
  return result;
}

class _RegionAgg {
  _RegionAgg({required this.id, this.region, this.countryLabel});

  /// 稳定分组 id：`region-<大区 id>`；未登记大区的国家退化为 `region-<国家码>`。
  final String id;

  /// 已登记的大区；null 表示该国家不在 [MapRegion] 表内。
  final MapRegion? region;

  /// 未登记大区时的兜底展示名（内容层已翻译的国家名）。
  final String? countryLabel;

  int count = 0;
  int n = 0;
  double sumLat = 0;
  double sumLng = 0;
  double minLat = 90, maxLat = -90, minLng = 180, maxLng = -180;
}

/// 全球视角（Z0）：按大区聚合的「地区入口胶囊」。
///
/// 分组键必须来自 `route.resolvedCountryCode`（ISO alpha-2），**不能用 `route.country`**：
/// 后者是内容层可翻译字段（en = `China`、zh_Hant = `中國`），拿它做键会让
/// en / ja / zh_Hant 下的聚合全部失配，Z0 退化成国家胶囊、marker id 随 locale 漂移。
/// 展示名也不在这里拼：UI 层按 [TrailMarkerSpec.region] 解析 `mapRegion*` ARB 键。
List<TrailMarkerSpec> buildRegionCapsuleMarkers({required List<Route> routes}) {
  final Map<String, _RegionAgg> groups = <String, _RegionAgg>{};
  for (final Route route in routes) {
    if (route.coordinates.isEmpty) continue;
    final MapRegion? region = MapRegion.fromCountryCode(
      route.resolvedCountryCode,
    );
    // 未登记的国家按国家码兜底（国家码同样不随 locale 变化）；连国家码都缺失时
    // 才退回内容层国家名，由 catalog 侧的“countryCode 可解析”测试兜住数据质量。
    final String groupId = region != null
        ? 'region-${region.id}'
        : (route.resolvedCountryCode.isNotEmpty
              ? 'region-${route.resolvedCountryCode.toLowerCase()}'
              : 'region-${route.country}');
    final _RegionAgg agg = groups.putIfAbsent(
      groupId,
      () => _RegionAgg(
        id: groupId,
        region: region,
        countryLabel: region == null ? route.country : null,
      ),
    );
    agg.count += 1;
    for (final LatLngPoint p in route.coordinates) {
      agg.sumLat += p.lat;
      agg.sumLng += p.lng;
      agg.n += 1;
      if (p.lat < agg.minLat) agg.minLat = p.lat;
      if (p.lat > agg.maxLat) agg.maxLat = p.lat;
      if (p.lng < agg.minLng) agg.minLng = p.lng;
      if (p.lng > agg.maxLng) agg.maxLng = p.lng;
    }
  }
  return groups.values
      .map((_RegionAgg g) {
        return TrailMarkerSpec(
          id: g.id,
          point: LatLngPoint(
            lat: g.n > 0 ? g.sumLat / g.n : (g.minLat + g.maxLat) / 2,
            lng: g.n > 0 ? g.sumLng / g.n : (g.minLng + g.maxLng) / 2,
            ele: 0,
          ),
          kind: TrailMarkerKind.regionCapsule,
          zIndex: 500,
          region: g.region,
          label: g.countryLabel,
          clusterCount: g.count,
          boundsMinLat: g.minLat,
          boundsMinLng: g.minLng,
          boundsMaxLat: g.maxLat,
          boundsMaxLng: g.maxLng,
        );
      })
      .toList(growable: false);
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
///
/// [bearing] 为前进方向方位角，驱动化身朝向箭头（方案 A：化身有「身体」，
/// 不再是无朝向圆点）。
TrailMarkerSpec buildHikerMarker(TrackPosition position, {double? bearing}) =>
    TrailMarkerSpec(
      id: 'hiker',
      point: LatLngPoint(
        lat: position.lat,
        lng: position.lng,
        ele: position.ele,
      ),
      kind: TrailMarkerKind.hiker,
      zIndex: 500,
      bearing: bearing,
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
