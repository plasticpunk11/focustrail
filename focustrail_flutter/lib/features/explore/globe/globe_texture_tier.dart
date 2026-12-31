import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// 地球纹理分档：
/// - [high] 桌面/高端：day/night 4K，normal/data/dark/cloud 2K（≈105 MiB 含 mipmap）。
/// - [medium] 移动默认：day/night 2K，normal/data/dark/cloud/noise 降到 1K（≈33 MiB，满足 §4.3 ≤40）。
/// - [low] 弱机/降级：全部 1K 或更小（≈10 MiB）。
///
/// A1 确认高配 4K day/night；A6 增加 [low] 与 medium 的辅助纹理降采样，
/// 通过 `instantiateImageCodec(targetWidth)` 在解码期降分辨率，不新增资产文件。
enum GlobeTextureTier { high, medium, low }

/// 地球纹理分档策略（纯函数，便于单测）。
///
/// 只保留分档 / 内存预算 / 清晰度计算，供 `flutter_scene` 场景路径使用。
abstract final class GlobeTextureTiers {
  /// 各档位实际加载的纹理 key（用于内存预算估算）。
  static const List<String> assets = [
    'day',
    'night',
    'normal',
    'data',
    'dark',
    'cloud',
    'noise',
  ];

  /// A6：解码期降采样宽度（0 表示按原尺寸解码）。medium/low 把辅助纹理
  /// 降到 1K 或更小，控制显存；day/night 在 medium 保持 2K 以保城市灯锐度。
  static int _decodeWidthFor(String key, GlobeTextureTier tier) {
    switch (tier) {
      case GlobeTextureTier.high:
        return 0;
      case GlobeTextureTier.medium:
        return key == 'day' || key == 'night' ? 0 : 1024;
      case GlobeTextureTier.low:
        return key == 'day' || key == 'night' ? 1024 : 512;
    }
  }

  /// 该档下每张贴图的标称像素尺寸（用于内存预算与无 GPU 单测）。
  static (int width, int height) _nominalSizeFor(
    String key,
    GlobeTextureTier tier,
  ) {
    final bool wide = key == 'noise';
    final int base = tier == GlobeTextureTier.high
        ? (key == 'day' || key == 'night' ? 4096 : 2048)
        : 2048;
    final int decoded = _decodeWidthFor(key, tier);
    final int width = decoded == 0 ? base : decoded;
    final int height = wide ? width : width ~/ 2;
    return (width, height);
  }

  /// 解码后的纹理驻留显存（RGBA8 估算，不含 mipmap）。供 A6 内存预算单测。
  static double computeTextureMemoryMiB(GlobeTextureTier tier) {
    double sum = 0;
    for (final key in assets) {
      final (w, h) = _nominalSizeFor(key, tier);
      sum += (w * h * 4) / (1024 * 1024);
    }
    return sum;
  }

  /// 当前档位 day 贴图的像素宽度（交接清晰度计算用）。
  static int dayTextureWidthFor(GlobeTextureTier tier) => switch (tier) {
    GlobeTextureTier.high => 4096,
    GlobeTextureTier.medium => 2048,
    GlobeTextureTier.low => 1024,
  };

  /// 分档规则（纯函数，便于单测）：桌面且短边物理像素 ≥700 走高配 4K；
  /// 移动且物理短边 <700 走低配；其余中配。
  static GlobeTextureTier resolveTier({
    required bool desktop,
    required double physicalShortSide,
    GlobeTextureTier? override,
  }) {
    if (override != null) return override;
    if (desktop && physicalShortSide >= 700) return GlobeTextureTier.high;
    if (!desktop && physicalShortSide < 700) return GlobeTextureTier.low;
    return GlobeTextureTier.medium;
  }

  /// 按「首屏/交接所需中心角分辨率」选档（修正 A6 的 `kIsWeb = 桌面`）。
  ///
  /// - 横向大视口（桌面、横屏平板）才需要 4K day：短边物理 ≥700 且长边 ≥1280；
  /// - 竖屏/小屏（含高 DPR 手机）最多 medium：短边物理 ≥500，否则 low；
  /// - Web 不再一律当桌面：`defaultTargetPlatform` 已能区分移动浏览器，
  ///   由 [isWeb] 仅用于把「Web 桌面」与「原生桌面」区分记录，不参与升档。
  static GlobeTextureTier resolveTierForViewport({
    required ui.Size logicalSize,
    required double devicePixelRatio,
    required TargetPlatform platform,
    GlobeTextureTier? override,
    bool isWeb = false,
  }) {
    if (override != null) return override;
    final double dpr = devicePixelRatio > 0 ? devicePixelRatio : 1.0;
    final double shortSide =
        math.min(logicalSize.width, logicalSize.height) * dpr;
    final double longSide =
        math.max(logicalSize.width, logicalSize.height) * dpr;
    // 不再用 `kIsWeb` 强判桌面：Web 上 `defaultTargetPlatform` 已能区分
    // 桌面浏览器（windows/macOS/linux）与移动浏览器（android/iOS）。
    final bool desktopPlatform =
        platform == TargetPlatform.windows ||
        platform == TargetPlatform.macOS ||
        platform == TargetPlatform.linux;
    final bool desktopViewport =
        desktopPlatform && shortSide >= 700 && longSide >= 1280;
    if (desktopViewport && shortSide >= 700) {
      // B6：Web 是开发预览端，1440×900 的球体屏幕半径约 350 px，
      // 2K day/night + 1K 辅助贴图已经过采样；4K 只会让首屏多传
      // 约 8 MB。原生桌面仍走高配 4K。
      return isWeb ? GlobeTextureTier.medium : GlobeTextureTier.high;
    }
    if (shortSide >= 500) return GlobeTextureTier.medium;
    return GlobeTextureTier.low;
  }

  /// 3.5 视口/DPR 变化后换档的防抖延迟：窗口尺寸连续变化时只在停下后重算一次。
  static const Duration tierRecheckDelay = Duration(milliseconds: 350);

  /// 3.5（P15）：视口/DPR 变化后是否需要换档（纯函数，便于单测）。
  ///
  /// 返回 `null` 表示维持当前档（含已钉住 `override` 时）；否则返回新档。
  /// 换档会重建引擎（同进程管线缓存复用），所以只在值真的变化时返回。
  static GlobeTextureTier? nextTierForViewport({
    required GlobeTextureTier current,
    required ui.Size logicalSize,
    required double devicePixelRatio,
    required TargetPlatform platform,
    GlobeTextureTier? override,
    bool isWeb = false,
  }) {
    final GlobeTextureTier resolved = resolveTierForViewport(
      logicalSize: logicalSize,
      devicePixelRatio: devicePixelRatio,
      platform: platform,
      override: override,
      isWeb: isWeb,
    );
    return resolved == current ? null : resolved;
  }

  /// 运行时实际档位：按隐式视图的逻辑尺寸 + DPR + 平台判定。
  static GlobeTextureTier detectTier() {
    final view = ui.PlatformDispatcher.instance.implicitView;
    final double dpr = view?.devicePixelRatio ?? 1.0;
    final ui.Size physical = view?.physicalSize ?? ui.Size.zero;
    final ui.Size logical = dpr > 0 ? physical / dpr : ui.Size.zero;
    return resolveTierForViewport(
      logicalSize: logical,
      devicePixelRatio: dpr,
      platform: defaultTargetPlatform,
      isWeb: kIsWeb,
    );
  }
}
