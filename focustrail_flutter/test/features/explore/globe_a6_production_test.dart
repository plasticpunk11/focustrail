import 'dart:ui' show Size;

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_labels.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_texture_tier.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_transition.dart';

/// A6 生产化与多端门禁：无 GPU 可跑的分档 / 内存 / 标签 / 状态机单元，
/// 以及探索页地球外壳 flat 态 golden（`flutter_scene` 视觉由 Web 同参截图覆盖，不进 golden）。
void main() {
  group('A6 纹理分档与内存预算', () {
    test('低配 ≤ 40 MiB，中配 ≤ 40 MiB，高配高于中配', () {
      final double low = GlobeTextureTiers.computeTextureMemoryMiB(
        GlobeTextureTier.low,
      );
      final double medium = GlobeTextureTiers.computeTextureMemoryMiB(
        GlobeTextureTier.medium,
      );
      final double high = GlobeTextureTiers.computeTextureMemoryMiB(
        GlobeTextureTier.high,
      );
      expect(low, lessThanOrEqualTo(40));
      expect(medium, lessThanOrEqualTo(40));
      expect(low, lessThan(medium));
      expect(high, greaterThan(medium));
    });

    test('分档规则：桌面大屏高配、移动小屏低配、其余中配', () {
      expect(
        GlobeTextureTiers.resolveTier(desktop: true, physicalShortSide: 800),
        GlobeTextureTier.high,
      );
      expect(
        GlobeTextureTiers.resolveTier(desktop: true, physicalShortSide: 500),
        GlobeTextureTier.medium,
      );
      expect(
        GlobeTextureTiers.resolveTier(desktop: false, physicalShortSide: 600),
        GlobeTextureTier.low,
      );
      expect(
        GlobeTextureTiers.resolveTier(desktop: false, physicalShortSide: 900),
        GlobeTextureTier.medium,
      );
      // 强制档覆盖设备探测。
      expect(
        GlobeTextureTiers.resolveTier(
          desktop: true,
          physicalShortSide: 300,
          override: GlobeTextureTier.high,
        ),
        GlobeTextureTier.high,
      );
    });

    test('A7 修正：按视口/DPR 选档，Web 不再一律当桌面', () {
      // 桌面浏览器（1440×900、DPR1）：B6 起 Web 封顶 medium，
      // 避免为预览端首屏多传 4K day/night（约 8 MB）。
      expect(
        GlobeTextureTiers.resolveTierForViewport(
          logicalSize: const Size(1440, 900),
          devicePixelRatio: 1,
          platform: TargetPlatform.windows,
          isWeb: true,
        ),
        GlobeTextureTier.medium,
      );
      // 同一视口的原生桌面仍走高配 4K。
      expect(
        GlobeTextureTiers.resolveTierForViewport(
          logicalSize: const Size(1440, 900),
          devicePixelRatio: 1,
          platform: TargetPlatform.windows,
        ),
        GlobeTextureTier.high,
      );
      // 移动浏览器（390×844、DPR3）：物理短边 1170，但平台是 android，
      // 不能因为 kIsWeb 就升到 105 MiB 的 high。
      expect(
        GlobeTextureTiers.resolveTierForViewport(
          logicalSize: const Size(390, 844),
          devicePixelRatio: 3,
          platform: TargetPlatform.android,
          isWeb: true,
        ),
        GlobeTextureTier.medium,
      );
      // 桌面小窗口（900×600、DPR1）：物理长边不足 1280 → medium。
      expect(
        GlobeTextureTiers.resolveTierForViewport(
          logicalSize: const Size(900, 600),
          devicePixelRatio: 1,
          platform: TargetPlatform.windows,
        ),
        GlobeTextureTier.medium,
      );
      // 极窄窗口 → low。
      expect(
        GlobeTextureTiers.resolveTierForViewport(
          logicalSize: const Size(420, 380),
          devicePixelRatio: 1,
          platform: TargetPlatform.windows,
        ),
        GlobeTextureTier.low,
      );
      // 强制档优先。
      expect(
        GlobeTextureTiers.resolveTierForViewport(
          logicalSize: const Size(390, 844),
          devicePixelRatio: 3,
          platform: TargetPlatform.android,
          override: GlobeTextureTier.high,
        ),
        GlobeTextureTier.high,
      );
    });

    test('day 贴图宽度与档位一致（交接清晰度输入）', () {
      expect(GlobeTextureTiers.dayTextureWidthFor(GlobeTextureTier.high), 4096);
      expect(
        GlobeTextureTiers.dayTextureWidthFor(GlobeTextureTier.medium),
        2048,
      );
      expect(GlobeTextureTiers.dayTextureWidthFor(GlobeTextureTier.low), 1024);
    });
  });

  group('A6 大洲/大洋标签', () {
    test('默认视野锚点覆盖六大洲与三大洋', () {
      expect(kGlobeLabelAnchors.length, 10);
      final ids = kGlobeLabelAnchors.map((a) => a.id).toSet();
      expect(
        ids,
        containsAll(<String>[
          'asia',
          'europe',
          'africa',
          'northAmerica',
          'southAmerica',
          'oceania',
          'antarctica',
          'pacific',
          'atlantic',
          'indian',
        ]),
      );
    });

    test('朝向判定：正面可见、背面剔除', () {
      const GlobeCamera cam = GlobeCamera(lat: 26, lon: 74);
      final GlobeLabelAnchor asia = kGlobeLabelAnchors.firstWhere(
        (a) => a.id == 'asia',
      );
      expect(globeLabelFacing(cam, asia), isTrue);
      // 背面锚点（默认相机对侧：lat 26 / lon -106）不可见。
      const GlobeLabelAnchor pacificBack = GlobeLabelAnchor(
        id: 'pacificBack',
        lat: 26,
        lon: -106,
      );
      expect(globeLabelFacing(cam, pacificBack), isFalse);
    });
  });

  group('A6 交接状态机（纯几何）', () {
    test('弱机整球适配仍能夹到最大相机距离', () {
      const GlobeTransitionModel model = GlobeTransitionModel(
        viewportHeight: 600,
        lat: 26,
      );
      // 小目标半径在给定视口高度下需要 d>maxDistance，会被夹到上限。
      expect(model.distanceForRadius(30), closeTo(model.maxDistance, 1e-9));
    });
  });
}
