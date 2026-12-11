import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/shared/map/trail_layers.dart';

import '../../helpers/catalog_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final TrailCatalog catalog = loadCatalogFromDisk();
  final List<Route> routes = catalog.routes
      .where((Route route) => route.coordinates.isNotEmpty)
      .toList(growable: false);

  test('低缩放：按 72px 网格聚合，聚合数覆盖全部路线端点', () {
    final List<TrailMarkerSpec> markers = buildRouteEndpointMarkersLod(
      routes: routes,
      completedRouteIds: const <String>{},
      zoom: 3,
    );
    final List<TrailMarkerSpec> clusters = markers
        .where(
          (TrailMarkerSpec marker) => marker.kind == TrailMarkerKind.cluster,
        )
        .toList(growable: false);

    expect(clusters, isNotEmpty, reason: '低缩放应产生聚合簇');
    for (final TrailMarkerSpec cluster in clusters) {
      expect(cluster.clusterCount, greaterThanOrEqualTo(2));
      expect(cluster.label, cluster.clusterCount.toString());
    }
    final int covered = markers.fold<int>(
      0,
      (int sum, TrailMarkerSpec marker) =>
          sum +
          (marker.kind == TrailMarkerKind.cluster
              ? (marker.clusterCount ?? 0)
              : 1),
    );
    final int expectedEndpoints = routes.fold<int>(
      0,
      (int sum, Route route) => sum + (routeIsLoop(route) ? 1 : 2),
    );
    expect(
      covered,
      expectedEndpoints,
      reason: '每条路线覆盖起点与终点（环线仅 1 个起止合一）',
    );
  });

  test('选中路线永远单独成点，不被聚合吞掉', () {
    final Route selected = routes.first;
    final List<TrailMarkerSpec> markers = buildRouteEndpointMarkersLod(
      routes: routes,
      completedRouteIds: const <String>{},
      selectedRouteId: selected.id,
      zoom: 3,
    );

    expect(
      markers.any(
        (TrailMarkerSpec marker) =>
            marker.kind == TrailMarkerKind.routePin &&
            marker.routeId == selected.id &&
            !marker.isEnd &&
            marker.highlighted,
      ),
      isTrue,
    );
    expect(
      markers.any(
        (TrailMarkerSpec marker) =>
            marker.kind == TrailMarkerKind.routePin &&
            marker.routeId == selected.id &&
            marker.isEnd,
      ),
      isTrue,
      reason: '选中路线终点也应单独成点',
    );
  });

  test('高缩放：逐条显示起终点，不聚合', () {
    final List<TrailMarkerSpec> markers = buildRouteEndpointMarkersLod(
      routes: routes,
      completedRouteIds: const <String>{},
      zoom: 9,
    );

    expect(
      markers.where(
        (TrailMarkerSpec marker) => marker.kind == TrailMarkerKind.cluster,
      ),
      isEmpty,
    );
    final int expectedEndpoints = routes.fold<int>(
      0,
      (int sum, Route route) => sum + (routeIsLoop(route) ? 1 : 2),
    );
    expect(markers.length, expectedEndpoints);
    expect(
      markers.where((TrailMarkerSpec marker) => marker.isEnd).length,
      routes.where((Route route) => !routeIsLoop(route)).length,
    );
  });

  test('探索模式里程碑 GeoJSON：每条路线途经点带 routeId', () {
    final Map<String, Object?> json = buildExploreMilestonesGeoJson(
      routes: routes,
    );
    final List<Object?> features = json['features']! as List<Object?>;
    final int expected = routes.fold<int>(
      0,
      (int sum, Route route) => sum + route.milestones.length,
    );
    expect(features, hasLength(expected));
    for (final Object? feature in features) {
      final Map<String, Object?> props =
          (feature! as Map<String, Object?>)['properties']!
              as Map<String, Object?>;
      expect(props['routeId'], isA<String>());
      expect(props['name'], isA<String>());
    }
  });

  test('全球地区胶囊：按大区聚合，条数合计等于路线数', () {
    final List<TrailMarkerSpec> caps = buildRegionCapsuleMarkers(
      routes: routes,
    );
    expect(caps, isNotEmpty);
    final int total = caps.fold<int>(
      0,
      (int sum, TrailMarkerSpec c) => sum + (c.clusterCount ?? 0),
    );
    expect(total, routes.length);
    for (final TrailMarkerSpec c in caps) {
      expect(c.kind, TrailMarkerKind.regionCapsule);
      expect(c.label, isNotNull);
      expect(c.boundsMinLat, isNotNull);
      expect(c.boundsMinLat! <= c.boundsMaxLat!, isTrue);
      expect(c.boundsMinLng! <= c.boundsMaxLng!, isTrue);
    }
  });

  test('区域层 includeEnd=false：只出起点、不出终点', () {
    final List<TrailMarkerSpec> markers = buildRouteEndpointMarkers(
      routes: routes,
      completedRouteIds: const <String>{},
      includeEnd: false,
    );
    expect(
      markers.where((TrailMarkerSpec m) => m.isEnd),
      isEmpty,
      reason: 'Z1 区域层只显示起点，不出终点旗',
    );
    expect(
      markers.length,
      routes.where((Route r) => r.coordinates.length >= 2).length,
    );
  });
}
