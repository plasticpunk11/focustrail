import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../theme/design_tokens.dart';

/// 图标参数规范中心：Line 与 Two-tone 的线宽、变体、底色统一由本组件派生。
///
/// 调用方只声明「哪个图标 + 语义尺寸」，[AppIcon] 负责：
/// - **Line**：`strokeWidth` 按视觉尺寸绑定（≤16 → 2.25、18–20 → 2.0、
///   ≥24 → 1.75），`variant` 默认 `outline`，`background` 随当前主题在
///   `tokens.bgSurface`（浅）/`tokens.bgCanvas`（深）间切换，使
///   `lineDuo` / `solidTint` 的浅色向当前画布混合而非固定混白；
/// - **Two-tone**：`color` 回落到 `tokens.inkPrimary`，`lightColor` 固定取
///   `tokens.bgElevated`，构成同体系「浅灰主体 + 墨色点缀」双色，禁止使用
///   Kubai 官网默认蓝/靛；
/// - 经 [IconTheme] 注入 `size`/`color`，并完整保留调用点的 `active` /
///   `trigger` / `progress` / `interactive` / `semanticLabel` / 徽标等参数。
///
/// 点击/悬停动效由 Kubai 图标自身与 `KubaiMotionArea` 负责，本组件不拦截手势。
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth,
    this.variant,
    this.background,
    this.lightColor,
  });

  /// Kubai 图标 widget；公共组件的图标参数因此统一为 [Widget]。
  final Widget icon;
  final double? size;
  final Color? color;

  /// 可选：显式覆盖 Line 线宽（默认按 [strokeWidthFor] 从视觉尺寸派生）。
  final double? strokeWidth;

  /// 可选：显式覆盖 Line 变体（默认沿用调用点设置，即 `outline`）。
  final KubaiLineVariant? variant;

  /// 可选：显式覆盖 Line 的浅色混合底色。
  final Color? background;

  /// 可选：显式覆盖 Two-tone 的浅色主体。
  final Color? lightColor;

  /// 线宽跟文字字重：小尺寸配细实线不发虚，大尺寸克制对齐整像素。
  static double strokeWidthFor(double size) => switch (size) {
    <= 16 => 2.25,
    <= 20 => 2.0,
    _ => 1.75,
  };

  @override
  Widget build(BuildContext context) {
    final IconThemeData theme = IconTheme.of(context);
    final DesignTokens tokens = context.tokens;
    final double effectiveSize = size ?? iconSizeOf(icon) ?? theme.size ?? 24;
    // IconTheme 默认色是黑色；未显式注入颜色时按 tokens 派生，避免深色主题
    // 下 Two-tone 墨色仍停留在黑色而无法形成对比。
    final Color? themeColor = theme.color == const Color(0xFF000000)
        ? null
        : theme.color;
    final Color effectiveColor =
        color ?? iconColorOf(icon) ?? themeColor ?? tokens.inkPrimary;

    final Widget resolved = _resolveIcon(
      icon,
      size: effectiveSize,
      color: effectiveColor,
      tokens: tokens,
    );

    return IconTheme(
      data: theme.copyWith(size: effectiveSize, color: effectiveColor),
      child: resolved,
    );
  }

  Widget _resolveIcon(
    Widget icon, {
    required double size,
    required Color color,
    required DesignTokens tokens,
  }) {
    if (icon is KubaiLineIcon) {
      // 仅当调用点显式给了非默认线宽时保留，其余由规范中心按尺寸派生。
      final double derivedStroke =
          strokeWidth ??
          (icon.strokeWidth != 2 ? icon.strokeWidth : null) ??
          strokeWidthFor(size);
      return KubaiLineIcon(
        icon.icon,
        strokeWidth: derivedStroke,
        variant: variant ?? icon.variant,
        background:
            background ??
            icon.background ??
            (tokens.isDark ? tokens.bgCanvas : tokens.bgSurface),
        size: size,
        color: color,
        badgeColor: icon.badgeColor,
        semanticBadge: icon.semanticBadge,
        active: icon.active,
        trigger: icon.trigger,
        progress: icon.progress,
        interactive: icon.interactive,
        semanticLabel: icon.semanticLabel,
        key: icon.key,
      );
    }
    if (icon is KubaiDuotoneIcon) {
      return KubaiDuotoneIcon(
        icon.icon,
        lightColor: lightColor ?? icon.lightColor ?? tokens.bgElevated,
        size: size,
        color: color,
        badgeColor: icon.badgeColor,
        semanticBadge: icon.semanticBadge,
        active: icon.active,
        trigger: icon.trigger,
        progress: icon.progress,
        interactive: icon.interactive,
        semanticLabel: icon.semanticLabel,
        key: icon.key,
      );
    }
    return icon;
  }

  static double? iconSizeOf(Widget icon) => switch (icon) {
    KubaiIconWidget(:final size) => size,
    _ => null,
  };

  static Color? iconColorOf(Widget icon) => switch (icon) {
    KubaiIconWidget(:final color) => color,
    _ => null,
  };
}
