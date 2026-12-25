import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_dissolve.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_transition.dart';

/// 期望值全部来自参考公式（`mapPalette.ts:147-175`）的直接计算：
/// `z = log2(2π·cosφ·h / (1024·(d−1)·tan(fov/2)))`。
void main() {
  const GlobeTransitionModel desktop = GlobeTransitionModel(
    viewportHeight: 900,
    viewportWidth: 1440,
    lat: 26,
  );

  group('参考尺度公式', () {
    test('首屏距离保留 3.68，fitZoom 与参考一致', () {
      expect(desktop.initialDistance, closeTo(3.68, 1e-9));
      expect(desktop.fitZoom, closeTo(2.347, 0.002));
      // 旧轮廓半径公式为 1.945，新公式与参考差约 +0.40 zoom。
      expect(desktop.fitZoom, greaterThan(1.945));
    });

    test('zoom ↔ distance 往返一致（夹取范围内）', () {
      for (final double d in <double>[1.5, 2.4, 2.705, 3.68, 5.0, 6.0]) {
        final double z = desktop.zoomForDistance(d);
        expect(desktop.distanceForZoom(z), closeTo(d, 1e-9));
      }
    });

    test('窄视口被整球适配拉远并撞到最大距离', () {
      const GlobeTransitionModel phone = GlobeTransitionModel(
        viewportHeight: 844,
        viewportWidth: 390,
        lat: 26,
        dayTextureWidth: 2048,
      );
      expect(phone.fitDistance, closeTo(6.2, 1e-9));
      expect(phone.initialDistance, closeTo(6.2, 1e-9));
      expect(phone.fitZoom, closeTo(1.298, 0.002));
    });

    test('纬度越高同一距离的 zoom 越大（cosφ 修正）', () {
      const GlobeTransitionModel equator = GlobeTransitionModel(
        viewportHeight: 900,
        viewportWidth: 1440,
        lat: 0,
      );
      expect(desktop.fitZoom, lessThan(equator.fitZoom));
    });

    test('实时纬度：copyWithLat 与直接构造一致（lat=60 偏差可复现）', () {
      final GlobeTransitionModel lat60 = desktop.copyWithLat(60);
      const GlobeTransitionModel direct = GlobeTransitionModel(
        viewportHeight: 900,
        viewportWidth: 1440,
        lat: 60,
      );
      expect(lat60.fitZoom, closeTo(direct.fitZoom, 1e-9));
      expect(lat60.fitZoom, closeTo(1.501, 0.002));
      // 用旧缓存 lat=26 的模型判断 lat=60 的相机会偏约 0.85 zoom。
      expect((desktop.fitZoom - lat60.fitZoom).abs(), closeTo(0.846, 0.01));
    });

    test('纬度夹在 ±82，极点附近不出现 cos≤0', () {
      final GlobeTransitionModel polar = desktop.copyWithLat(89);
      expect(polar.safeLat, 82);
      expect(polar.cosLat, greaterThan(0.1));
      expect(polar.fitZoom, isNotNull);
    });
  });

  group('贴图清晰度与交接 zoom', () {
    test('桌面 high（4K/DPR1）：clarity 2.705、handoff 3.00', () {
      expect(desktop.clarityDistance, closeTo(2.705, 0.002));
      expect(desktop.clarityZoom, closeTo(3.0, 0.002));
      // 中心 ±5° 残差预算把 3.000 压到 2.993（3.02px → 3.00px，肉眼不可辨）。
      expect(desktop.handoffZoom, closeTo(2.993, 0.002));
      expect(desktop.handoffDistance, closeTo(2.713, 0.002));
      expect(desktop.residualBoundZoom, closeTo(desktop.handoffZoom, 1e-9));
    });

    test('DPR2 物理像素下 4K 也达不到 1:1，按公式夹到 fit+0.35', () {
      const GlobeTransitionModel retina = GlobeTransitionModel(
        viewportHeight: 900,
        viewportWidth: 1440,
        lat: 26,
        devicePixelRatio: 2,
      );
      expect(retina.clarityDistance, closeTo(4.409, 0.002));
      expect(retina.clarityZoom, closeTo(2.0, 0.002));
      // 清晰度低于下限 ⇒ 取下限（不是上限）：3D 滑行段仍有 0.35 zoom。
      expect(retina.handoffZoom, closeTo(retina.fitZoom + 0.35, 1e-9));
      expect(retina.handoffZoom, closeTo(2.697, 0.002));
    });

    test('1024×768 medium：clarity 不足，handoff = fit + 0.35', () {
      const GlobeTransitionModel landscape = GlobeTransitionModel(
        viewportHeight: 768,
        viewportWidth: 1024,
        lat: 26,
        dayTextureWidth: 2048,
      );
      expect(landscape.clarityDistance, closeTo(3.909, 0.002));
      expect(landscape.handoffZoom, closeTo(2.468, 0.002));
      expect(landscape.handoffDistance, closeTo(3.103, 0.002));
    });

    test('390×844 medium：handoff 2.00、距离 4.197', () {
      const GlobeTransitionModel phone = GlobeTransitionModel(
        viewportHeight: 844,
        viewportWidth: 390,
        lat: 26,
        dayTextureWidth: 2048,
      );
      expect(phone.clarityDistance, closeTo(4.197, 0.002));
      expect(phone.handoffZoom, closeTo(2.0, 0.002));
      expect(phone.handoffDistance, closeTo(4.197, 0.002));
    });

    test('390×844 low（1K）：清晰度超过相机上限，handoff = fit + 0.35', () {
      const GlobeTransitionModel weak = GlobeTransitionModel(
        viewportHeight: 844,
        viewportWidth: 390,
        lat: 26,
        dayTextureWidth: 1024,
      );
      expect(weak.clarityDistance, closeTo(7.394, 0.002));
      expect(weak.handoffZoom, closeTo(weak.fitZoom + 0.35, 1e-9));
      expect(weak.handoffDistance, closeTo(5.08, 0.002));
    });

    test('清晰度远超上限时交接不超过 fit + 0.85', () {
      const GlobeTransitionModel sharp = GlobeTransitionModel(
        viewportHeight: 900,
        viewportWidth: 1440,
        lat: 26,
        dayTextureWidth: 8192,
      );
      // 上限同时受残差预算约束：本机 1440×900 下残差先到 3px。
      expect(
        sharp.handoffZoom,
        closeTo(math.min(sharp.fitZoom + 0.85, sharp.residualBoundZoom), 1e-9),
      );
    });

    test('所有分档都满足 fit+0.35 ≤ handoff ≤ fit+0.85', () {
      for (final double h in <double>[600, 768, 844, 900, 1200]) {
        for (final double w in <double>[390, 768, 1024, 1440]) {
          for (final int tex in <int>[1024, 2048, 4096]) {
            for (final double dpr in <double>[1, 2, 3]) {
              final GlobeTransitionModel m = GlobeTransitionModel(
                viewportHeight: h,
                viewportWidth: w,
                lat: 26,
                dayTextureWidth: tex,
                devicePixelRatio: dpr,
              );
              expect(
                m.handoffZoom,
                greaterThanOrEqualTo(m.fitZoom + GlobeTransitionModel.minGlide),
              );
              expect(m.handoffZoom, lessThanOrEqualTo(m.fitZoom + 0.85));
            }
          }
        }
      }
    });
  });

  group('交接中心残差钳制（clamp 自适应）', () {
    // 产品真实视口：App 列 440×900（桌面端也是居中 440 列）。
    const GlobeTransitionModel column = GlobeTransitionModel(
      viewportHeight: 900,
      viewportWidth: 440,
      lat: 26,
    );

    test('440×900 lat26：中心 ±5° 残差 1.72px（与 a7-handoff-metrics.py 同口径）', () {
      expect(column.handoffZoom, closeTo(2.241, 0.002));
      expect(column.handoffResidualPx, closeTo(1.72, 0.02));
    });

    test('低纬不触发钳制：残差预算不超过清晰度上限', () {
      expect(
        column.residualBoundZoom,
        greaterThanOrEqualTo(column.handoffZoom),
      );
      expect(
        column.handoffResidualPx,
        lessThanOrEqualTo(GlobeTransitionModel.centerResidualBudget),
      );
    });

    test('lat60：交接点前移到预算内（≤3px），滑行段不短于 0.35', () {
      final GlobeTransitionModel lat60 = column.copyWithLat(60);
      expect(
        lat60.handoffZoom,
        lessThan(lat60.fitZoom + GlobeTransitionModel.maxGlide),
      );
      expect(
        lat60.handoffResidualPx,
        lessThanOrEqualTo(GlobeTransitionModel.centerResidualBudget + 1e-6),
      );
      expect(lat60.handoffZoom, closeTo(lat60.residualBoundZoom, 1e-9));
      expect(
        lat60.handoffZoom,
        greaterThanOrEqualTo(lat60.fitZoom + GlobeTransitionModel.minGlide),
      );
    });

    test('lat65：最短滑行段也超预算，记录理论上界而不继续压缩', () {
      final GlobeTransitionModel lat65 = column.copyWithLat(65);
      expect(
        lat65.residualBoundZoom,
        closeTo(lat65.fitZoom + GlobeTransitionModel.minGlide, 1e-9),
      );
      expect(
        lat65.handoffResidualPx,
        greaterThan(GlobeTransitionModel.centerResidualBudget),
      );
      expect(
        lat65.handoffZoom,
        closeTo(lat65.fitZoom + GlobeTransitionModel.minGlide, 1e-9),
      );
    });

    test('同视口下残差随纬度单调上升（钳制后不超过预算或停在滑行段下限）', () {
      double previousRaw = 0;
      double previousClamped = 0;
      for (final double lat in <double>[0, 20, 40, 50, 60, 65, 70]) {
        final GlobeTransitionModel m = column.copyWithLat(lat);
        // 未钳制的清晰度上限：残差随纬度严格上升（数学必然）。
        final double raw = m.residualPxAt(
          m.fitZoom + GlobeTransitionModel.maxGlide,
        );
        expect(raw, greaterThan(previousRaw));
        previousRaw = raw;
        // 钳制后的交接点：只要预算可达就不超预算。
        final bool budgetReachable =
            m.residualBoundZoom >
            m.fitZoom + GlobeTransitionModel.minGlide + 1e-9;
        if (budgetReachable) {
          expect(
            m.handoffResidualPx,
            lessThanOrEqualTo(GlobeTransitionModel.centerResidualBudget + 1e-6),
          );
        }
        expect(
          m.handoffResidualPx,
          greaterThanOrEqualTo(previousClamped - 1e-6),
        );
        previousClamped = m.handoffResidualPx;
      }
    });

    test('±30° 外围残差只记录不设阈值（gnomonic vs Mercator 二阶差）', () {
      final double outer = column.residualPxAt(
        column.handoffZoom,
        dLat: 30,
        dLon: 30,
      );
      expect(outer, greaterThan(column.handoffResidualPx));
      expect(outer, greaterThan(100));
    });
  });

  group('阶段与回滞', () {
    test('进入 2D 于 handoff，退出于 handoff − 0.35（单侧回滞）', () {
      expect(desktop.flatEnterZoom, closeTo(desktop.handoffZoom, 1e-9));
      expect(desktop.globeEnterZoom, closeTo(desktop.handoffZoom - 0.35, 1e-9));
      expect(desktop.stageFor(desktop.globeEnterZoom), GlobeStage.globe);
      expect(desktop.stageFor(desktop.globeEnterZoom + 0.01), GlobeStage.globe);
      expect(desktop.stageFor(desktop.flatEnterZoom), GlobeStage.flat);
      expect(desktop.stageFor(desktop.flatEnterZoom + 0.5), GlobeStage.flat);
    });

    test('反向打断：带内不切换（两个方向都不满足条件）', () {
      final double zoom = desktop.handoffZoom - 0.1;
      expect(
        shouldEnterGlobe(current: GlobeStage.flat, zoom: zoom, model: desktop),
        isFalse,
      );
      expect(
        shouldReturnToFlat(
          current: GlobeStage.globe,
          zoom: zoom,
          model: desktop,
        ),
        isFalse,
      );
    });

    test('平面态缩到 globeEnterZoom 才进地球', () {
      expect(
        shouldEnterGlobe(
          current: GlobeStage.flat,
          zoom: desktop.globeEnterZoom + 0.05,
          model: desktop,
        ),
        isFalse,
      );
      expect(
        shouldEnterGlobe(
          current: GlobeStage.flat,
          zoom: desktop.globeEnterZoom,
          model: desktop,
        ),
        isTrue,
      );
      expect(
        shouldEnterGlobe(
          current: GlobeStage.globe,
          zoom: desktop.globeEnterZoom,
          model: desktop,
        ),
        isFalse,
      );
    });

    test('空间保留系数：带底 1、交接点 0、中间单调', () {
      expect(desktop.spaceKeepFor(desktop.globeEnterZoom), closeTo(1, 1e-9));
      expect(desktop.spaceKeepFor(desktop.flatEnterZoom), closeTo(0, 1e-9));
      final double mid = desktop.spaceKeepFor(
        (desktop.globeEnterZoom + desktop.flatEnterZoom) / 2,
      );
      expect(mid, closeTo(0.5, 1e-9));
      expect(
        desktop.spaceKeepFor(desktop.globeEnterZoom + 0.1),
        greaterThan(desktop.spaceKeepFor(desktop.globeEnterZoom + 0.2)),
      );
    });
  });

  group('相机辅助', () {
    test('cameraForZoom 只改距离', () {
      const GlobeCamera base = GlobeCamera(lat: 26, lon: 74, distance: 3.68);
      final GlobeCamera camera = cameraForZoom(
        base: base,
        zoom: desktop.globeEnterZoom,
        model: desktop,
      );
      expect(camera.lat, 26);
      expect(camera.lon, 74);
      // globeEnterZoom 已在 fitZoom 之上，因此距离比首屏 3.68 更近。
      expect(camera.distance, lessThan(3.68));
      expect(camera.distance, greaterThan(1.11));
    });

    test('distanceForRadius 与 radiusForDistance 互逆（范围内）', () {
      for (final double r in <double>[220, 280, 340]) {
        final double d = desktop.distanceForRadius(r);
        expect(d, inInclusiveRange(1.11, 6.2));
        expect(desktop.radiusForDistance(d), closeTo(r, 0.01));
      }
    });

    test('mapZoomForGlobe 夹在 MapLibre 可表达范围', () {
      expect(
        mapZoomForGlobe(distance: 1.11, model: desktop),
        lessThanOrEqualTo(22),
      );
      expect(mapZoomForGlobe(distance: 6.2, model: desktop), greaterThan(-3));
    });
  });

  group('GlobeDissolveState', () {
    test('时间平滑：1 → 0 逐帧收敛且不跳变', () {
      final GlobeDissolveState state = GlobeDissolveState();
      double last = state.value;
      for (int i = 0; i < 60; i += 1) {
        final double v = state.advance(target: 0, dt: 1 / 60);
        expect(v, lessThanOrEqualTo(last + 1e-9));
        expect(last - v, lessThan(0.2));
        last = v;
      }
      expect(state.value, lessThan(0.02));
      expect(state.handoffFlat, greaterThan(0.98));
    });

    test('退出 2D 从 0 渐显：第一帧不瞬现，~1s 后接近 1', () {
      final GlobeDissolveState state = GlobeDissolveState(value: 0);
      final double first = state.advance(target: 1, dt: 1 / 60);
      expect(first, lessThan(0.2));
      for (int i = 0; i < 90; i += 1) {
        state.advance(target: 1, dt: 1 / 60);
      }
      expect(state.value, greaterThan(0.95));
    });

    test('disableAnimations：直接映射目标值', () {
      final GlobeDissolveState state = GlobeDissolveState();
      expect(
        state.advance(target: 0.3, dt: 1 / 60, reduceMotion: true),
        closeTo(0.3, 1e-9),
      );
      expect(state.settled(0.3), isTrue);
    });

    test('图层退出顺序：空间装饰先退，大气/光晕后退', () {
      final GlobeDissolveState state = GlobeDissolveState(value: 0.4);
      expect(state.spaceBackdropKeep, lessThanOrEqualTo(state.orbitKeep));
      expect(state.orbitKeep, lessThanOrEqualTo(state.auroraKeep));
      expect(state.auroraKeep, lessThan(state.cloudKeep));
      expect(state.cloudKeep, lessThan(state.atmosphereKeep));
      // 外晕必须在球面消失前基本退完：球面还剩 0.4 时外晕已明显衰减。
      expect(state.atmosphereKeep, lessThan(state.globeKeep));
      expect(state.bloomKeep, greaterThan(state.globeKeep));
      // 球面快消失（0.3）时外晕基本退完，避免蓝色加色光晕留在奶油色 2D 上。
      final GlobeDissolveState late = GlobeDissolveState(value: 0.3);
      expect(late.atmosphereKeep, lessThan(0.15));
      expect(late.globeKeep, closeTo(0.3, 1e-9));
      final GlobeDissolveState full = GlobeDissolveState(value: 1);
      expect(full.spaceBackdropKeep, 1);
      expect(full.bloomKeep, 1);
      final GlobeDissolveState gone = GlobeDissolveState(value: 0);
      expect(gone.globeKeep, 0);
      expect(gone.bloomKeep, 0);
    });

    test('settled 用于停 ticker', () {
      final GlobeDissolveState state = GlobeDissolveState(value: 0.999);
      expect(state.settled(1), isTrue);
      expect(state.settled(0.5), isFalse);
    });
  });
}
