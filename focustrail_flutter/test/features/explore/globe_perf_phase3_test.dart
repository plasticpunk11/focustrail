import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_adaptive_quality.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_env_profile.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_pixel_budget.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_scene_engine_view.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_texture_tier.dart';

/// 第一性原理性能计划 Phase 3（像素预算、自适应与回退）的 L0/L1 契约：
/// 3.1 物理像素预算；3.2 交互期动态分辨率；3.3 自适应质量控制器；
/// 3.4 环境探测与回退；3.5 tier 随视口更新。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('3.1 物理像素预算', () {
    test('默认口径：预算 2.6 MP、DPR 上限 2、交互/自适应开关默认开', () {
      expect(kExploreGlobePixelBudgetPixels, 2600000);
      expect(kExploreGlobePixelBudget, 2600000.0);
      expect(kGlobeMaxDpr, 2.0);
      expect(kGlobeReducedDprCap, 1.0);
      expect(kExploreGlobeInteractionScale, isTrue);
      expect(kExploreGlobeAdaptiveQuality, isTrue);
    });

    test('1440×900@DPR1 不降采样（1.30 MP < 2.6 MP）', () {
      expect(
        globeBudgetRenderScale(
          logicalSize: const Size(1440, 900),
          pixelRatio: 1,
        ),
        1.0,
      );
      expect(
        globeRenderPixelRatio(
          logicalSize: const Size(1440, 900),
          devicePixelRatio: 1,
        ),
        1.0,
      );
    });

    test('1440×900@DPR2 按预算降：scale = sqrt(2.6/5.184)，pixelRatio ≈ 1.416', () {
      const Size size = Size(1440, 900);
      final double scale = globeBudgetRenderScale(
        logicalSize: size,
        pixelRatio: 2,
      );
      expect(scale, closeTo(0.7082, 0.001));
      final double ratio = globeRenderPixelRatio(
        logicalSize: size,
        devicePixelRatio: 2,
      );
      expect(ratio, closeTo(2 * 0.7082, 0.002));
      expect(ratio, lessThan(2.0));
      expect(ratio, greaterThan(1.0));
    });

    test('DPR3 仍按上限 2 算；高 DPR 手机（390×844@3）1.32 MP 不降', () {
      final double at3 = globeRenderPixelRatio(
        logicalSize: const Size(1440, 900),
        devicePixelRatio: 3,
      );
      final double at2 = globeRenderPixelRatio(
        logicalSize: const Size(1440, 900),
        devicePixelRatio: 2,
      );
      expect(at3, closeTo(at2, 1e-9));
      expect(
        globeRenderPixelRatio(
          logicalSize: const Size(390, 844),
          devicePixelRatio: 3,
        ),
        2.0,
      );
    });

    test('1920×1080@1.5（4.67 MP）与 4K@1（8.29 MP）命中预算像素量', () {
      final double r15 = globeRenderPixelRatio(
        logicalSize: const Size(1920, 1080),
        devicePixelRatio: 1.5,
      );
      expect(r15, closeTo(1.5 * 0.7466, 0.002));
      final double r4k = globeRenderPixelRatio(
        logicalSize: const Size(3840, 2160),
        devicePixelRatio: 1,
      );
      expect(r4k, closeTo(0.5600, 0.002));
      // 预算约束：最终物理像素 ≤ 预算。
      final double px = 3840 * 2160 * r4k * r4k;
      expect(
        px,
        closeTo(kExploreGlobePixelBudget, kExploreGlobePixelBudget * 0.01),
      );
    });

    test('预算 ≤0 关闭降采样；dprCap=1（软件渲染回退）压到 1', () {
      expect(
        globeRenderPixelRatio(
          logicalSize: const Size(1440, 900),
          devicePixelRatio: 2,
          pixelBudget: 0,
        ),
        2.0,
      );
      expect(
        globeRenderPixelRatio(
          logicalSize: const Size(1440, 900),
          devicePixelRatio: 2,
          dprCap: kGlobeReducedDprCap,
        ),
        1.0,
      );
    });

    test('质量比例与交互比例叠乘到像素比上（各 0.75 → 0.5625）', () {
      expect(
        globeRenderPixelRatio(
          logicalSize: const Size(1440, 900),
          devicePixelRatio: 1,
          qualityScale: 0.75,
          interactionScale: 0.75,
        ),
        closeTo(0.5625, 1e-9),
      );
      // 越界比例被夹到 [0, 1]，不会放大。
      expect(
        globeRenderPixelRatio(
          logicalSize: const Size(1440, 900),
          devicePixelRatio: 1,
          qualityScale: 2.0,
          interactionScale: 0.5,
        ),
        0.5,
      );
    });
  });

  group('3.2 交互期动态分辨率', () {
    test('常量口径：交互期 0.75，停手恢复 150–250 ms', () {
      expect(kGlobeInteractionRenderScale, 0.75);
      expect(
        kGlobeInteractionRestoreDelay.inMilliseconds,
        inInclusiveRange(150, 250),
      );
    });

    testWidgets('进入交互期降到 0.75，续期重新计时，停手后恢复 1.0', (WidgetTester tester) async {
      int changes = 0;
      final GlobeInteractionScale scale = GlobeInteractionScale(
        onChanged: () => changes++,
      );
      addTearDown(scale.dispose);
      expect(scale.active, isFalse);
      expect(scale.currentScale, 1.0);

      scale.noteInteraction();
      expect(scale.active, isTrue);
      expect(scale.currentScale, 0.75);
      expect(changes, 1);

      // 续期不重复通知（不逐指针移动重建）。
      await tester.pump(const Duration(milliseconds: 150));
      scale.noteInteraction();
      expect(changes, 1);

      // 从最后一次输入起再等 150ms：仍在交互期。
      await tester.pump(const Duration(milliseconds: 150));
      expect(scale.active, isTrue);

      // 越过恢复延迟 → 回到 1.0，只通知一次。
      await tester.pump(const Duration(milliseconds: 80));
      expect(scale.active, isFalse);
      expect(scale.currentScale, 1.0);
      expect(changes, 2);
    });

    testWidgets('dispose 取消待恢复计时器', (WidgetTester tester) async {
      final GlobeInteractionScale scale = GlobeInteractionScale(
        onChanged: () {},
      );
      scale.noteInteraction();
      scale.dispose();
      await tester.pump(const Duration(seconds: 1));
      expect(scale.active, isTrue, reason: '已释放后计时器不再触发恢复');
    });

    test('GlobeController.interaction 只由拖动/缩放/滚轮触发（tick/setPose 不触发）', () {
      final GlobeController controller = GlobeController(autoRotate: true);
      addTearDown(controller.dispose);
      final List<int> signals = <int>[];
      controller.interaction.addListener(() {
        signals.add(controller.interaction.value);
      });
      controller.startDrag(const Offset(100, 100));
      controller.updateDrag(const Offset(140, 100), 320);
      controller.endDrag();
      controller.zoom(0.9);
      expect(signals, <int>[1, 2, 3]);

      controller.tick(1 / 60);
      controller.setPose(distance: 3.5);
      controller.setSun(sunAngle: 100);
      expect(signals, <int>[1, 2, 3], reason: 'tick/setPose/setSun 不算交互输入');
    });
  });

  group('3.3 自适应质量控制器', () {
    Duration feed(
      GlobeAdaptiveQuality q, {
      required Duration from,
      required double ms,
      required int count,
      Duration step = const Duration(milliseconds: 16),
    }) {
      Duration t = from;
      for (int i = 0; i < count; i++) {
        t += step;
        q.recordFrame(ms, t);
      }
      return t;
    }

    test('降级顺序固定：FXAA → renderScale → 非核心层 → 纹理档', () {
      final List<GlobeQualityEvent> events = <GlobeQualityEvent>[];
      final GlobeAdaptiveQuality q = GlobeAdaptiveQuality(onEvent: events.add);
      // 持续 33 ms（掉一帧）的慢帧。
      Duration t = Duration.zero;
      for (int i = 0; i < 600; i++) {
        t += const Duration(milliseconds: 33);
        q.recordFrame(33, t);
      }
      expect(q.stage, GlobeQualityStage.lowTier);
      final List<GlobeQualityStage> degraded = events
          .where(
            (GlobeQualityEvent e) => e.kind == GlobeQualityEventKind.degrade,
          )
          .map((GlobeQualityEvent e) => e.to)
          .toList();
      expect(degraded, <GlobeQualityStage>[
        GlobeQualityStage.noFxaa,
        GlobeQualityStage.scaled,
        GlobeQualityStage.reducedLayers,
        GlobeQualityStage.lowTier,
      ]);
      // 最低档仍持续慢 → 只发一次极低帧率兜底。
      final int fallbacks = events
          .where(
            (GlobeQualityEvent e) => e.kind == GlobeQualityEventKind.fallback,
          )
          .length;
      expect(fallbacks, 1);
      expect(q.fallbackRequested, isTrue);
    });

    test('慢帧占比不足（50% < 60%）或样本不足（<12）不降级', () {
      final GlobeAdaptiveQuality q = GlobeAdaptiveQuality();
      Duration t = Duration.zero;
      // 交替 33 ms / 10 ms，慢帧占比 50%。
      for (int i = 0; i < 120; i++) {
        t += const Duration(milliseconds: 10);
        q.recordFrame(i.isEven ? 33 : 10, t);
      }
      expect(q.stage, GlobeQualityStage.full);

      final GlobeAdaptiveQuality few = GlobeAdaptiveQuality();
      feed(
        few,
        from: Duration.zero,
        ms: 33,
        count: 8,
        step: const Duration(milliseconds: 33),
      );
      expect(few.stage, GlobeQualityStage.full, reason: '窗口样本 < minSamples');
    });

    test('防抖动：minDwell 内不连续降级；到达最低档不再越界', () {
      final GlobeAdaptiveQuality q = GlobeAdaptiveQuality();
      // 第一窗口 33 ms × 12（≈0.4 s）→ 降一级。
      Duration t = feed(
        q,
        from: Duration.zero,
        ms: 33,
        count: 12,
        step: const Duration(milliseconds: 33),
      );
      expect(q.stage, GlobeQualityStage.noFxaa);
      // 继续慢帧，但距上次变化 < 2 s：不应再降。
      t = feed(
        q,
        from: t,
        ms: 33,
        count: 30,
        step: const Duration(milliseconds: 33),
      );
      expect(q.stage, GlobeQualityStage.noFxaa);
      // 过 2 s 后再观察一个完整窗口 → 降到 scaled。
      t = feed(
        q,
        from: t,
        ms: 33,
        count: 60,
        step: const Duration(milliseconds: 33),
      );
      expect(q.stage, GlobeQualityStage.scaled);
    });

    test('恢复需要更长的快帧窗口（迟滞）：短快帧突发不回升', () {
      final GlobeAdaptiveQuality q = GlobeAdaptiveQuality();
      Duration t = feed(
        q,
        from: Duration.zero,
        ms: 33,
        count: 12,
        step: const Duration(milliseconds: 33),
      );
      expect(q.stage, GlobeQualityStage.noFxaa);
      // 0.5 s 快帧突发（< minDwell 2 s）不回升。
      t = feed(
        q,
        from: t,
        ms: 10,
        count: 50,
        step: const Duration(milliseconds: 10),
      );
      expect(q.stage, GlobeQualityStage.noFxaa);
      // 持续快帧 2 s 后才回升一级。
      t = feed(
        q,
        from: t,
        ms: 10,
        count: 200,
        step: const Duration(milliseconds: 10),
      );
      expect(q.stage, GlobeQualityStage.full);
    });

    test('快帧占比不足 85% 不回升（15–22 ms 中性帧计入迟滞）', () {
      final GlobeAdaptiveQuality q = GlobeAdaptiveQuality();
      Duration t = feed(
        q,
        from: Duration.zero,
        ms: 33,
        count: 12,
        step: const Duration(milliseconds: 33),
      );
      expect(q.stage, GlobeQualityStage.noFxaa);
      // 每 5 帧插入一帧 30 ms：快帧占比 80% < 85%。
      for (int i = 0; i < 400; i++) {
        t += const Duration(milliseconds: 10);
        q.recordFrame(i % 5 == 0 ? 30 : 10, t);
      }
      expect(q.stage, GlobeQualityStage.noFxaa);
    });

    test('最低档禁止 2D 兜底时停在 maxStage；纹理档已 low 时 maxStage=reducedLayers', () {
      final List<GlobeQualityEvent> events = <GlobeQualityEvent>[];
      final GlobeAdaptiveQuality q = GlobeAdaptiveQuality(
        maxStage: GlobeQualityStage.reducedLayers,
        onEvent: events.add,
      );
      Duration t = Duration.zero;
      for (int i = 0; i < 600; i++) {
        t += const Duration(milliseconds: 33);
        q.recordFrame(33, t);
      }
      expect(q.stage, GlobeQualityStage.reducedLayers);
      expect(
        events.where(
          (GlobeQualityEvent e) => e.kind == GlobeQualityEventKind.fallback,
        ),
        hasLength(1),
      );

      final GlobeAdaptiveQuality noFallback = GlobeAdaptiveQuality(
        allowFlatFallback: false,
      );
      Duration t2 = Duration.zero;
      for (int i = 0; i < 600; i++) {
        t2 += const Duration(milliseconds: 33);
        noFallback.recordFrame(33, t2);
      }
      expect(noFallback.stage, GlobeQualityStage.lowTier);
      expect(noFallback.fallbackRequested, isFalse);
    });

    test('离群/非法帧样本不计入窗口（非有限、≤0、> outlierMs）', () {
      final List<GlobeQualityEvent> events = <GlobeQualityEvent>[];
      final GlobeAdaptiveQuality q = GlobeAdaptiveQuality(onEvent: events.add);
      Duration t = Duration.zero;
      for (int i = 0; i < 40; i++) {
        t += const Duration(milliseconds: 30);
        q.recordFrame(double.nan, t);
        q.recordFrame(double.infinity, t);
        q.recordFrame(0, t);
        q.recordFrame(-5, t);
        q.recordFrame(400, t);
      }
      expect(q.stage, GlobeQualityStage.full);
      expect(events, isEmpty);
    });

    test('reset 回到 full 并清空窗口（保留事件历史可查）', () {
      final GlobeAdaptiveQuality q = GlobeAdaptiveQuality();
      Duration t = Duration.zero;
      for (int i = 0; i < 60; i++) {
        t += const Duration(milliseconds: 33);
        q.recordFrame(33, t);
      }
      expect(q.stage, isNot(GlobeQualityStage.full));
      expect(q.events, isNotEmpty);
      q.reset();
      expect(q.stage, GlobeQualityStage.full);
      expect(q.events, isNotEmpty);
      q.reset(keepEvents: false);
      expect(q.events, isEmpty);
      // reset 后重新观察窗口，不会被旧慢帧立即再降。
      q.recordFrame(33, t + const Duration(milliseconds: 33));
      expect(q.stage, GlobeQualityStage.full);
    });
  });

  group('3.4 环境探测与回退', () {
    test('软件渲染器识别：SwiftShader / llvmpipe / Basic Render 命中，真实 GPU 不命中', () {
      expect(looksLikeSoftwareRenderer('Google SwiftShader'), isTrue);
      expect(
        looksLikeSoftwareRenderer(
          'ANGLE (Google, Vulkan 1.3.0 (SwiftShader Device (Subzero)), '
          'SwiftShader driver)',
        ),
        isTrue,
      );
      expect(
        looksLikeSoftwareRenderer('llvmpipe (LLVM 15.0.7, 256 bits)'),
        isTrue,
      );
      expect(
        looksLikeSoftwareRenderer('Microsoft Basic Render Driver'),
        isTrue,
      );
      expect(
        looksLikeSoftwareRenderer(
          'ANGLE (AMD, AMD Radeon(TM) Vega 8 Graphics Direct3D11 vs_5_0 ps_5_0, '
          'D3D11)',
        ),
        isFalse,
      );
      expect(looksLikeSoftwareRenderer(''), isFalse);
    });

    test('环境画像 → 回退档：无 WebGL2 优先退 2D；软件渲染退 reduced', () {
      expect(
        resolveGlobeEnvFallback(
          const GlobeEnvironmentProfile(webgl2: false, softwareRenderer: true),
        ),
        GlobeEnvFallback.flat2D,
      );
      expect(
        resolveGlobeEnvFallback(const GlobeEnvironmentProfile(webgl2: false)),
        GlobeEnvFallback.flat2D,
      );
      expect(
        resolveGlobeEnvFallback(
          const GlobeEnvironmentProfile(softwareRenderer: true),
        ),
        GlobeEnvFallback.reduced,
      );
      expect(
        resolveGlobeEnvFallback(const GlobeEnvironmentProfile()),
        GlobeEnvFallback.full,
      );
    });

    test('环境探测开关默认开；Web 探测走 WebGL2 + WEBGL_debug_renderer_info', () {
      expect(kExploreGlobeEnvProbe, isTrue);
      final String web = File(
        'lib/features/explore/globe/globe_env_probe_web.dart',
      ).readAsStringSync();
      expect(web.contains("'webgl2'"), isTrue);
      expect(web.contains("'WEBGL_debug_renderer_info'"), isTrue);
      expect(web.contains('looksLikeSoftwareRenderer('), isTrue);
      final String stub = File(
        'lib/features/explore/globe/globe_env_probe_stub.dart',
      ).readAsStringSync();
      expect(stub.contains('GlobeEnvironmentProfile()'), isTrue);
    });
  });

  group('3.5 tier 随视口更新', () {
    test('nextTierForViewport：变大升档、变小降档、同档返回 null', () {
      expect(
        GlobeTextureTiers.nextTierForViewport(
          current: GlobeTextureTier.medium,
          logicalSize: const Size(420, 380),
          devicePixelRatio: 1,
          platform: TargetPlatform.windows,
          isWeb: true,
        ),
        GlobeTextureTier.low,
      );
      expect(
        GlobeTextureTiers.nextTierForViewport(
          current: GlobeTextureTier.low,
          logicalSize: const Size(1440, 900),
          devicePixelRatio: 1,
          platform: TargetPlatform.windows,
          isWeb: true,
        ),
        GlobeTextureTier.medium,
      );
      expect(
        GlobeTextureTiers.nextTierForViewport(
          current: GlobeTextureTier.medium,
          logicalSize: const Size(1440, 900),
          devicePixelRatio: 1,
          platform: TargetPlatform.windows,
          isWeb: true,
        ),
        isNull,
      );
    });

    test('override 钉住档位：当前档已被 override 覆盖时返回 null', () {
      expect(
        GlobeTextureTiers.nextTierForViewport(
          current: GlobeTextureTier.low,
          logicalSize: const Size(1440, 900),
          devicePixelRatio: 1,
          platform: TargetPlatform.windows,
          isWeb: true,
          override: GlobeTextureTier.low,
        ),
        isNull,
      );
      expect(
        GlobeTextureTiers.nextTierForViewport(
          current: GlobeTextureTier.medium,
          logicalSize: const Size(1440, 900),
          devicePixelRatio: 1,
          platform: TargetPlatform.windows,
          isWeb: true,
          override: GlobeTextureTier.low,
        ),
        GlobeTextureTier.low,
      );
    });

    test('重算延迟在 200–600 ms（视口停稳后再换档）', () {
      expect(
        GlobeTextureTiers.tierRecheckDelay.inMilliseconds,
        inInclusiveRange(200, 600),
      );
    });
  });

  group('Phase 3 源码/开关契约', () {
    test('视图默认参数接上 3.1–3.4，且 build 走统一像素比函数', () {
      final GlobeSceneEngineView view = GlobeSceneEngineView(
        controller: GlobeController(),
      );
      expect(view.dprCap, kGlobeMaxDpr);
      expect(view.pixelBudget, kExploreGlobePixelBudget);
      expect(view.dynamicInteractionScale, kExploreGlobeInteractionScale);
      expect(view.adaptiveQuality, kExploreGlobeAdaptiveQuality);

      final String source = File(
        'lib/features/explore/globe/globe_scene_engine_view.dart',
      ).readAsStringSync();
      expect(source.contains('globeRenderPixelRatio('), isTrue);
      expect(source.contains('_quality.recordFrame('), isTrue);
      expect(source.contains('setAntiAliasing('), isTrue);
      expect(source.contains('_interactionScale.noteInteraction()'), isTrue);
      expect(source.contains('_layersReady'), isTrue);
      expect(source.contains('onTierDowngrade'), isTrue);
      expect(source.contains('onPerformanceFallback'), isTrue);
    });

    test('引擎 antiAliasing 降级为 none，恢复为 auto', () {
      final String source = File(
        'lib/features/explore/globe/globe_scene_engine.dart',
      ).readAsStringSync();
      expect(source.contains('void setAntiAliasing(bool enabled)'), isTrue);
      expect(source.contains('AntiAliasingMode.none'), isTrue);
      expect(source.contains('AntiAliasingMode.auto'), isTrue);
    });

    test('壳层接线：环境回退、tier 重算防抖、质量回调与退化 2D', () {
      final String source = File(
        'lib/features/explore/globe/explore_map_shell.dart',
      ).readAsStringSync();
      expect(source.contains('probeGlobeEnvironment()'), isTrue);
      expect(source.contains('resolveGlobeEnvFallback(profile)'), isTrue);
      expect(source.contains('kGlobeReducedDprCap'), isTrue);
      expect(source.contains('kGlobeMaxDpr'), isTrue);
      expect(source.contains('GlobeTextureTiers.tierRecheckDelay'), isTrue);
      expect(source.contains('GlobeTextureTiers.nextTierForViewport('), isTrue);
      expect(source.contains('_trackViewportForTier('), isTrue);
      expect(
        source.contains('onTierDowngrade: _handleQualityTierDowngrade'),
        isTrue,
      );
      expect(
        source.contains('onPerformanceFallback: _handlePerformanceFallback'),
        isTrue,
      );
      expect(source.contains('_degradeToFlat()'), isTrue);
      expect(source.contains('globeFallback'), isTrue);
      expect(source.contains("'qualityStage': _qualityStage.name"), isTrue);
    });

    test('POC 暴露 Phase 3 对拍参数（预算/DPR 上限/自适应/交互）', () {
      final String source = File(
        'lib/dev/globe_scene_poc_main.dart',
      ).readAsStringSync();
      expect(
        source.contains("numArg('pixelbudget', kExploreGlobePixelBudget)"),
        isTrue,
      );
      expect(source.contains("numArg('dprcap', kGlobeMaxDpr)"), isTrue);
      expect(source.contains("flagArg('adapt', false)"), isTrue);
      expect(source.contains("flagArg('interact', true)"), isTrue);
      expect(source.contains('[globe-quality]'), isTrue);
    });
  });
}
