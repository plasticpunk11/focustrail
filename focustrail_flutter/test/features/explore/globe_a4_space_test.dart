import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/space_background_painter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('A4 星场（参考 shaders.ts:1730-1780）', () {
    test('星场绕 Y 以 0.0022 rad/s 旋转', () {
      expect(GlobeSpaceMath.starSpinRadPerSec, 0.0022);
      expect(GlobeSpaceMath.rotationY(0), 0);
      expect(GlobeSpaceMath.rotationY(1000), closeTo(2.2, 1e-12));
    });

    test('闪烁速度 = mix(0.65, 1.45, fract(phase*1.37)) 且始终有界', () {
      expect(GlobeSpaceMath.twinkleSpeed(0), closeTo(0.65, 1e-12));
      const double phaseHalf = 0.5 / 1.37;
      expect(GlobeSpaceMath.twinkleSpeed(phaseHalf), closeTo(1.05, 1e-12));
      for (var i = 0; i < 64; i++) {
        final double phase = i * 0.1;
        final double speed = GlobeSpaceMath.twinkleSpeed(phase);
        expect(speed, greaterThanOrEqualTo(0.65 - 1e-12));
        expect(speed, lessThanOrEqualTo(1.45 + 1e-12));
      }
    });

    test('普通星 alpha 落在 [0.36, 0.84]，hero 星更高且峰值 1.17', () {
      // sin 取峰值：t*speed + phase = π/2；取 t=0, phase=π/2。
      const double peakPhase = math.pi / 2;
      expect(
        GlobeSpaceMath.starAlpha(phase: peakPhase, timeSeconds: 0, hero: false),
        closeTo(0.84, 1e-12),
      );
      expect(
        GlobeSpaceMath.starAlpha(phase: peakPhase, timeSeconds: 0, hero: true),
        closeTo(1.17, 1e-12),
      );
      // sin 取谷值：phase = -π/2。
      expect(
        GlobeSpaceMath.starAlpha(
          phase: -math.pi / 2,
          timeSeconds: 0,
          hero: false,
        ),
        closeTo(0.36, 1e-12),
      );
      expect(
        GlobeSpaceMath.starAlpha(
          phase: -math.pi / 2,
          timeSeconds: 0,
          hero: true,
        ),
        closeTo(0.85, 1e-12),
      );
      for (var i = 0; i < 200; i++) {
        final double t = i * 0.137;
        final double regular = GlobeSpaceMath.starAlpha(
          phase: i * 0.31,
          timeSeconds: t,
          hero: false,
        );
        expect(regular, greaterThanOrEqualTo(0.36 - 1e-9));
        expect(regular, lessThanOrEqualTo(0.84 + 1e-9));
      }
    });

    test('全局透明度按昼夜模式取 0.48 / 0.96', () {
      expect(GlobeSpaceMath.globalStarOpacity(GlobeLightingMode.fusion), 0.48);
      expect(GlobeSpaceMath.globalStarOpacity(GlobeLightingMode.day), 0.48);
      expect(GlobeSpaceMath.globalStarOpacity(GlobeLightingMode.night), 0.96);
    });

    test('点尺寸保底 1 逻辑像素（不再固定 1.7px 笔画）', () {
      expect(GlobeSpaceMath.pointSize(0.7), 1.0);
      expect(GlobeSpaceMath.pointSize(2.3), 2.3);
      expect(GlobeSpaceMath.pointSize(16.0), 16.0);
    });

    test('星点图集按原尺寸预烘：glow 1–4px、spike 8–16px', () async {
      final StarSprites sprites = await StarSprites.load();
      addTearDown(sprites.dispose);
      expect(sprites.glow.map((d) => d.size).toList(), <int>[1, 2, 3, 4]);
      expect(sprites.spike.map((d) => d.size).toList(), <int>[
        8,
        10,
        12,
        14,
        16,
      ]);
      // 每个精灵的 rect 必须落在图集范围内，且尺寸与声明一致。
      for (final def in <StarSpriteDef>[...sprites.glow, ...sprites.spike]) {
        expect(def.rect.width, def.size.toDouble());
        expect(
          def.rect.right,
          lessThanOrEqualTo(sprites.atlas.width.toDouble()),
        );
        expect(
          def.rect.bottom,
          lessThanOrEqualTo(sprites.atlas.height.toDouble()),
        );
      }
    });

    test('星点 alpha 按参考线性 HDR + ACES + sRGB 预映射', () {
      expect(GlobeSpaceMath.toneMapAlpha(0), 0);
      // 线性 0.2（≈日间星点 vAlpha·0.48）→ sRGB 0.5465，而不是画布上的 0.2。
      expect(GlobeSpaceMath.toneMapAlpha(0.2), closeTo(0.5465, 1e-3));
      expect(GlobeSpaceMath.toneMapAlpha(0.05), closeTo(0.2054, 1e-3));
      expect(GlobeSpaceMath.toneMapAlpha(0.4), closeTo(0.7347, 1e-3));
      expect(GlobeSpaceMath.toneMapAlpha(1.0), closeTo(0.894, 1e-2));
      double prev = -1;
      for (var i = 0; i <= 40; i++) {
        final double v = i / 40.0;
        final double mapped = GlobeSpaceMath.toneMapAlpha(v);
        expect(mapped, greaterThan(prev));
        prev = mapped;
      }
    });

    test('精灵选择取最接近的目标尺寸并夹在端点', () async {
      final StarSprites sprites = await StarSprites.load();
      addTearDown(sprites.dispose);
      expect(StarSprites.pick(sprites.glow, 0.6).size, 1);
      expect(StarSprites.pick(sprites.glow, 2.4).size, 2);
      expect(StarSprites.pick(sprites.glow, 2.6).size, 3);
      expect(StarSprites.pick(sprites.glow, 3.9).size, 4);
      expect(StarSprites.pick(sprites.spike, 8.5).size, 8);
      expect(StarSprites.pick(sprites.spike, 13.0).size, 12);
      expect(StarSprites.pick(sprites.spike, 16.0).size, 16);
    });
  });

  group('A4 暗角（参考 VignettePostShader）', () {
    test('中心不减暗，角部按 dot(uv,uv)*0.18 压到 ≈0.966', () {
      expect(GlobeSpaceMath.vignetteFactor(0, 0), closeTo(1.0, 1e-12));
      // 角点 vUv-0.5 = (0.5, 0.5)；函数内再乘 uOffset=1.06 → uv=(0.53, 0.53)
      // → dot=0.5618 → vig=0.89888 → k = 0.66 + 0.34*vig。
      expect(GlobeSpaceMath.vignetteFactor(0.5, 0.5), closeTo(0.965618, 1e-5));
      // 等效黑色叠加层 alpha 上限远低于旧实现（旧实现边缘 0.18 恒定压暗）。
      expect(1 - GlobeSpaceMath.vignetteFactor(0.5, 0.5), lessThan(0.05));
    });

    test('uOffset 1.06 与 alpha 单调性', () {
      final double inner = GlobeSpaceMath.vignetteFactor(0.1, 0.1);
      final double mid = GlobeSpaceMath.vignetteFactor(0.3, 0.3);
      final double outer = GlobeSpaceMath.vignetteFactor(0.5, 0.5);
      expect(inner, greaterThan(mid));
      expect(mid, greaterThan(outer));
      expect(inner, lessThanOrEqualTo(1.0));
      // offset=0 时不产生暗角。
      expect(GlobeSpaceMath.vignetteFactor(0.5, 0.5, offset: 0), 1.0);
    });
  });
}
