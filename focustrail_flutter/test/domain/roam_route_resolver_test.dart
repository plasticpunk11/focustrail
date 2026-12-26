import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/roam_route_resolver.dart';
import 'package:focustrail_flutter/domain/services/roam_walk_generator.dart';

import '../support/roam_fixtures.dart';

void main() {
  group('RoamRouteResolver.parse', () {
    test('解析 roam:<placeId>:<seed>', () {
      expect(
        RoamRouteResolver.parse('roam:paris:abc123'),
        const RoamRouteRef(placeId: 'paris', seed: 'abc123'),
      );
      expect(
        RoamRouteResolver.parse('roam:kyoto:seed:with:colon'),
        const RoamRouteRef(placeId: 'kyoto', seed: 'seed:with:colon'),
      );
      expect(
        RoamRouteResolver.buildRouteId(placeId: 'paris', seed: 'abc123'),
        'roam:paris:abc123',
      );
    });

    test('非法 routeId 返回 null', () {
      expect(RoamRouteResolver.parse('paris:abc'), isNull);
      expect(RoamRouteResolver.parse('roam:paris'), isNull);
      expect(RoamRouteResolver.parse('roam::abc'), isNull);
      expect(RoamRouteResolver.parse('roam:paris:'), isNull);
      expect(RoamRouteResolver.parse(''), isNull);
    });
  });

  group('RoamRouteResolver.buildRoute', () {
    test('合成 Route 字段与漫游路线对齐', () {
      final RoamPlace place = testRoamPlace();
      final RoamRoute roamRoute = const RoamWalkGenerator().generate(
        place: place,
        graph: testRoamGraph(),
        seed: 'resolve',
        targetM: 300,
      );
      final Route route = RoamRouteResolver.buildRoute(
        place: place,
        route: roamRoute,
      );
      expect(route.id, roamRoute.id);
      expect(route.name, '测试 · 漫游');
      expect(route.englishName, 'Test · Roam');
      expect(route.region, place.region);
      expect(route.country, place.country);
      expect(route.countryCode, place.countryCode);
      expect(route.mountainRange, '');
      expect(route.themes, place.tags);
      expect(route.difficulty, 1);
      expect(route.distanceKm, closeTo(roamRoute.distanceM / 1000, 1e-9));
      expect(route.totalMeters, closeTo(roamRoute.distanceM, 1e-6));
      expect(route.elevationGainM, 0);
      expect(route.daysSuggested, 1);
      expect(route.coverImage, place.coverAsset);
      expect(route.priceType, RoutePriceType.free);
      expect(route.intro, place.blurb);
      expect(route.bestSeason, place.bestTime);
      expect(route.disclaimer, '');
      expect(route.coordinates, roamRoute.coordinates);
      expect(route.milestones, isEmpty);
    });

    test('真实地点也能合成 Route', () {
      final RoamPlace place = loadRoamPlacesFromDisk().first;
      final RoamRoute roamRoute = const RoamWalkGenerator().generate(
        place: place,
        graph: loadRoamGraphFromDisk(place),
        seed: 'real-resolve',
        targetM: 500,
      );
      final Route route = RoamRouteResolver.buildRoute(
        place: place,
        route: roamRoute,
      );
      expect(route.id, 'roam:${place.id}:real-resolve');
      expect(route.coordinates, isNotEmpty);
      expect(route.milestones, isEmpty);
      expect(route.totalMeters, closeTo(roamRoute.distanceM, 1e-6));
    });
  });
}
