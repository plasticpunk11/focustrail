import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/design_tokens.dart';
import '../theme/glass_tokens.dart';
import '../theme/layout.dart';

/// 共享毛玻璃表面（`docs/design.md` §3.5，B4 落地）。
///
/// 统一封装 `ClipRRect → 饱和度矩阵 → BackdropFilter(blur) → 半透明填充 +
/// 顶部高光描边`；`solid` 回退走同一布局，只切换为不透明 `surface.default` +
/// `border.hairline`。页面禁止直接使用 `BackdropFilter`。
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.variant = GlassVariant.regular,
    this.quality,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadii.md)),
    this.padding,
    this.width,
    this.height,
    this.alignment,
    this.showShadow = false,
    this.backdropScrim = false,
  });

  final Widget child;
  final GlassVariant variant;

  /// 显式指定质量；null 时由 [GlassTokens.resolveQuality] 根据根级信号决定。
  final GlassQuality? quality;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;

  /// 是否使用 `shadow.glass`（悬浮玻璃托盘 / Sheet 浮层）。
  final bool showShadow;

  /// `glass.clear` 在亮照片 / 地图背景上叠加 35% 黑遮罩。
  final bool backdropScrim;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final GlassSpec spec = GlassTokens.spec(variant, tokens);
    final GlassQuality effectiveQuality =
        quality ?? GlassTokens.resolveQuality(context);
    final bool solid = effectiveQuality == GlassQuality.solid;

    final BoxDecoration decoration = BoxDecoration(
      color: solid ? spec.fallback : spec.fill,
      borderRadius: borderRadius,
      border: Border.all(
        color: solid ? tokens.borderHairline : spec.border,
        width: AppBorders.hairline,
      ),
      boxShadow: showShadow ? AppShadows.glass(tokens) : null,
    );

    Widget content = Container(
      width: width,
      height: height,
      padding: padding,
      alignment: alignment,
      decoration: decoration,
      child: child,
    );

    if (solid) return content;

    content = Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        content,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: AppBorders.hairline,
          child: IgnorePointer(child: ColoredBox(color: spec.highlight)),
        ),
      ],
    );

    final Widget blurred = BackdropFilter(
      filter: ui.ImageFilter.blur(
        sigmaX: spec.blurSigma,
        sigmaY: spec.blurSigma,
      ),
      child: backdropScrim
          ? Stack(
              children: <Widget>[
                const Positioned.fill(
                  child: ColoredBox(color: GlassTokens.mediaScrim),
                ),
                content,
              ],
            )
          : content,
    );

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: borderRadius,
        child: ColorFiltered(
          colorFilter: ColorFilter.matrix(
            GlassTokens.saturationMatrix(spec.saturation),
          ),
          child: blurred,
        ),
      ),
    );
  }
}
