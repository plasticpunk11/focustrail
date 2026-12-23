import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_projection.dart';

void main() {
  group('Vec3.applyEulerXyz', () {
    test('matches Three.js Euler XYZ for ring tilt', () {
      final Vec3 n = Vec3.applyEulerXyz(const Vec3(0, 1, 0), 0.26, 0.14, -0.34);
      expect(n.x, closeTo(0.3302, 1e-3));
      expect(n.y, closeTo(0.9230, 1e-3));
      expect(n.z, closeTo(0.1974, 1e-3));
    });

    test('matches Three.js Euler XYZ for aurora tilt', () {
      final Vec3 n = Vec3.applyEulerXyz(const Vec3(0, 1, 0), 0.09, 0, 0.20);
      expect(n.x, closeTo(-0.1987, 1e-3));
      expect(n.y, closeTo(0.9761, 1e-3));
      expect(n.z, closeTo(0.0881, 1e-3));
    });
  });

  group('GlobeProjection', () {
    const GlobeCamera camera = GlobeCamera();
    const Size size = Size(1440, 900);
    final GlobeProjection projection = GlobeProjection(
      camera: camera,
      size: size,
    );

    test('globe center projects to screen center', () {
      final Offset? p = projection.project(const Vec3(0, 0, 0));
      expect(p, isNotNull);
      expect(p!.dx, closeTo(720, 1e-6));
      expect(p.dy, closeTo(450, 1e-6));
    });

    test('screen radius matches analytic silhouette', () {
      expect(camera.screenRadius(size), closeTo(348.9, 0.5));
      final double r = camera.screenRadius(size);
      final Vec3 edge = camera.forward * 1.0;
      final Offset? edgeP = projection.project(edge);
      expect(edgeP, isNotNull);
      expect(edgeP!.dx, closeTo(720, 1e-6));
      expect(edgeP.dy, closeTo(450, 1e-6));
      // 轮廓点满足 dot(p, forward) = 1/distance（视线与球面相切）
      final double t = 1.0 / camera.distance;
      final Vec3 limb =
          camera.forward * t + camera.right * math.sqrt(1 - t * t);
      final Offset? limbP = projection.project(limb);
      expect(limbP, isNotNull);
      expect((limbP! - const Offset(720, 450)).distance, closeTo(r, 1.0));
    });

    test('far-side point is occluded, near-side point is not', () {
      final Vec3 far = camera.forward * -1.4;
      final Vec3 near = camera.forward * 1.4;
      expect(projection.occludedByEarth(far), isTrue);
      expect(projection.occludedByEarth(near), isFalse);
    });

    test('earth shadow is lit on sun side and umbra on far side', () {
      final Vec3 sun = camera.sunDirection;
      final ({double shadow, double refract}) lit = GlobeProjection.earthShadow(
        sun,
        sun,
      );
      expect(lit.shadow, 1.0);
      final ({double shadow, double refract}) umbra =
          GlobeProjection.earthShadow(sun * -1.2, sun);
      expect(umbra.shadow, lessThan(0.05));
      expect(umbra.refract, greaterThan(0.0));
    });
  });
}
