import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_projection.dart';

/// L1 数值黄金（V0）：把对拍/取色依赖的几个公式钉成常量。
///
/// 这些量是 ROI 掩码、星点像素尺寸、暗角分桶的共同前提；改了公式
/// 这里的期望值必须同步，否则指标会悄悄失真。
void main() {
  double screenRadiusPx({
    required double height,
    required double distance,
    double fovDegrees = 40,
  }) {
    final double alpha = math.asin(1.0 / distance);
    return height *
        0.5 *
        math.tan(alpha) /
        math.tan(fovDegrees * math.pi / 360.0);
  }

  test('地球盘屏幕半径与对拍工具口径一致', () {
    // 期望值由 tools/globe_compare_metrics.mjs 的 screenRadius 公式独立算出。
    const Map<String, double> expected = <String, double>{
      '900/3.68': 349.105,
      '900/3.05': 429.084,
      '900/2.38': 572.465,
      '844/3.68': 327.383,
      '844/3.05': 402.385,
      '844/2.38': 536.845,
    };
    for (final MapEntry<String, double> entry in expected.entries) {
      final List<String> parts = entry.key.split('/');
      final double height = double.parse(parts[0]);
      final double distance = double.parse(parts[1]);
      final GlobeProjection projection = GlobeProjection(
        camera: GlobeCamera(distance: distance, fov: 40),
        size: Size(1440, height),
      );
      final double radius =
          projection.focal * math.tan(math.asin(1.0 / distance));
      expect(radius, closeTo(entry.value, 0.01), reason: entry.key);
      expect(
        radius,
        closeTo(screenRadiusPx(height: height, distance: distance), 1e-9),
      );
    }
  });

  test('星点世界尺寸换算后屏幕像素等于 quad 像素下限', () {
    // pixel_scale = 2*tan(fov/2)/height；focal = height/2/tan(fov/2)。
    // world = quadPx * pixel_scale * depth，投影像素 = world * focal / depth
    // 应恒等于 quadPx（与 depth/视口无关），这是 B3 星点修复的前提。
    for (final double height in <double>[900, 844]) {
      for (final double fov in <double>[40]) {
        final GlobeProjection projection = GlobeProjection(
          camera: GlobeCamera(distance: 3.68, fov: fov),
          size: Size(1440, height),
        );
        final double pixelScale = 2 * math.tan(fov * math.pi / 360.0) / height;
        for (final double depth in <double>[1, 3.68, 30]) {
          const double quadPx = 2;
          final double world = quadPx * pixelScale * depth;
          final double screenPx = world * projection.focal / depth;
          expect(screenPx, closeTo(quadPx, 1e-9));
        }
      }
    }
  });

  test('暗角公式与 B4 实测分桶一致', () {
    double vigAt(double u, double v) {
      final double x = (u - 0.5) * 1.06;
      final double y = (v - 0.5) * 1.06;
      final double vig = (1 - (x * x + y * y) * 0.18).clamp(0.0, 1.0);
      return 0.66 + (1.0 - 0.66) * vig;
    }

    expect(vigAt(0.5, 0.5), closeTo(1.0, 1e-9));
    expect(vigAt(0.0, 0.0), closeTo(0.965618, 1e-6));
    expect(vigAt(1.0, 1.0), closeTo(0.965618, 1e-6));
    // B4 角落实测 0.9579（含 tone map/sRGB），与公式期望同量级。
    expect(vigAt(0.0, 0.0) - 0.9579, lessThan(0.01));
  });

  test('尘粒开普勒差速与参考公式一致（B6 顶点阶段口径）', () {
    // 参考 createKeplerianDustBelt：omega = 0.032 / radius^1.5，
    // theta = angle + t * omega；dust.fmat 顶点阶段按同一公式复算。
    double omega(double radius) => 0.032 / math.pow(math.max(radius, 0.5), 1.5);
    double x(double radius, double angle, double t) =>
        math.cos(angle + t * omega(radius)) * radius;
    double z(double radius, double angle, double t) =>
        math.sin(angle + t * omega(radius)) * radius;

    const double radius = 1.4;
    const double angle = 0.7;
    expect(x(radius, angle, 0), closeTo(math.cos(angle) * radius, 1e-12));
    expect(z(radius, angle, 0), closeTo(math.sin(angle) * radius, 1e-12));
    // t=10 s 时的角位移：omega(1.4) * 10 ≈ 0.193178 rad。
    expect(omega(radius) * 10, closeTo(0.193178, 1e-6));
    expect(x(radius, angle, 10), closeTo(0.877715, 1e-6));
  });
}
