import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/services/route_progress.dart';

void main() {
  group('routeProgressPct', () {
    test('总里程 <= 0 返回 0（除零保护）', () {
      expect(routeProgressPct(metersEarned: 500, totalMeters: 0), 0);
      expect(routeProgressPct(metersEarned: 500, totalMeters: -1), 0);
    });

    test('正常占比', () {
      expect(routeProgressPct(metersEarned: 250, totalMeters: 1000), 25);
      expect(routeProgressPct(metersEarned: 1000, totalMeters: 1000), 100);
    });

    test('钳制到 0..100', () {
      expect(routeProgressPct(metersEarned: 1500, totalMeters: 1000), 100);
      expect(routeProgressPct(metersEarned: -200, totalMeters: 1000), 0);
    });

    test('同参同数：solo 与 party 公式口径一致', () {
      // solo 结算页原公式：newWalkedMeters / route.totalMeters * 100，clamp 0..100
      // party 结算页原公式：selfRun / route.totalMeters * 100，clamp 0..100
      const double meters = 4321;
      const double total = 10000;
      final double solo = (meters / total * 100).clamp(0.0, 100.0).toDouble();
      final double party = routeProgressPct(
        metersEarned: meters,
        totalMeters: total,
      );
      expect(party, solo);
    });
  });
}
