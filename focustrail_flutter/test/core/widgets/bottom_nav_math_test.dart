import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav_math.dart';

void main() {
  group('bottomNavPresence', () {
    test('整数位置只有选中槽位为 1，其余为 0', () {
      expect(bottomNavPresence(0, 0), 1);
      expect(bottomNavPresence(1, 0), 0);
      expect(bottomNavPresence(2, 0), 0);
    });

    test('相邻槽位线性过渡，其余保持 0', () {
      expect(bottomNavPresence(1, 1.25), closeTo(0.75, 1e-9));
      expect(bottomNavPresence(2, 1.25), closeTo(0.25, 1e-9));
      expect(bottomNavPresence(0, 1.25), 0);
      expect(bottomNavPresence(4, 1.25), 0);
    });

    test('越界位置被夹到 [0,1]', () {
      expect(bottomNavPresence(0, -3), 0);
      expect(bottomNavPresence(0, 3), 0);
      expect(bottomNavPresence(1, 1.5), closeTo(0.5, 1e-9));
    });
  });

  group('computeBottomNavMetrics', () {
    test('选中项宽度为未选中项的 1.4 倍，且宽度总和等于可用宽度', () {
      final BottomNavMetrics m = computeBottomNavMetrics(
        count: 5,
        availableWidth: 350,
        pos: 2,
      );
      expect(
        m.widths.reduce((double a, double b) => a + b),
        closeTo(350, 1e-9),
      );
      expect(m.widths[2] / m.widths[0], closeTo(bottomNavActiveWeight, 1e-9));
      expect(m.pillLeft, closeTo(m.lefts[2], 1e-9));
      expect(m.pillWidth, closeTo(m.widths[2], 1e-9));
    });

    test('槽位左偏移连续且首项为 0', () {
      final BottomNavMetrics m = computeBottomNavMetrics(
        count: 5,
        availableWidth: 390,
        pos: 1.5,
      );
      expect(m.lefts.first, 0);
      for (int i = 1; i < m.lefts.length; i++) {
        expect(m.lefts[i], closeTo(m.lefts[i - 1] + m.widths[i - 1], 1e-9));
      }
    });

    test('胶囊在相邻槽位间同时插值左偏移与宽度', () {
      final BottomNavMetrics mid = computeBottomNavMetrics(
        count: 5,
        availableWidth: 390,
        pos: 1.5,
      );
      expect(mid.pillLeft, closeTo((mid.lefts[1] + mid.lefts[2]) / 2, 1e-9));
      expect(mid.pillWidth, closeTo((mid.widths[1] + mid.widths[2]) / 2, 1e-9));
      expect(mid.pillLeft, greaterThan(mid.lefts[1]));
      expect(mid.pillLeft, lessThan(mid.lefts[2]));
    });

    test('位置越界时胶囊夹在首尾槽位，不抛异常', () {
      final BottomNavMetrics m = computeBottomNavMetrics(
        count: 5,
        availableWidth: 390,
        pos: 99,
      );
      expect(m.pillLeft, closeTo(m.lefts.last, 1e-9));
      expect(m.pillWidth, closeTo(m.widths.last, 1e-9));
    });

    test('权重之和恒为 槽位数 + (权重-1)（切换中总宽不呼吸）', () {
      for (final double pos in <double>[0, 0.3, 1.5, 2.75, 4]) {
        final BottomNavMetrics m = computeBottomNavMetrics(
          count: 5,
          availableWidth: 300,
          pos: pos,
        );
        expect(
          m.weights.reduce((double a, double b) => a + b),
          closeTo(5 + (bottomNavActiveWeight - 1), 1e-9),
        );
      }
    });
  });

  group('派生视觉量', () {
    test('reveal 在 0.18 之前为 0，1 处为 1', () {
      expect(bottomNavReveal(0), 0);
      expect(bottomNavReveal(0.18), closeTo(0, 1e-9));
      expect(bottomNavReveal(1), closeTo(1, 1e-9));
      expect(bottomNavReveal(0.5), greaterThan(0));
      expect(bottomNavReveal(0.5), lessThan(1));
    });

    test('图标不透明度随选中存在感与交互态变化（非激活 ≥0.80）', () {
      expect(bottomNavIconOpacity(0), closeTo(0.80, 1e-9));
      expect(bottomNavIconOpacity(0, interacting: true), closeTo(0.92, 1e-9));
      expect(bottomNavIconOpacity(1), closeTo(1, 1e-9));
      expect(bottomNavIconOpacity(1, interacting: true), closeTo(1, 1e-9));
    });

    test('图标缩放最多 +3%', () {
      expect(bottomNavIconScale(0), 1);
      expect(bottomNavIconScale(1), closeTo(1.03, 1e-9));
      expect(bottomNavIconScale(5), closeTo(1.03, 1e-9));
    });

    test('文字最大宽度空间不足时夹到 0', () {
      expect(
        bottomNavLabelMaxWidth(
          200,
          iconSize: 24,
          itemPaddingH: 6,
          labelMaxWidth: 80,
        ),
        80,
      );
      expect(
        bottomNavLabelMaxWidth(
          40,
          iconSize: 24,
          itemPaddingH: 6,
          labelMaxWidth: 80,
        ),
        0,
      );
      expect(
        bottomNavLabelMaxWidth(
          70,
          iconSize: 24,
          itemPaddingH: 6,
          labelMaxWidth: 80,
        ),
        closeTo(70 - 24 - 12 - 12, 1e-9),
      );
    });
  });
}
