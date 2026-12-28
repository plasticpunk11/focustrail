import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/route_access.dart';
import 'package:focustrail_flutter/domain/services/track_geometry.dart';
import 'package:focustrail_flutter/shared/map/map_runtime.dart';
import 'package:focustrail_flutter/shared/map/style_registry.dart';
import 'package:focustrail_flutter/shared/map/trail_layers.dart';
import 'package:focustrail_flutter/shared/map/trail_map.dart';
import 'package:focustrail_flutter/shared/map/viewport_route_filter.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final TrailCatalog catalog = loadCatalogFromDisk();

  group('地图运行时', () {
    test('测试环境不挂载平台地图视图', () {
      expect(mapRuntimeSupported, isFalse);
    });
  });

  group('样式解析', () {
    test('底图统一为亮色 Storybook：不随 App 主题切换', () {
      for (final AppThemeMode theme in AppThemeMode.values) {
        final MapStyleSpec spec = MapStyleRegistry.resolve(theme: theme);
        expect(spec.variant, MapStyleRegistry.storybookLightVariant);
        expect(spec.styleString, MapStyleRegistry.storybookLightAsset);
        expect(spec.isStorybook, isTrue);
        expect(spec.isDarkSurface, isFalse, reason: theme.name);
        expect(spec.attribution, contains('Natural Earth II (CC0)'));
      }
    });

    test('MAP_STYLE_FAMILY=gomap 回退仍随主题深浅切换', () {
      final MapStyleSpec light = MapStyleRegistry.resolveGomap(
        AppThemeMode.light,
      );
      final MapStyleSpec dark = MapStyleRegistry.resolveGomap(
        AppThemeMode.dark,
      );
      expect(light.variant, MapStyleRegistry.gomapLightVariant);
      expect(light.styleString, MapStyleRegistry.gomapLightAsset);
      expect(light.isDarkSurface, isFalse);
      expect(dark.variant, MapStyleRegistry.gomapDarkVariant);
      expect(dark.isDarkSurface, isTrue);
      // 回退时轨迹配色仍按变体推导：深色底图用浅色线。
      expect(TrailPalette.forSpec(dark).isDarkSurface, isTrue);
      expect(TrailPalette.forSpec(light), TrailPalette.gomapLight);
    });

    test('Storybook 样式资产为 43 层且不含 sprite/DEM/hillshade', () async {
      final String raw = await rootBundle.loadString(
        MapStyleRegistry.storybookLightAsset,
      );
      final Map<String, dynamic> style =
          jsonDecode(raw) as Map<String, dynamic>;
      final List<dynamic> layers = style['layers'] as List<dynamic>;
      expect(layers.length, 43);
      expect(style['sprite'], isNull);
      expect(style['terrain'], isNull);
      final Map<String, dynamic> sources =
          style['sources'] as Map<String, dynamic>;
      expect(sources.containsKey('openmaptiles'), isTrue);
      expect(sources.containsKey('ne2relief'), isTrue);
      expect(
        sources.values.any(
          (dynamic source) =>
              (source as Map<String, dynamic>)['type'] == 'raster-dem',
        ),
        isFalse,
      );
      expect((layers.first as Map<String, dynamic>)['id'], 'background');
      expect(
        (layers.last as Map<String, dynamic>)['id'],
        'label-place-country',
      );
      expect(
        (style['metadata'] as Map<String, dynamic>)['focustrail:variant'],
        'storybook',
      );
    });

    test('主题切换不改变解析变体（不重建底图）', () {
      final MapStyleSpec light = MapStyleRegistry.resolve(
        theme: AppThemeMode.light,
      );
      final MapStyleSpec dark = MapStyleRegistry.resolve(
        theme: AppThemeMode.dark,
      );
      expect(dark.variant, light.variant);
      expect(dark.styleString, light.styleString);
      // 表面 token 与底图一致：亮面，不随页面主题变深。
      expect(MapSurfaceTokens.forSpec(dark), same(MapSurfaceTokens.storybook));
      expect(
        MapSurfaceTokens.forSpec(
          MapStyleRegistry.resolveGomap(AppThemeMode.dark),
        ),
        same(MapSurfaceTokens.gomapDark),
      );
    });

    test('专注模式保留同一底图，仅叠加专注配色与 3D 图层', () {
      for (final AppThemeMode theme in AppThemeMode.values) {
        final MapStyleSpec base = MapStyleRegistry.resolve(theme: theme);
        final MapStyleSpec focus = MapStyleRegistry.resolve(
          theme: theme,
          focusMode: true,
        );
        expect(focus.variant, base.variant, reason: theme.name);
        expect(focus.styleString, base.styleString, reason: theme.name);
        expect(focus.isDarkSurface, base.isDarkSurface, reason: theme.name);
      }
    });

    test('GoMap 样式资产存在且可解析', () async {
      for (final String variant in <String>[
        MapStyleRegistry.gomapLightVariant,
        MapStyleRegistry.gomapDarkVariant,
      ]) {
        final String raw = await rootBundle.loadString(
          'assets/mapstyles/$variant.json',
        );
        expect(raw, contains('"version": 8'));
      }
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

    test('全球视野按包围盒筛选路线，局部视野只含对应路线', () {
      final MapViewBounds global = MapViewBounds.fromGeoBounds(
        globalTrailBounds,
      );
      final int expectedGlobal = catalog.routes
          .where(
            (Route route) => route.coordinates.any(
              (LatLngPoint point) => global.contains(point),
            ),
          )
          .length;
      expect(
        visibleRouteIds(routes: catalog.routes, bounds: global),
        hasLength(expectedGlobal),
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
      expect(features, hasLength(catalog.routes.length));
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
      expect(pins, hasLength(catalog.routes.length));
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
      int expectedEndpoints = 0;
      int expectedEnds = 0;
      for (final route in catalog.routes) {
        if (routeIsLoop(route)) {
          expectedEndpoints += 1;
        } else {
          expectedEndpoints += 2;
          expectedEnds += 1;
        }
      }
      expect(endpoints, hasLength(expectedEndpoints));
      final List<TrailMarkerSpec> ends = endpoints
          .where((TrailMarkerSpec m) => m.isEnd)
          .toList(growable: false);
      expect(ends, hasLength(expectedEnds));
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
      // B0 删除唯一 pro 路线 kula-kangri 后，用合成路由覆盖 Pro 解锁分支。
      final Route pro = free.copyWith(
        id: 'pro-fixture',
        priceType: RoutePriceType.pro,
      );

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
          iapEnabled: true,
        ),
        isFalse,
      );
      expect(
        RouteAccess.isUnlocked(
          route: iap,
          isPro: false,
          unlockedRouteIds: <String>{iap.id},
          iapEnabled: true,
        ),
        isTrue,
      );
      expect(
        RouteAccess.isUnlocked(
          route: pro,
          isPro: true,
          unlockedRouteIds: const <String>{},
          iapEnabled: true,
        ),
        isTrue,
      );
      // 默认免费策略（ADR-0011）：全部路线免费开放。
      expect(
        RouteAccess.isUnlocked(
          route: iap,
          isPro: false,
          unlockedRouteIds: const <String>{},
        ),
        isTrue,
      );
      expect(
        RouteAccess.isUnlocked(
          route: pro,
          isPro: false,
          unlockedRouteIds: const <String>{},
        ),
        isTrue,
      );
    });
  });
}
