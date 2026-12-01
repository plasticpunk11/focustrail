import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/utils/geo.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/shared/map/map_runtime.dart';
import 'package:focustrail_flutter/shared/map/style_registry.dart';
import 'package:focustrail_flutter/shared/map/trail_layers.dart';
import 'package:focustrail_flutter/shared/map/trail_map.dart';
import 'package:focustrail_flutter/shared/map/viewport_route_filter.dart';
import 'package:focustrail_flutter/shared/route_access.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final TrailCatalog catalog = loadCatalogFromDisk();

  group('地图运行时', () {
    test('测试环境不挂载平台地图视图', () {
      expect(mapRuntimeSupported, isFalse);
    });

    test('图层菜单包含五种底图', () {
      expect(MapStyleRegistry.layerOptions, hasLength(5));
      expect(
        MapStyleRegistry.layerOptions.map(
          (MapStyleOption option) => option.label,
        ),
        <String>['标准路网', '地形图', 'OSM 标准', '暗色底图', '浅色底图'],
      );
      for (final MapStyleOption option in MapStyleRegistry.layerOptions) {
        expect(MapStyleRegistry.optionFor(option.style), same(option));
      }
      // 菜单外遗留值回退到标准路网。
      expect(
        MapStyleRegistry.optionFor(MapStyle.satellite),
        same(MapStyleRegistry.layerOptions.first),
      );
    });
  });

  group('样式解析', () {
    test('6 种 mapStyle 解析到对应底图且不随主题切换', () {
      for (final AppThemeMode theme in AppThemeMode.values) {
        for (final MapStyle style in MapStyle.values) {
          for (final bool focusMode in <bool>[false, true]) {
            final MapStyleSpec spec = MapStyleRegistry.resolve(
              mapStyle: style,
              theme: theme,
              focusMode: focusMode,
            );
            final ({String styleString, String variant, bool dark}) expected =
                switch (style) {
                  MapStyle.auto || MapStyle.satellite => (
                    styleString: libertyStyleUrl,
                    variant: libertyVariant,
                    dark: false,
                  ),
                  MapStyle.topo => (
                    styleString: topoStyleAsset,
                    variant: topoVariant,
                    dark: false,
                  ),
                  MapStyle.osm => (
                    styleString: osmStyleAsset,
                    variant: osmVariant,
                    dark: false,
                  ),
                  MapStyle.cartoDark => (
                    styleString: cartoDarkStyleUrl,
                    variant: cartoDarkVariant,
                    dark: true,
                  ),
                  MapStyle.cartoLight => (
                    styleString: cartoLightStyleUrl,
                    variant: cartoLightVariant,
                    dark: false,
                  ),
                };
            expect(spec.styleString, expected.styleString);
            expect(spec.variant, expected.variant);
            expect(spec.isDarkSurface, expected.dark);
            expect(spec.attribution, isNotEmpty, reason: '$style/$theme');
          }
        }
      }
    });

    test('标准路网不随明暗主题或专注模式切换', () {
      final MapStyleSpec dark = MapStyleRegistry.resolve(
        mapStyle: MapStyle.auto,
        theme: AppThemeMode.dark,
      );
      final MapStyleSpec light = MapStyleRegistry.resolve(
        mapStyle: MapStyle.auto,
        theme: AppThemeMode.light,
      );
      final MapStyleSpec focus = MapStyleRegistry.resolve(
        mapStyle: MapStyle.auto,
        theme: AppThemeMode.light,
        focusMode: true,
      );
      expect(dark.variant, light.variant);
      expect(dark.styleString, light.styleString);
      expect(focus.variant, dark.variant);
    });

    test('矢量样式资产存在且可解析', () async {
      for (final String variant in <String>[
        'soft_dark',
        'soft_light',
        'nav_dark',
        'nav_light',
      ]) {
        final String raw = await rootBundle.loadString(
          'assets/mapstyles/$variant.json',
        );
        expect(raw, contains('"version": 8'));
      }
    });
  });

  group('视野拟合与筛选', () {
    test('全球包围盒拟合不超过 maxZoom', () {
      final FitCamera camera = fitBoundsCamera(
        bounds: globalTrailBounds,
        width: 390,
        height: 844,
        padding: 28,
        maxZoom: 4,
      );
      expect(camera.zoom, lessThanOrEqualTo(4));
      expect(camera.zoom, greaterThanOrEqualTo(2));
      expect(camera.lat, inInclusiveRange(21, 48.5));
      expect(camera.lng, inInclusiveRange(-10.5, 141));
    });

    test('日本预设不会因窄包围盒越过 maxZoom', () {
      final FitCamera camera = fitBoundsCamera(
        bounds: catalog.regionPresets.firstWhere((p) => p.id == 'japan').bounds,
        width: 390,
        height: 700,
        padding: 28,
        maxZoom: 12,
      );
      expect(camera.zoom, lessThanOrEqualTo(12));
    });

    test('全球视野包含 10 条路线，局部视野只含对应路线', () {
      final MapViewBounds global = MapViewBounds.fromGeoBounds(
        globalTrailBounds,
      );
      expect(
        visibleRouteIds(routes: catalog.routes, bounds: global),
        hasLength(10),
      );

      final Route wugong = catalog.requireRoute('wugongshan-classic');
      final MapViewBounds local = MapViewBounds.fromPoints(
        wugong.coordinates,
      ).inflate(0.02);
      expect(visibleRouteIds(routes: catalog.routes, bounds: local), <String>[
        'wugongshan-classic',
      ]);
    });
  });

  group('轨迹图层数据', () {
    test('多路线 GeoJSON 使用 [lng, lat] 且带 selected/completed', () {
      final Map<String, Object?> json = buildRoutesGeoJson(
        routes: catalog.routes,
        completedRouteIds: <String>{'xiangshan-loop'},
        selectedRouteId: 'wugongshan-classic',
      );
      final List<Object?> features = json['features']! as List<Object?>;
      expect(features, hasLength(10));
      final Map<String, Object?> first =
          features.first! as Map<String, Object?>;
      final Map<String, Object?> props =
          first['properties']! as Map<String, Object?>;
      expect(props['routeId'], 'wugongshan-classic');
      expect(props['selected'], isTrue);
      expect(props['completed'], isFalse);
      final Map<String, Object?> geometry =
          first['geometry']! as Map<String, Object?>;
      final List<dynamic> coordinates =
          geometry['coordinates']! as List<dynamic>;
      final List<dynamic> point = coordinates.first as List<dynamic>;
      final LatLngPoint domain = catalog
          .requireRoute('wugongshan-classic')
          .coordinates
          .first;
      expect(point[0], closeTo(domain.lng, 1e-9));
      expect(point[1], closeTo(domain.lat, 1e-9));
    });

    test('已走 / 未走分段随 walkedMeters 变化', () {
      final Route route = catalog.requireRoute('wugongshan-classic');
      final CumulativeTrack track = buildCumulativeTrack(
        route.coordinates,
        route.distanceKm,
      );
      final SplitTrack start = splitTrackAtMeters(track, 0);
      expect(start.walked, isEmpty);
      expect(start.remaining, hasLength(route.coordinates.length));

      final SplitTrack middle = splitTrackAtMeters(
        track,
        route.totalMeters / 2,
      );
      expect(middle.walked.length, greaterThanOrEqualTo(2));
      expect(middle.remaining.length, greaterThanOrEqualTo(2));
      expect(buildSegmentGeoJson(middle.walked)['features'], hasLength(1));

      final SplitTrack end = splitTrackAtMeters(track, route.totalMeters);
      expect(end.remaining, isEmpty);
    });

    test('里程碑点属性包含名称、里程与到达状态', () {
      final Route route = catalog.requireRoute('wugongshan-classic');
      final CumulativeTrack track = buildCumulativeTrack(
        route.coordinates,
        route.distanceKm,
      );
      final Map<String, Object?> json = buildMilestonesGeoJson(
        route: route,
        track: track,
        walkedMeters: 12 * 1000,
      );
      final List<Object?> features = json['features']! as List<Object?>;
      expect(features, hasLength(route.milestones.length));
      final Map<String, Object?> props =
          (features[1]! as Map<String, Object?>)['properties']!
              as Map<String, Object?>;
      expect(props['name'], route.milestones[1].name);
      expect(props['reached'], isTrue);
      expect(props['km'], route.milestones[1].km);
    });

    test('起点图钉与概览标签数量随完成状态变化', () {
      final List<TrailMarkerSpec> pins = buildRouteStartMarkers(
        routes: catalog.routes,
        completedRouteIds: <String>{'xiangshan-loop'},
        selectedRouteId: 'wugongshan-classic',
      );
      expect(pins, hasLength(10));
      final TrailMarkerSpec completed = pins.firstWhere(
        (TrailMarkerSpec m) => m.routeId == 'xiangshan-loop',
      );
      expect(completed.completed, isTrue);
      final TrailMarkerSpec selected = pins.firstWhere(
        (TrailMarkerSpec m) => m.routeId == 'wugongshan-classic',
      );
      expect(selected.highlighted, isTrue);
      expect(selected.zIndex, 400);

      final List<TrailMarkerSpec> endpoints = buildRouteEndpointMarkers(
        routes: catalog.routes,
        completedRouteIds: <String>{'xiangshan-loop'},
        selectedRouteId: 'wugongshan-classic',
      );
      expect(endpoints, hasLength(catalog.routes.length * 2));
      final List<TrailMarkerSpec> ends = endpoints
          .where((TrailMarkerSpec m) => m.isEnd)
          .toList(growable: false);
      expect(ends, hasLength(catalog.routes.length));
      for (final TrailMarkerSpec end in ends) {
        expect(end.completed, end.routeId == 'xiangshan-loop');
      }

      final List<TrailMarkerSpec> labels = buildRouteLabelMarkers(
        routes: catalog.routes,
        shortLabels: catalog.routeShortPlaceLabels,
        completedRouteIds: <String>{'xiangshan-loop'},
        completedOnly: true,
      );
      expect(labels, hasLength(1));
      expect(labels.first.label, contains('香八拉'));
    });

    test('地标徽标按 kind 映射符号', () {
      final List<TrailMarkerSpec> landmarks = buildLandmarkMarkers(
        catalog.landmarks.take(4).toList(),
      );
      expect(landmarks, isNotEmpty);
      for (final TrailMarkerSpec marker in landmarks) {
        expect(marker.glyph, isNotEmpty);
        expect(marker.label, isNotEmpty);
      }
    });
  });

  group('路线可访问性', () {
    test('免费 / IAP / Pro 与解锁集合', () {
      final Route free = catalog.requireRoute('wugongshan-classic');
      final Route iap = catalog.requireRoute('yubeng-trek');
      final Route pro = catalog.requireRoute('kula-kangri');

      expect(
        RouteAccess.isUnlocked(
          route: free,
          isPro: false,
          unlockedRouteIds: const <String>{},
        ),
        isTrue,
      );
      expect(
        RouteAccess.isUnlocked(
          route: iap,
          isPro: false,
          unlockedRouteIds: const <String>{},
        ),
        isFalse,
      );
      expect(
        RouteAccess.isUnlocked(
          route: iap,
          isPro: false,
          unlockedRouteIds: <String>{iap.id},
        ),
        isTrue,
      );
      expect(
        RouteAccess.isUnlocked(
          route: pro,
          isPro: true,
          unlockedRouteIds: const <String>{},
        ),
        isTrue,
      );
    });
  });
}
