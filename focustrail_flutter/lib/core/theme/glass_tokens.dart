import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'design_tokens.dart';
import 'semantic_tokens.dart';

/// 毛玻璃变体（`docs/design.md` §3.5.1）。
enum GlassVariant { regular, thick, clear }

/// 毛玻璃渲染质量：完整模糊 / 纯色回退。
enum GlassQuality { full, solid }

/// 单个玻璃变体在指定主题下的解析结果。
@immutable
class GlassSpec {
  const GlassSpec({
    required this.variant,
    required this.blurSigma,
    required this.fill,
    required this.border,
    required this.highlight,
    required this.fallback,
    required this.saturation,
    required this.allowedTextColor,
  });

  final GlassVariant variant;
  final double blurSigma;
  final Color fill;
  final Color border;
  final Color highlight;
  final Color fallback;
  final double saturation;

  /// 该变体允许的最弱文字色（对比度按最坏背景校验）。
  final Color allowedTextColor;
}

/// 毛玻璃 token（§3.5）：blur sigma / 填充 / 描边高光 / 回退色 / 饱和度。
abstract final class GlassTokens {
  static const double regularSigma = 24;
  static const double thickSigma = 24;
  static const double clearSigma = 12;
  static const double saturation = 1.3;

  /// `glass.clear` 在亮背景上叠加的 35% 黑遮罩。
  static const Color mediaScrim = Color(0x59000000);

  static const Color _darkSurface = Color(0xFF131315);

  static GlassSpec spec(GlassVariant variant, DesignTokens tokens) {
    final AppSemanticTokens sem = tokens.semantic;
    return switch (variant) {
      GlassVariant.regular => GlassSpec(
        variant: variant,
        blurSigma: regularSigma,
        fill: tokens.isDark
            ? const Color.fromRGBO(19, 19, 21, 0.72)
            : const Color.fromRGBO(255, 255, 255, 0.72),
        border: tokens.isDark
            ? const Color.fromRGBO(255, 255, 255, 0.12)
            : const Color.fromRGBO(17, 17, 18, 0.08),
        highlight: tokens.isDark
            ? const Color.fromRGBO(255, 255, 255, 0.18)
            : const Color.fromRGBO(255, 255, 255, 0.80),
        fallback: sem.surfaceDefault,
        saturation: saturation,
        allowedTextColor: sem.textPrimary,
      ),
      GlassVariant.thick => GlassSpec(
        variant: variant,
        blurSigma: thickSigma,
        fill: tokens.isDark
            ? const Color.fromRGBO(19, 19, 21, 0.94)
            : const Color.fromRGBO(255, 255, 255, 0.94),
        border: tokens.isDark
            ? const Color.fromRGBO(255, 255, 255, 0.12)
            : const Color.fromRGBO(17, 17, 18, 0.08),
        highlight: tokens.isDark
            ? const Color.fromRGBO(255, 255, 255, 0.18)
            : const Color.fromRGBO(255, 255, 255, 0.80),
        fallback: sem.surfaceDefault,
        saturation: saturation,
        allowedTextColor: sem.textMuted,
      ),
      GlassVariant.clear => GlassSpec(
        variant: variant,
        blurSigma: clearSigma,
        fill: const Color.fromRGBO(10, 10, 11, 0.44),
        border: const Color.fromRGBO(255, 255, 255, 0.20),
        highlight: const Color.fromRGBO(255, 255, 255, 0.24),
        fallback: tokens.isDark ? sem.surfaceCanvas : _darkSurface,
        saturation: saturation,
        allowedTextColor: sem.textOnMedia,
      ),
    };
  }

  /// 根级「减弱透明度 / 低端机」开关；B6 由根级 provider 注入，B16 接设置。
  static GlassQuality resolveQuality(
    BuildContext context, {
    GlassQuality? override,
    bool? reduceTransparency,
    bool? lowEndDevice,
  }) {
    if (override != null) return override;
    final GlassQualityScope? scope = GlassQualityScope.maybeOf(context);
    final bool reduce =
        reduceTransparency ?? scope?.reduceTransparency ?? false;
    final bool lowEnd = lowEndDevice ?? scope?.lowEndDevice ?? false;
    if (reduce ||
        lowEnd ||
        kIsWeb ||
        MediaQuery.maybeHighContrastOf(context) == true) {
      return GlassQuality.solid;
    }
    return GlassQuality.full;
  }

  /// 饱和度矩阵（1.2–1.5×），不改变文字色相。
  static List<double> saturationMatrix(double s) {
    const double lr = 0.213;
    const double lg = 0.715;
    const double lb = 0.072;
    final double inv = 1 - s;
    return <double>[
      lr * inv + s,
      lg * inv,
      lb * inv,
      0,
      0,
      lr * inv,
      lg * inv + s,
      lb * inv,
      0,
      0,
      lr * inv,
      lg * inv,
      lb * inv + s,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ];
  }
}

/// 根级玻璃质量信号（B4 提供，B6 挂到 app 根；测试可直接包裹）。
class GlassQualityScope extends InheritedWidget {
  const GlassQualityScope({
    super.key,
    this.reduceTransparency = false,
    this.lowEndDevice = false,
    required super.child,
  });

  final bool reduceTransparency;
  final bool lowEndDevice;

  static GlassQualityScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassQualityScope>();

  @override
  bool updateShouldNotify(GlassQualityScope oldWidget) =>
      reduceTransparency != oldWidget.reduceTransparency ||
      lowEndDevice != oldWidget.lowEndDevice;
}
