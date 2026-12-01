import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/theme/design_tokens.dart';

/// 把 FocusTrail 的 9 个颜色 token 映射为 shadcn 语义色。
///
/// 映射表见 `docs/flutter-shadcn-ui-execution-plan.md` §5.2。
/// 扩展语义（focusRing / scrim / destructive / success 等）通过
/// [ShadColorScheme.custom] 承载，不新增 DesignTokens 字段——
/// 后者必须保持 9 项以维持 Web CSS 对齐与 golden 测试。
abstract final class ShadColorSchemeMapper {
  static ShadColorScheme fromTokens(
    DesignTokens t, {
    required Brightness brightness,
  }) {
    final bool dark = brightness == Brightness.dark;
    return ShadColorScheme(
      background: t.bgCanvas,
      foreground: t.inkPrimary,
      card: t.bgSurface,
      cardForeground: t.inkPrimary,
      popover: t.bgElevated,
      popoverForeground: t.inkPrimary,
      primary: t.ctaBg,
      primaryForeground: t.ctaInk,
      secondary: t.bgElevated,
      secondaryForeground: t.inkSecondary,
      muted: t.bgElevated,
      mutedForeground: t.inkMuted,
      accent: t.bgElevated,
      accentForeground: t.inkPrimary,
      // 危险操作：深色下用暖红提亮，浅色下用深红，都不依赖单一红色表达语义。
      destructive: dark ? const Color(0xFFE5484D) : const Color(0xFFC42B32),
      destructiveForeground: dark ? t.inkPrimary : t.ctaInk,
      border: t.hairline,
      input: t.hairline,
      ring: t.inkPrimary,
      selection: t.inkPrimary.withValues(alpha: 0.18),
      custom: <String, Color>{
        'focusRing': t.inkPrimary,
        'scrim': const Color(0xFF000000).withValues(alpha: dark ? 0.62 : 0.32),
        'hover': t.bgElevated,
        'pressed': t.hairline,
        'selected': t.bgElevated,
        'success': dark ? const Color(0xFF3FB950) : const Color(0xFF1A7F37),
        'successForeground': t.ctaInk,
        'inkMuted': t.inkMuted,
      },
    );
  }
}
