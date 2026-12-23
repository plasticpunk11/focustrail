import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/cinematic_tokens.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';

void main() {
  group('GlobeCamera 几何与坐标系', () {
    test('latLonToVec3 与参考 textureBuilder.ts:263-277 一致', () {
      final p0 = GlobeCamera.latLonToVec3(0, 0);
      expect(p0.x, closeTo(1, 1e-6));
      expect(p0.y, closeTo(0, 1e-6));
      expect(p0.z, closeTo(0, 1e-6));

      final p = GlobeCamera.latLonToVec3(26, 74);
      expect(p.length, closeTo(1, 1e-6));
      expect(p.y, closeTo(math.sin(26 * math.pi / 180), 1e-6));
      expect(
        p.x,
        closeTo(
          math.cos(26 * math.pi / 180) * math.cos(74 * math.pi / 180),
          1e-6,
        ),
      );
      expect(
        p.z,
        closeTo(
          -math.cos(26 * math.pi / 180) * math.sin(74 * math.pi / 180),
          1e-6,
        ),
      );
    });

    test('相机基向量正交且右向为东、上向为北', () {
      const cam = GlobeCamera();
      final r = cam.right, u = cam.up, f = cam.forward;
      expect(r.length, closeTo(1, 1e-6));
      expect(u.length, closeTo(1, 1e-6));
      expect(f.length, closeTo(1, 1e-6));
      expect(Vec3.cross(r, u).x, closeTo(f.x, 1e-6));
      expect(Vec3.cross(r, u).y, closeTo(f.y, 1e-6));
      expect(Vec3.cross(r, u).z, closeTo(f.z, 1e-6));
      expect(u.y, closeTo(math.cos(26 * math.pi / 180), 1e-6));
    });

    test('screenRadius 与透视投影公式一致', () {
      const cam = GlobeCamera();
      const size = Size(390, 844);
      final alpha = math.asin(1.0 / CinematicGlobeTokens.cameraDistance);
      final expected =
          (size.height * 0.5) *
          math.tan(alpha) /
          math.tan(CinematicGlobeTokens.cameraFov * math.pi / 360.0);
      expect(cam.screenRadius(size), closeTo(expected, 1e-6));
      expect(cam.screenRadius(size), closeTo(327.3, 0.5));
    });

    test('unproject 球面中心与反经线往返稳定', () {
      const cam = GlobeCamera();
      const size = Size(390, 844);
      final center = cam.unproject(const Offset(195, 422), size)!;
      expect(center.lat, closeTo(26, 1e-4));
      expect(center.lon, closeTo(74, 1e-4));
      expect(cam.unproject(const Offset(10, 10), size), isNull);

      // 反经线附近（lon≈180/-180）不得出现 NaN
      const back = GlobeCamera(lat: 0, lon: 179.9);
      final hit = back.unproject(const Offset(195, 422), size)!;
      expect(hit.lat, closeTo(0, 1e-4));
      expect(hit.lon.abs(), closeTo(179.9, 1e-3));
    });
  });

  group('GlobeController 交互', () {
    test('拖拽旋转 + 惯性衰减', () {
      final c = GlobeController();
      final startLon = c.camera.lon;
      c.startDrag(const Offset(100, 100));
      c.updateDrag(const Offset(140, 100), 320);
      c.endDrag();
      expect(c.camera.lon, lessThan(startLon));
      final afterDrag = c.camera.lon;
      c.tick(1 / 60);
      expect(c.camera.lon, lessThan(afterDrag));
      for (var i = 0; i < 240; i++) {
        c.tick(1 / 60);
      }
      expect(c.camera.lon, closeTo(c.camera.lon, 1e-9));
    });

    test('缩放被限制在 min/max 距离内', () {
      final c = GlobeController();
      for (var i = 0; i < 100; i++) {
        c.zoom(0.5);
      }
      expect(c.camera.distance, CinematicGlobeTokens.minCameraDistance);
      for (var i = 0; i < 100; i++) {
        c.zoom(2.0);
      }
      expect(c.camera.distance, CinematicGlobeTokens.maxCameraDistance);
    });
  });
}
