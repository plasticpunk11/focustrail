import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/track_geometry.dart';

void main() {
  group('densifyTrack', () {
    // 一条带明显拐点的折线（近似武功山穿越的“先东北、再折向北”形态）。
    const List<LatLngPoint> sparse = <LatLngPoint>[
      LatLngPoint(lat: 27.10, lng: 114.10, ele: 500),
      LatLngPoint(lat: 27.30, lng: 114.40, ele: 1200),
      LatLngPoint(lat: 27.70, lng: 114.45, ele: 1900),
      LatLngPoint(lat: 28.00, lng: 114.20, ele: 1500),
    ];

    test('端点严格保留，点数按 segmentsPerLeg 加密', () {
      final List<LatLngPoint> dense = densifyTrack(sparse, segmentsPerLeg: 10);
      expect(dense.length, (sparse.length - 1) * 10 + 1);
      expect(dense.first.lat, sparse.first.lat);
      expect(dense.first.lng, sparse.first.lng);
      expect(dense.first.ele, sparse.first.ele);
      expect(dense.last.lat, sparse.last.lat);
      expect(dense.last.lng, sparse.last.lng);
      expect(dense.last.ele, sparse.last.ele);
    });

    test('原始点在加密结果中仍可定位（里程锚点不漂移）', () {
      const int k = 8;
      final List<LatLngPoint> dense = densifyTrack(sparse, segmentsPerLeg: k);
      for (int i = 0; i < sparse.length; i += 1) {
        final LatLngPoint anchor = sparse[i];
        final LatLngPoint at = dense[i * k];
        expect(at.lat, closeTo(anchor.lat, 1e-9));
        expect(at.lng, closeTo(anchor.lng, 1e-9));
        expect(at.ele, closeTo(anchor.ele, 1e-9));
      }
    });

    test('里程归一化后总里程等于官方 distanceKm（几何与里程解耦）', () {
      const double officialKm = 24.6;
      final List<LatLngPoint> dense = densifyTrack(sparse, segmentsPerLeg: 10);
      final CumulativeTrack track = buildCumulativeTrack(dense, officialKm);
      expect(track.cumMeters.last, closeTo(officialKm * 1000, 1e-6));
      // 累计里程单调递增。
      for (int i = 1; i < track.cumMeters.length; i += 1) {
        expect(
          track.cumMeters[i],
          greaterThanOrEqualTo(track.cumMeters[i - 1]),
        );
      }
    });

    test('朝向在拐点处连续（相邻采样方位角跳变远小于原始折线）', () {
      const double officialKm = 24.6;
      final CumulativeTrack raw = buildCumulativeTrack(sparse, officialKm);
      final CumulativeTrack dense = buildCumulativeTrack(
        densifyTrack(sparse, segmentsPerLeg: 12),
        officialKm,
      );

      double maxStepJitter(CumulativeTrack t) {
        double maxJump = 0;
        double? prev;
        // 每 50m 采样一次方位角，比较相邻采样的最小环形差。
        for (double m = 0; m <= t.cumMeters.last; m += 50) {
          final double b = computeForwardBearing(t, m);
          if (prev != null) {
            final double diff = (b - prev).abs();
            final double ring = math.min(diff, 360 - diff);
            maxJump = math.max(maxJump, ring);
          }
          prev = b;
        }
        return maxJump;
      }

      // 稀疏折线在拐点处会有大角度突跳；插值后应显著平滑。
      expect(maxStepJitter(dense), lessThan(maxStepJitter(raw)));
      // 插值后每 50m 的方位角跳变应很小（方向是“流”不是“跳”）。
      expect(maxStepJitter(dense), lessThan(12));
    });

    test('退化输入：点数 < 2 或 segmentsPerLeg <= 1 时原样返回', () {
      const List<LatLngPoint> one = <LatLngPoint>[
        LatLngPoint(lat: 1, lng: 2, ele: 3),
      ];
      expect(densifyTrack(one).length, 1);
      expect(densifyTrack(one).first.lat, 1);
      for (final int k in <int>[1, 0, -1]) {
        final List<LatLngPoint> out = densifyTrack(sparse, segmentsPerLeg: k);
        expect(out.length, sparse.length);
        for (int i = 0; i < sparse.length; i += 1) {
          expect(out[i].lat, sparse[i].lat);
          expect(out[i].lng, sparse[i].lng);
          expect(out[i].ele, sparse[i].ele);
        }
      }
    });
  });

  group('isDenseTrack', () {
    test('点位不足或存在 >60m 长段时返回 false', () {
      const List<LatLngPoint> one = <LatLngPoint>[
        LatLngPoint(lat: 27.1, lng: 114.1, ele: 500),
      ];
      expect(isDenseTrack(one, 10), isFalse);

      const List<LatLngPoint> sparse = <LatLngPoint>[
        LatLngPoint(lat: 27.10, lng: 114.10, ele: 500),
        LatLngPoint(lat: 27.30, lng: 114.40, ele: 1200),
      ];
      expect(isDenseTrack(sparse, 40), isFalse);
    });

    test('真实重建轨迹（点距 ≤60m）返回 true，不做 Catmull-Rom 加密', () {
      const double stepDeg = 0.0005; // 约 55m
      final List<LatLngPoint> dense = List<LatLngPoint>.generate(
        40,
        (int i) => LatLngPoint(
          lat: 27.0 + i * stepDeg,
          lng: 114.0,
          ele: 1000 + i.toDouble(),
        ),
      );
      expect(isDenseTrack(dense, 2.2), isTrue);
    });

    test('点数达到 里程×15 预算时亦视为足够密', () {
      final List<LatLngPoint> pts = List<LatLngPoint>.generate(
        160,
        (int i) => LatLngPoint(lat: 27.0 + i * 0.001, lng: 114.0, ele: 1000),
      );
      expect(isDenseTrack(pts, 10), isTrue);
    });
  });
}
