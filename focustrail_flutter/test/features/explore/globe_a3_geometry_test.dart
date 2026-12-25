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

    group('A3 返工：极光帘幕面求交（aurora_cinematic 同式核验）', () {
      const GlobeCamera auroraCam = GlobeCamera(
        lat: 68,
        lon: 18,
        distance: 2.38,
      );
      final Vec3 eye = auroraCam.forward * auroraCam.distance;
      const double spin = 0.7;

      AuroraCurtain curtainOf(List<double> c) =>
          AuroraCurtain(latDeg: c[0], height: c[1], wave: c[2], seed: c[3]);

      test('帘幕面上的点可被同式射线求交复原（6 条帘幕）', () {
        for (final List<double> raw in curtains) {
          final AuroraCurtain c = curtainOf(raw);
          for (final double angle in <double>[0.0, 1.1, 2.7, 4.6]) {
            for (final double v in <double>[0.12, 0.45, 0.82]) {
              for (final double time in <double>[0.0, 3.4, 11.0]) {
                final Vec3 local = AuroraSurfaceMath.pointLocal(
                  c,
                  angle,
                  v,
                  time,
                );
                final Vec3 world = AuroraGeometryMath.toWorld(
                  local,
                  spin: spin,
                );
                final Vec3 dir = (world - eye).normalized();
                final double tPoint = (world - eye).length;
                final List<double> hits = AuroraSurfaceMath.intersect(
                  eye: eye,
                  dir: dir,
                  c: c,
                  spin: spin,
                  time: time,
                );
                expect(
                  hits,
                  isNotEmpty,
                  reason: 'lat=${c.latDeg} angle=$angle v=$v t=$time',
                );
                // 逐命中自检：命中点必须真的落在面上（|F| 小）且在壳内
                for (final double t in hits) {
                  final Vec3 hp = eye + dir * t;
                  expect(
                    AuroraSurfaceMath.fAt(hp, c, spin, time).abs(),
                    lessThan(5e-3),
                    reason: 'lat=${c.latDeg} angle=$angle v=$v t=$time hit=$t',
                  );
                  expect(
                    hp.length,
                    inInclusiveRange(1.018, 1.018 + c.height + 1e-6),
                  );
                }
                // 只有「单一横穿」才要求精确复原；掠射/折面窄缝处只要求落在面附近
                var crossings = 0;
                double prevF = AuroraSurfaceMath.fAt(
                  eye + dir * (tPoint - 0.02),
                  c,
                  spin,
                  time,
                );
                for (var i = 1; i <= 20; i++) {
                  final double tt = tPoint - 0.02 + 0.002 * i;
                  final double fv = AuroraSurfaceMath.fAt(
                    eye + dir * tt,
                    c,
                    spin,
                    time,
                  );
                  if (prevF * fv < 0) crossings++;
                  prevF = fv;
                }
                if (crossings == 1) {
                  expect(
                    hits.any(
                      (double t) => (eye + dir * t - world).length < 3e-3,
                    ),
                    isTrue,
                    reason:
                        'lat=${c.latDeg} angle=$angle v=$v t=$time '
                        'hits=$hits tPoint=$tPoint',
                  );
                }
              }
            }
          }
        }
      });

      test('命中点的半径落在 1.018–(1.018+h)R，且 v 可由半径反解', () {
        final AuroraCurtain c = curtainOf(CinematicGlobeTokens.auroraCurtain1);
        final Vec3 world = AuroraGeometryMath.toWorld(
          AuroraSurfaceMath.pointLocal(c, 1.9, 0.6, 2.0),
          spin: spin,
        );
        final Vec3 dir = (world - eye).normalized();
        final List<double> hits = AuroraSurfaceMath.intersect(
          eye: eye,
          dir: dir,
          c: c,
          spin: spin,
          time: 2.0,
        );
        expect(hits, isNotEmpty);
        for (final double t in hits) {
          final Vec3 p = eye + dir * t;
          expect(p.length, inInclusiveRange(1.018, 1.018 + c.height + 1e-6));
          final double v = AuroraSurfaceMath.vFromRadius(p.length, c.height);
          expect(v, inInclusiveRange(0.0, 1.0));
        }
      });

      test('折面区域存在同一条射线的多次穿越（层次来源）', () {
        var maxHits = 0;
        final AuroraCurtain c = curtainOf(CinematicGlobeTokens.auroraCurtain2);
        for (var i = 0; i < 180; i++) {
          final double a = i / 180.0 * math.pi * 2.0;
          final Vec3 target = AuroraGeometryMath.toWorld(
            AuroraSurfaceMath.pointLocal(c, a, 0.55, 4.0),
            spin: spin,
          );
          final Vec3 d = (target - eye).normalized();
          final int n = AuroraSurfaceMath.intersect(
            eye: eye,
            dir: d,
            c: c,
            spin: spin,
            time: 4.0,
          ).length;
          if (n > maxHits) maxHits = n;
        }
        expect(maxHits, greaterThanOrEqualTo(2), reason: '折面应有多次穿越');
      });
    });
  });
}
