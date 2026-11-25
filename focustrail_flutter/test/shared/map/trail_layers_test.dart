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
    expect(covered, routes.length * 2, reason: '每条路线覆盖起点与终点');
  });

  test('聚合点坐标与海拔均取簇内端点平均值', () {
    final List<TrailMarkerSpec> markers = buildRouteEndpointMarkersLod(
      routes: routes,
      completedRouteIds: const <String>{},
      zoom: 3,
      cellPx: 4000,
    );
    final List<LatLngPoint> endpoints = routes
        .expand(
          (Route route) => <LatLngPoint>[
            route.coordinates.first,
            route.coordinates.last,
          ],
        )
        .toList(growable: false);
    final TrailMarkerSpec cluster = markers.singleWhere(
      (TrailMarkerSpec marker) => marker.kind == TrailMarkerKind.cluster,
    );

    expect(cluster.clusterCount, endpoints.length);
    expect(
      cluster.point.lat,
      closeTo(
        endpoints.fold<double>(0, (double sum, LatLngPoint p) => sum + p.lat) /
            endpoints.length,
        1e-9,
      ),
    );
    expect(
      cluster.point.lng,
      closeTo(
        endpoints.fold<double>(0, (double sum, LatLngPoint p) => sum + p.lng) /
            endpoints.length,
        1e-9,
      ),
    );
    expect(
      cluster.point.ele,
      closeTo(
        endpoints.fold<double>(0, (double sum, LatLngPoint p) => sum + p.ele) /
            endpoints.length,
        1e-9,
      ),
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
    expect(markers.length, routes.length * 2);
    expect(
      markers.where((TrailMarkerSpec marker) => marker.isEnd).length,
      routes.length,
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
}
