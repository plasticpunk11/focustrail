import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/theme/layout.dart';
import '../../core/theme/motion_tokens.dart';
import '../../core/theme/semantic_tokens.dart';
import '../../core/theme/text_styles.dart';
import 'shad_color_scheme.dart';

/// FocusTrail 生产主题的单一来源：把 DesignTokens 映射为 shadcn 主题。
///
/// - 只从 [DesignTokens] / [AppSemanticTokens] 派生颜色，禁止默认蓝紫配色进入生产。
/// - 字体使用 Allo + CJK 子集链（AppTextStyles），不采用 shadcn 默认 Geist。
/// - 主题按构建时 locale 的 CJK fallback 链动态生成（B4），避免 static final
///   缓存停留在首次语言导致 ja / zh_Hant 缺字。
/// - 圆角 12dp（控件 / 输入）；卡片 16dp、按钮 pill 由组件显式指定。
abstract final class AppShadTheme {
  static ShadThemeData get light =>
      _build(DesignTokens.light, Brightness.light);
  static ShadThemeData get dark => _build(DesignTokens.dark, Brightness.dark);

  static ShadThemeData of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  static ShadThemeData _build(DesignTokens tokens, Brightness brightness) {
    final AppSemanticTokens sem = tokens.semantic;
    final BorderRadius controlRadius = BorderRadius.circular(AppRadii.sm);
    final BorderRadius pillRadius = BorderRadius.circular(AppRadii.pill);
    return ShadThemeData(
      brightness: brightness,
      colorScheme: ShadColorSchemeMapper.fromTokens(
        tokens,
        brightness: brightness,
      ),
      radius: controlRadius,
      textTheme: _textTheme(sem),
      disabledOpacity: 0.4,
      primaryButtonTheme: ShadButtonTheme(
        decoration: ShadDecoration(
          border: ShadBorder.all(radius: pillRadius, width: 0),
        ),
      ),
      destructiveButtonTheme: ShadButtonTheme(
        decoration: ShadDecoration(
          border: ShadBorder.all(radius: pillRadius, width: 0),
        ),
      ),
      ghostButtonTheme: ShadButtonTheme(
        foregroundColor: sem.textPrimary,
        hoverForegroundColor: sem.textPrimary,
        decoration: ShadDecoration(
          border: ShadBorder.all(radius: pillRadius, width: 0),
        ),
      ),
      outlineButtonTheme: ShadButtonTheme(
        foregroundColor: sem.textPrimary,
        hoverForegroundColor: sem.textPrimary,
        decoration: ShadDecoration(
          border: ShadBorder.all(
            radius: pillRadius,
            color: sem.borderHairline,
            width: AppBorders.hairline,
          ),
        ),
      ),
      linkButtonTheme: const ShadButtonTheme(
        decoration: ShadDecoration(border: ShadBorder.none),
      ),
      inputTheme: ShadInputTheme(
        style: AppTextStyles.body(color: sem.textPrimary),
        placeholderStyle: AppTextStyles.body(color: sem.textMuted),
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: ShadDecoration(
          color: sem.surfaceDefault,
          border: ShadBorder.all(
            color: sem.borderControl,
            width: AppBorders.hairline,
            radius: controlRadius,
          ),
          focusedBorder: ShadBorder.all(
            color: sem.borderFocus,
            width: AppBorders.focus,
            radius: controlRadius,
          ),
          errorBorder: ShadBorder.all(
            color: sem.statusDanger,
            width: AppBorders.focus,
            radius: controlRadius,
          ),
        ),
      ),
      switchTheme: ShadSwitchTheme(
        thumbColor: sem.actionPrimaryInk,
        checkedTrackColor: sem.actionPrimary,
        uncheckedTrackColor: sem.surfaceRaised,
        // ShadDecorator 会把 1dp border 计入外框：50×30 + 两侧 border = 视觉 52×32。
        width: 50,
        height: 30,
        duration: MotionTokens.toggle,
        decoration: ShadDecoration(
          border: ShadBorder.all(
            color: sem.borderControl,
            width: AppBorders.hairline,
            radius: pillRadius,
            padding: EdgeInsets.zero,
          ),
        ),
      ),
      sliderTheme: ShadSliderTheme(
        thumbColor: sem.surfaceDefault,
        thumbBorderColor: sem.actionPrimary,
        activeTrackColor: sem.actionPrimary,
        inactiveTrackColor: sem.surfaceRaised,
        disabledThumbColor: sem.surfaceDefault,
        disabledThumbBorderColor: sem.textDisabled,
        disabledActiveTrackColor: sem.textDisabled,
        disabledInactiveTrackColor: sem.surfaceRaised,
        trackHeight: 4,
        thumbRadius: 10,
      ),
    );
  }

  static ShadTextTheme _textTheme(AppSemanticTokens sem) {
    final Color fg = sem.textPrimary;
    return ShadTextTheme(
      family: AppFonts.sans,
      h1Large: AppTextStyles.display(color: fg),
      h1: AppTextStyles.display(color: fg),
      h2: AppTextStyles.headline(color: fg),
      h3: AppTextStyles.title(color: fg),
      h4: AppTextStyles.title(color: fg),
      p: AppTextStyles.body(color: fg),
      blockquote: AppTextStyles.bodyLong(color: fg),
      lead: AppTextStyles.body(color: fg),
      large: AppTextStyles.body(color: fg),
      small: AppTextStyles.caption(color: sem.textSecondary),
      muted: AppTextStyles.caption(color: sem.textMuted),
      table: AppTextStyles.numericSm(color: fg),
      list: AppTextStyles.body(color: fg),
    );
  }
}
