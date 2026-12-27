import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/milestone.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/track_geometry.dart';
import 'package:focustrail_flutter/shared/map/focus_extras.dart';
import 'package:focustrail_flutter/shared/map/trail_layers.dart';
import 'package:focustrail_flutter/shared/map/trail_map.dart';

Route _route() => const Route(
  id: 'roam:test:seed',
  name: '测试 · 漫游',
  englishName: 'Test · Roam',
  region: '测试区',
  country: '测试国',
  countryCode: 'TT',
  mountainRange: '',
  themes: <String>['测试'],
  difficulty: 1,
  distanceKm: 0.4,
  elevationGainM: 0,
  daysSuggested: 1,
  coverImage: '',
  priceType: RoutePriceType.free,
  intro: '测试',
  bestSeason: '清晨',
  disclaimer: '',
  coordinates: <LatLngPoint>[
    LatLngPoint(lat: 0, lng: 0, ele: 0),
    LatLngPoint(lat: 0, lng: 0.001, ele: 0),
    LatLngPoint(lat: 0.001, lng: 0.001, ele: 0),
    LatLngPoint(lat: 0.001, lng: 0.002, ele: 0),
    LatLngPoint(lat: 0.002, lng: 0.002, ele: 0),
  ],
  milestones: <Milestone>[],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('漫游地图纯逻辑', () {
    test('buildRoamTrack 跳过 Catmull-Rom 加密，点数与原始坐标一致', () {
      final Route route = _route();
      final CumulativeTrack roam = buildRoamTrack(route);
      expect(roam.points.length, route.coordinates.length);
      expect(roam.points, route.coordinates);
      final CumulativeTrack densified = buildCumulativeTrack(
        densifyTrack(route.coordinates),
        route.distanceKm,
      );
      expect(densified.points.length, greaterThan(roam.points.length));
    });

    test('roamZoomForRadius 按地点半径取 14–15', () {
      expect(roamZoomForRadius(300), 15.0);
      expect(roamZoomForRadius(500), 14.6);
      expect(roamZoomForRadius(800), 14.3);
      expect(roamZoomForRadius(1500), 14.0);
      for (final double radius in <double>[100, 350, 600, 900, 2000]) {
        final double zoom = roamZoomForRadius(radius);
        expect(zoom, inInclusiveRange(14.0, 15.0));
      }
    });

    test('resolveRoamBearing 走最短角（跨 0/360 不绕远路）', () {
      expect(resolveRoamBearing(350, 10), 370);
      expect(resolveRoamBearing(10, 350), -10);
      expect(resolveRoamBearing(0, 180), 180);
      expect(resolveRoamBearing(0, 190), -170);
      expect(resolveRoamBearing(90, 90), 90);
    });

    test('FocusCamera.roamPositionFor：target=角色位置、bearing=前进方向、tilt 50', () {
      final Route route = _route();
      final CumulativeTrack track = buildRoamTrack(route);
      final camera = FocusCamera.roamPositionFor(
        track: track,
        walkedMeters: 120,
        zoom: 14.6,
      );
      final TrackPosition position = getPositionAtMeters(track, 120);
      expect(camera.target.latitude, closeTo(position.lat, 1e-9));
      expect(camera.target.longitude, closeTo(position.lng, 1e-9));
      expect(camera.tilt, 50);
      expect(camera.zoom, 14.6);
      expect(camera.bearing, closeTo(computeForwardBearing(track, 120), 1e-9));
    });

    test('buildRoamLayerPayloads：只保留已走轨迹，其余为空', () {
      final Route route = _route();
      final CumulativeTrack track = buildRoamTrack(route);
      final RoamLayerPayloads payloads = buildRoamLayerPayloads(
        track: track,
        walkedMeters: 120,
      );
      expect((payloads.routeBase['features'] as List<Object?>), isEmpty);
      expect((payloads.remaining['features'] as List<Object?>), isEmpty);
      expect((payloads.milestones['features'] as List<Object?>), isEmpty);
      final List<Object?> walked = payloads.walked['features'] as List<Object?>;
      expect(walked, hasLength(1));
      final Map<Object?, Object?> feature =
          walked.single as Map<Object?, Object?>;
      final Map<Object?, Object?> geometry =
          feature['geometry'] as Map<Object?, Object?>;
      expect(geometry['type'], 'LineString');
      final List<Object?> coords = geometry['coordinates'] as List<Object?>;
      expect(coords.length, greaterThanOrEqualTo(2));
      expect(coords.length, lessThanOrEqualTo(route.coordinates.length + 1));
    });

    test('buildRoamLayerPayloads：0 米时没有已走线段', () {
      final Route route = _route();
      final RoamLayerPayloads payloads = buildRoamLayerPayloads(
        track: buildRoamTrack(route),
        walkedMeters: 0,
      );
      expect((payloads.walked['features'] as List<Object?>), isEmpty);
    });
  });

  group('TrailMap roamMode 离线示意', () {
    Widget wrap(Widget child) => Directionality(
      textDirection: TextDirection.ltr,
      child: DesignTokensScope(
        tokens: DesignTokens.light,
        child: ColoredBox(
          color: DesignTokens.light.bgCanvas,
          child: SizedBox(width: 390, height: 700, child: child),
        ),
      ),
    );

    testWidgets('roamMode 渲染离线示意且不报错', (WidgetTester tester) async {
      await tester.pumpWidget(
        wrap(
          TrailMap(
            mode: TrailMapMode.focus,
            theme: AppThemeMode.light,
            route: _route(),
            walkedMeters: 120,
            roamMode: true,
            roamZoom: 14.6,
          ),
        ),
      );
      await tester.pump();
      final TrailMap map = tester.widget<TrailMap>(find.byType(TrailMap));
      expect(map.roamMode, isTrue);
      expect(map.mode, TrailMapMode.focus);
      expect(map.roamZoom, 14.6);
      expect(tester.takeException(), isNull);
    });

    testWidgets('非漫游 focus 模式保持原行为', (WidgetTester tester) async {
      await tester.pumpWidget(
        wrap(
          TrailMap(
            mode: TrailMapMode.focus,
            theme: AppThemeMode.light,
            route: _route(),
            walkedMeters: 120,
          ),
        ),
      );
      await tester.pump();
      final TrailMap map = tester.widget<TrailMap>(find.byType(TrailMap));
      expect(map.roamMode, isFalse);
      expect(map.roamZoom, isNull);
      expect(tester.takeException(), isNull);
    });
  });
}
