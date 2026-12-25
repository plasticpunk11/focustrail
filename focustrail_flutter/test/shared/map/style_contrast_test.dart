import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/shared/map/focus_extras.dart';
import 'package:focustrail_flutter/shared/map/style_registry.dart';
import 'package:focustrail_flutter/shared/map/trail_layers.dart';

/// Machado 等（2009）色觉缺陷模拟矩阵，severity = 1.0，作用在**线性** sRGB 上。
const List<List<double>> _deuteranopia = <List<double>>[
  <double>[0.367322, 0.860646, -0.227968],
  <double>[0.280085, 0.672501, 0.047413],
  <double>[-0.011820, 0.042940, 0.968881],
];
const List<List<double>> _protanopia = <List<double>>[
  <double>[0.152286, 1.052583, -0.204868],
  <double>[0.114503, 0.786281, 0.099216],
  <double>[-0.003882, -0.048116, 1.051998],
];
const List<List<double>> _tritanopia = <List<double>>[
  <double>[1.255528, -0.076749, -0.178779],
  <double>[-0.078411, 0.930809, 0.147602],
  <double>[0.004733, 0.691367, 0.303900],
];

double _toLinear(double channel) {
  final double c = channel.clamp(0.0, 1.0);
  return c <= 0.04045
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

double _toSrgb(double linear) {
  final double c = linear.clamp(0.0, 1.0);
  return c <= 0.0031308
      ? c * 12.92
      : 1.055 * math.pow(c, 1 / 2.4).toDouble() - 0.055;
}

/// 在 [matrix] 指定的色觉缺陷下模拟颜色（输出仍是 sRGB）。
Color _simulate(Color color, List<List<double>> matrix) {
  final List<double> v = <double>[
    _toLinear(color.r),
    _toLinear(color.g),
    _toLinear(color.b),
  ];
  final List<double> out = <double>[
    for (final List<double> row in matrix)
      (row[0] * v[0] + row[1] * v[1] + row[2] * v[2]).clamp(0.0, 1.0),
  ];
  return Color.from(
    alpha: 1,
    red: _toSrgb(out[0]),
    green: _toSrgb(out[1]),
    blue: _toSrgb(out[2]),
  );
}

void main() {
  const Color casing = StorybookMapPalette.routeCasing;
  const Color primary = StorybookMapPalette.routePrimary;
  const Color inactive = StorybookMapPalette.routeInactive;
  const Color land = StorybookMapPalette.land;
  const Color ocean = StorybookMapPalette.ocean;

  group('路线非文本对比（WCAG 1.4.11 ≥3:1）', () {
    test('Storybook 走暗墨棕描边，不再是近白描边', () {
      expect(TrailPalette.storybook.routeCasing, casing);
      expect(wcagContrast(casing, land), greaterThanOrEqualTo(3.0));
      expect(wcagContrast(casing, ocean), greaterThanOrEqualTo(3.0));
    });

    test('橙芯 / 未走点线相对描边都 ≥3:1（描边才是可辨识边界）', () {
      expect(wcagContrast(primary, casing), greaterThanOrEqualTo(3.0));
      expect(wcagContrast(inactive, casing), greaterThanOrEqualTo(3.0));
    });

    test('GoMap 回退未受改动（无暗色描边覆盖）', () {
      expect(
        TrailPalette.gomapLight.routeCasing,
        TrailPalette.gomapLight.strokeCasing,
      );
      expect(
        TrailPalette.gomapDark.routeCasing,
        TrailPalette.gomapDark.strokeCasing,
      );
    });
  });

  group('色觉缺陷模拟（Machado 2009）', () {
    const Map<String, List<List<double>>> matrices =
        <String, List<List<double>>>{
          'deuteranopia': _deuteranopia,
          'protanopia': _protanopia,
          'tritanopia': _tritanopia,
        };

    for (final MapEntry<String, List<List<double>>> entry in matrices.entries) {
      test('${entry.key}：描边仍与陆地/海面 ≥3:1，轨迹仍可辨', () {
        final Color simCasing = _simulate(casing, entry.value);
        expect(
          wcagContrast(simCasing, _simulate(land, entry.value)),
          greaterThanOrEqualTo(3.0),
        );
        expect(
          wcagContrast(simCasing, _simulate(ocean, entry.value)),
          greaterThanOrEqualTo(3.0),
        );
        expect(
          wcagContrast(_simulate(primary, entry.value), simCasing),
          greaterThanOrEqualTo(3.0),
        );
        expect(
          wcagContrast(_simulate(inactive, entry.value), simCasing),
          greaterThanOrEqualTo(3.0),
        );
      });
    }

    test('红绿色盲下「已走 vs 未走」颜色不可分 ⇒ 必须靠线型', () {
      final double delta = wcagContrast(
        _simulate(primary, _deuteranopia),
        _simulate(inactive, _deuteranopia),
      );
      expect(delta, lessThan(1.15));
    });
  });

  group('第二编码通道（线型，不依赖颜色）', () {
    test('未走线是虚线、已走线是实线；专注页另有独立线宽', () {
      expect(TrailLineStyle.remainingDash, isNotEmpty);
      expect(TrailLineStyle.solid, isEmpty);
      expect(FocusTrailMetrics.remainingDash, isNotEmpty);
      expect(
        FocusTrailMetrics.remainingDash,
        isNot(TrailLineStyle.remainingDash),
      );
      expect(
        FocusTrailMetrics.remainingWidth,
        isNot(FocusTrailMetrics.walkedWidth),
      );
    });
  });
}
