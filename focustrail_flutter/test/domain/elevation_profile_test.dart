import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/shared/painting/elevation_profile_painter.dart';

import '../helpers/catalog_fixture.dart';

void expectJson(Object? actual, Object? expected, String path) {
  if (expected is num) {
    expect(actual, isA<num>(), reason: path);
    expect(
      (actual! as num).toDouble(),
      closeTo(expected.toDouble(), 1e-6),
      reason: path,
    );
    return;
  }
  if (expected is List) {
    final List<Object?> actualList = (actual! as List<Object?>);
    expect(actualList.length, expected.length, reason: path);
    for (int i = 0; i < expected.length; i += 1) {
      expectJson(actualList[i], expected[i], '$path[$i]');
    }
    return;
  }
  if (expected is Map) {
    final Map<String, dynamic> actualMap = actual! as Map<String, dynamic>;
    final Map<String, dynamic> expectedMap = expected.cast<String, dynamic>();
    for (final String key in expectedMap.keys) {
      expectJson(actualMap[key], expectedMap[key], '$path.$key');
    }
    return;
  }
  expect(actual, expected, reason: path);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Map<String, dynamic> fixture =
      jsonDecode(
            File('test/fixtures/golden_expectations.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
  final List<dynamic> cases = fixture['elevation'] as List<dynamic>;

  test('海拔剖面与 Web SVG 几何逐点一致（10 路线 × 4 进度）', () {
    final catalog = loadCatalogFromDisk();
    expect(cases, hasLength(40));

    for (final dynamic raw in cases) {
      final Map<String, dynamic> item = raw as Map<String, dynamic>;
      final Route route = catalog.requireRoute(item['routeId'] as String);
      final ElevationProfileGeometry geometry =
          ElevationProfileGeometry.compute(
            route: route,
            walkedMeters: (item['walkedMeters'] as num).toDouble(),
          );
      expectJson(
        geometry.toJson(),
        item['expected'],
        'elevation.${item['routeId']}@${item['walkedMeters']}',
      );
    }
  });

  test('海拔剖面几何不变量', () {
    final catalog = loadCatalogFromDisk();
    for (final Route route in catalog.routes) {
      for (final double walked in <double>[
        0,
        route.totalMeters * 0.37,
        route.totalMeters,
      ]) {
        final ElevationProfileGeometry geometry =
            ElevationProfileGeometry.compute(
              route: route,
              walkedMeters: walked,
            );
        expect(geometry.points, hasLength(route.coordinates.length));
        for (int i = 1; i < geometry.points.length; i += 1) {
          expect(
            geometry.points[i].dx,
            greaterThanOrEqualTo(geometry.points[i - 1].dx - 1e-9),
            reason: route.id,
          );
        }
        expect(geometry.walkedX, greaterThanOrEqualTo(12 - 1e-9));
        expect(geometry.walkedX, lessThanOrEqualTo(320 - 12 + 1e-9));
        expect(geometry.maxEle, greaterThanOrEqualTo(geometry.minEle));
        expect(geometry.milestones, hasLength(route.milestones.length));
      }
    }
  });
}
