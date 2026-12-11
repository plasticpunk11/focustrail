import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/shared/painting/elevation_profile_painter.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// 海拔剖面几何与目录数据自洽：
  /// 旧实现与已删除的 legacy Web 原型逐点对拍（golden_expectations.json），
  /// 对拍源头已不存在；改为直接锚定目录原始坐标数据——
  /// 数据被意外改动时 maxEle/minEle/点数必然失配，防护等价。
  test('海拔剖面几何与目录数据一致（全路线 × 4 进度）', () {
    final catalog = loadCatalogFromDisk();
    expect(catalog.routes, isNotEmpty);

    for (final Route route in catalog.routes) {
      final double maxEle = route.coordinates
          .map((point) => point.ele)
          .reduce(math.max);
      final double minEle = route.coordinates
          .map((point) => point.ele)
          .reduce(math.min);

      double? lastWalkedX;
      for (final double fraction in <double>[0.0, 0.25, 0.5, 1.0]) {
        final ElevationProfileGeometry geometry =
            ElevationProfileGeometry.compute(
              route: route,
              walkedMeters: route.totalMeters * fraction,
            );
        expect(geometry.maxEle, closeTo(maxEle, 1e-6), reason: route.id);
        expect(geometry.minEle, closeTo(minEle, 1e-6), reason: route.id);
        expect(
          geometry.points,
          hasLength(route.coordinates.length),
          reason: route.id,
        );
        if (lastWalkedX != null) {
          expect(
            geometry.walkedX,
            greaterThan(lastWalkedX),
            reason: '$route.id @fraction=$fraction 进度前进但 walkedX 未前进',
          );
        }
        lastWalkedX = geometry.walkedX;
      }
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
