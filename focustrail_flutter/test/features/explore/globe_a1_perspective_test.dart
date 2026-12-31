import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_projection.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_texture_tier.dart';

void main() {
  const GlobeCamera camera = GlobeCamera();
  const Size desktop = Size(1440, 900);
  const Size mobile = Size(390, 844);

  group('A1 透视射线-球求交', () {
    test('像素 → 射线 → 球面 → 重投影闭合（桌面/手机、含球缘）', () {
      for (final Size size in <Size>[desktop, mobile]) {
        final projection = GlobeProjection(camera: camera, size: size);
        final center = projection.center;
        final r = camera.screenRadius(size);
        for (final double fy in <double>[-0.95, -0.5, 0.0, 0.4, 0.9]) {
          for (final double fx in <double>[-0.98, -0.6, 0.0, 0.55, 0.95]) {
            if (fx * fx + fy * fy > 0.97) continue; // 球盘外不参与
            final pixel = center + Offset(fx * r, fy * r);
            final hit = projection.rayForPixel(pixel);
            expect(hit, isNotNull, reason: '$size $pixel');
            final back = projection.project(hit!.normal);
            expect(back, isNotNull);
            expect((back! - pixel).distance, lessThan(0.01));
          }
        }
      }
    });

    test('5 个特征点经纬度往返 ≤0.01°（避开球缘奇异区）', () {
      final projection = GlobeProjection(camera: camera, size: desktop);
      // 与相机轴夹角均 <60°；75° 以上的球缘像素对亚像素误差极敏感，
      // 用上面的「像素→射线→重投影」闭合测试覆盖。
      const points = <(double, double)>[
        (0, 60), // 赤道 60°E
        (0, 120), // 赤道 120°E
        (20, 110), // 南海—中南半岛
        (40, 70), // 中亚
        (-10, 90), // 印度洋东部
      ];
      for (final (lat, lon) in points) {
        final p = projection.project(GlobeCamera.latLonToVec3(lat, lon));
        expect(p, isNotNull, reason: 'lat $lat lon $lon 应可见');
        final hit = camera.unproject(p!, desktop);
        expect(hit, isNotNull);
        expect(hit!.lat, closeTo(lat, 0.01), reason: 'lat $lat lon $lon');
        // 反经线附近才比较 ±180；这里都远离 ±180。
        expect(hit.lon, closeTo(lon, 0.01), reason: 'lat $lat lon $lon');
      }
    });

    test('正交近似在 0.9R 处重投影偏差远大于 3px（改透视的依据）', () {
      final projection = GlobeProjection(camera: camera, size: desktop);
      final r = camera.screenRadius(desktop);
      final pixel = projection.center + Offset(0.9 * r, 0);
      final hit = projection.rayForPixel(pixel)!;

      // 旧实现把屏幕 p 直接当球面法线：p=(0.9,0)。
      final orthoNormal =
          (camera.right * 0.9 + camera.forward * math.sqrt(1 - 0.9 * 0.9))
              .normalized();
      final orthoPixel = projection.project(orthoNormal)!;
      expect((orthoPixel - pixel).distance, greaterThan(3.0));

      // 透视求交后同一像素的法线对应的屏幕位置必须回到该像素。
      final perspPixel = projection.project(hit.normal)!;
      expect((perspPixel - pixel).distance, lessThan(0.01));
    });
  });

  group('A1 纹理分档', () {
    test('桌面大屏走高配 4K，移动/小屏走中配 2K', () {
      expect(
        GlobeTextureTiers.resolveTier(desktop: true, physicalShortSide: 900),
        GlobeTextureTier.high,
      );
      expect(
        GlobeTextureTiers.resolveTier(desktop: true, physicalShortSide: 699),
        GlobeTextureTier.medium,
      );
      expect(
        GlobeTextureTiers.resolveTier(desktop: false, physicalShortSide: 1440),
        GlobeTextureTier.medium,
      );
      expect(
        GlobeTextureTiers.resolveTier(
          desktop: true,
          physicalShortSide: 900,
          override: GlobeTextureTier.medium,
        ),
        GlobeTextureTier.medium,
      );
    });
  });
}
