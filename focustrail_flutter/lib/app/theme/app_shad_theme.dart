import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/theme/text_styles.dart';
import 'shad_color_scheme.dart';

/// FocusTrail 生产主题的单一来源：把 DesignTokens 映射为 shadcn 主题。
///
/// - 只从 [DesignTokens] 派生颜色，禁止默认蓝紫配色进入生产。
/// - 字体使用项目五族字体（AppTextStyles），不采用 shadcn 默认 Geist。
/// - 圆角 10dp：控件与输入统一；卡片 16dp 由 AppSurface 自行覆盖。
abstract final class AppShadTheme {
  static final ShadThemeData light = _build(
    DesignTokens.light,
    Brightness.light,
  );
  static final ShadThemeData dark = _build(DesignTokens.dark, Brightness.dark);

  static ShadThemeData of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  static ShadThemeData _build(DesignTokens tokens, Brightness brightness) {
    return ShadThemeData(
      brightness: brightness,
      colorScheme: ShadColorSchemeMapper.fromTokens(
        tokens,
        brightness: brightness,
      ),
      radius: const BorderRadius.all(Radius.circular(10)),
      textTheme: _textTheme(tokens),
      disabledOpacity: 0.4,
    );
  }

  static ShadTextTheme _textTheme(DesignTokens tokens) {
    final Color fg = tokens.inkPrimary;
    final Color muted = tokens.inkSecondary;
    return ShadTextTheme(
      family: AppFonts.sans,
      h1Large: AppTextStyles.sans(
        size: 40,
        weight: FontWeight.w700,
        height: 1.08,
        letterSpacing: -0.8,
        color: fg,
      ),
      h1: AppTextStyles.sans(
        size: 34,
        weight: FontWeight.w700,
        height: 1.1,
        letterSpacing: -0.6,
        color: fg,
      ),
      h2: AppTextStyles.sans(
        size: 28,
        weight: FontWeight.w600,
        height: 1.12,
        letterSpacing: -0.4,
        color: fg,
      ),
      h3: AppTextStyles.sans(
        size: 24,
        weight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.3,
        color: fg,
      ),
      h4: AppTextStyles.sans(
        size: 20,
        weight: FontWeight.w600,
        height: 1.25,
        color: fg,
      ),
      p: AppTextStyles.sans(
        size: 14,
        weight: FontWeight.w400,
        height: 1.45,
        color: fg,
      ),
      blockquote: AppTextStyles.editorial(
        size: 20,
        weight: FontWeight.w500,
        color: fg,
      ),
      lead: AppTextStyles.sans(
        size: 16,
        weight: FontWeight.w400,
        height: 1.5,
        color: fg,
      ),
      large: AppTextStyles.sans(size: 16, color: fg),
      small: AppTextStyles.sans(size: 12, color: muted),
      muted: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
      table: AppTextStyles.mono(size: 13, color: fg),
      list: AppTextStyles.sans(size: 14, color: fg),
    );
  }
}
