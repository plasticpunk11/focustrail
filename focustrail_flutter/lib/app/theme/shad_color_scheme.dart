import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/theme/semantic_tokens.dart';

/// 把 FocusTrail 的 9 个颜色 token 映射为 shadcn 语义色。
///
/// 扩展语义（focusRing / scrim / destructive / success 等）通过
/// [ShadColorScheme.custom] 承载，不新增 DesignTokens 字段——
/// 后者必须保持 9 项以维持 Web CSS 对齐与 golden 测试。
/// B4 起 `destructive` / `success` / `mutedForeground` 统一走
/// [AppSemanticTokens]，不再保留两套红 / 绿。
abstract final class ShadColorSchemeMapper {
  static ShadColorScheme fromTokens(
    DesignTokens t, {
    required Brightness brightness,
  }) {
    final AppSemanticTokens sem = t.semantic;
    return ShadColorScheme(
      background: sem.surfaceCanvas,
      foreground: sem.textPrimary,
      card: sem.surfaceDefault,
      cardForeground: sem.textPrimary,
      popover: sem.surfaceRaised,
      popoverForeground: sem.textPrimary,
      primary: sem.actionPrimary,
      primaryForeground: sem.actionPrimaryInk,
      secondary: sem.surfaceRaised,
      secondaryForeground: sem.textSecondary,
      muted: sem.surfaceRaised,
      mutedForeground: sem.textMuted,
      accent: sem.surfaceRaised,
      accentForeground: sem.textPrimary,
      destructive: sem.actionDestructive,
      destructiveForeground: sem.actionDestructiveInk,
      border: sem.borderHairline,
      input: sem.borderControl,
      ring: sem.borderFocus,
      selection: sem.textPrimary.withValues(alpha: 0.18),
      custom: <String, Color>{
        'focusRing': sem.borderFocus,
        'scrim': sem.surfaceScrim,
        'hover': sem.surfaceRaised,
        'pressed': sem.statePressed,
        'selected': sem.stateSelected,
        'success': sem.statusSuccess,
        'successForeground': sem.textOnCta,
        'textMuted': sem.textMuted,
        'inkMuted': sem.textMuted,
      },
    );
  }
}
