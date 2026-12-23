import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/aurora_layer.dart';
import 'package:focustrail_flutter/features/explore/globe/cinematic_tokens.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_projection.dart';
import 'package:focustrail_flutter/features/explore/globe/ring_layer.dart';

void main() {
  const Size size = Size(1440, 900);
  const GlobeCamera camera = GlobeCamera();
  final GlobeProjection projection = GlobeProjection(
    camera: camera,
    size: size,
  );

  group('A3 行星带（ring_cinematic 同式核验）', () {
    test('环平面法线与 Three.js Euler(0.26, 0.14, -0.34) 一致', () {
      final Vec3 n = RingGeometryMath.planeNormal();
      expect(n.x, closeTo(0.3302, 1e-3));
      expect(n.y, closeTo(0.9230, 1e-3));
      expect(n.z, closeTo(0.1974, 1e-3));
    });

    test('环上点投影 → 反算射线 → 射线×环平面命中同一点与径向参数', () {
      const double angle = 1.1;
      const double radius =
          CinematicGlobeTokens.ringInnerRadius +
          0.42 *
              (CinematicGlobeTokens.ringOuterRadius -
                  CinematicGlobeTokens.ringInnerRadius);
      final Vec3 local = Vec3(
        math.cos(angle) * radius,
        0,
        math.sin(angle) * radius,
      );
      const List<double> tilt = CinematicGlobeTokens.ringRotation;
      final Vec3 world = Vec3.applyEulerXyz(local, tilt[0], tilt[1], tilt[2]);
      final Offset? px = projection.project(world);
      expect(px, isNotNull);

      // 与片元同式：rayDir = normalize(right*camX + up*camY - forward)
      final double focal =
          camera.screenRadius(size) *
          math.sqrt(camera.distance * camera.distance - 1.0);
      final double camX = (px!.dx - size.width * 0.5) / focal;
      final double camY = -(px.dy - size.height * 0.5) / focal;
      final Vec3 rayDir =
          (camera.right * camX + camera.up * camY - camera.forward)
              .normalized();
      final hit = RingGeometryMath.rayPlaneHit(rayDir, camera);
      expect(hit, isNotNull);
      expect(hit!.radialT, closeTo(0.42, 1e-4));
      expect((hit.point - world).length, lessThan(1e-3));
    });

    test('远半点投影到屏幕后，射线先穿过地球（逐像素遮挡成立）', () {
      const List<double> tilt = CinematicGlobeTokens.ringRotation;
      Vec3? farOccluded;
      for (var i = 0; i < 72; i++) {
        final double a = i / 72 * math.pi * 2;
        final Vec3 local = Vec3(math.cos(a) * 1.4, 0, math.sin(a) * 1.4);
        final Vec3 w = Vec3.applyEulerXyz(local, tilt[0], tilt[1], tilt[2]);
        if (w.dot(camera.forward) < 0 && projection.occludedByEarth(w)) {
          farOccluded = w;
          break;
        }
      }
      expect(farOccluded, isNotNull, reason: '远半环应有点落在球盘遮挡区');
      final Offset? px = projection.project(farOccluded!);
      expect(px, isNotNull);
      final double focal =
          camera.screenRadius(size) *
          math.sqrt(camera.distance * camera.distance - 1.0);
      final double camX = (px!.dx - size.width * 0.5) / focal;
      final double camY = -(px.dy - size.height * 0.5) / focal;
      final Vec3 rayDir =
          (camera.right * camX + camera.up * camY - camera.forward)
              .normalized();
      final hit = RingGeometryMath.rayPlaneHit(rayDir, camera)!;
      // 射线与地球近交点的参数
      final Vec3 eye = camera.forward * camera.distance;
      final double bq = rayDir.dot(eye);
      final double disc = bq * bq - (eye.dot(eye) - 1.0);
      expect(disc, greaterThan(0));
      final double tEarth = -bq - math.sqrt(disc);
      expect(hit.t, greaterThan(tEarth), reason: '环点在球后 → 片元应丢弃');
      expect(
        (hit.point - farOccluded).length,
        lessThan(1e-3),
        reason: '射线×环平面复原同一点',
      );
    });
  });

  group('A3 极光（aurora_cinematic 磁坐标同式核验）', () {
    final List<List<double>> curtains = <List<double>>[
      CinematicGlobeTokens.auroraCurtain1,
      CinematicGlobeTokens.auroraCurtain2,
      CinematicGlobeTokens.auroraCurtain3,
      CinematicGlobeTokens.auroraCurtain4,
      CinematicGlobeTokens.auroraCurtain5,
      CinematicGlobeTokens.auroraCurtain6,
    ];

    test('6 条帘幕任一 (angle, v) 点经 tilt+spin 变换后可还原磁纬度/经度', () {
      for (final List<double> c in curtains) {
        for (final double angle in <double>[0.0, 1.7, 4.2]) {
          final Vec3 local = AuroraGeometryMath.curtainPoint(
            latDeg: c[0],
            height: c[1],
            wave: c[2],
            seed: c[3],
            angle: angle,
            v: 0.35,
          );
          final mid = AuroraGeometryMath.toMagnetic(
            AuroraGeometryMath.toWorld(local, spin: 0.7),
            spin: 0.7,
          );
          // 磁纬：与帘幕点 y/r 一致；磁经：与输入 angle 一致（跨 ±π 归一）
          final double expectLat = math.asin(
            (local.y / local.length).clamp(-1.0, 1.0),
          );
          expect(mid.lat, closeTo(expectLat, 1e-6));
          double dLon = mid.lon - angle;
          while (dLon > math.pi) {
            dLon -= 2 * math.pi;
          }
          while (dLon < -math.pi) {
            dLon += 2 * math.pi;
          }
          expect(dLon.abs(), lessThan(1e-6));
        }
      }
    });

    test('帘幕点半径落在 1.018–1.183R 极光壳内', () {
      final Vec3 foot = AuroraGeometryMath.curtainPoint(
        latDeg: 70,
        height: 0.165,
        wave: 0.048,
        seed: 0.4,
        angle: 0.3,
        v: 0.0,
      );
      final Vec3 top = AuroraGeometryMath.curtainPoint(
        latDeg: 70,
        height: 0.165,
        wave: 0.048,
        seed: 0.4,
        angle: 0.3,
        v: 1.0,
      );
      expect(foot.length, closeTo(1.018, 1e-6));
      expect(top.length, closeTo(1.018 + 0.165, 1e-6));
    });
  });
}
