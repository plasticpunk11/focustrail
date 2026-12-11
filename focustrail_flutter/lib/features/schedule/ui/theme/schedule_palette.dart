import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../domain/models/enums.dart';

/// 分类色在日程块上的具体呈现。
class ScheduleTagTheme {
  const ScheduleTagTheme({
    required this.dot,
    required this.surface,
    required this.border,
    required this.text,
  });

  /// 左侧实心竖条 / 圆点。
  final Color dot;

  /// 块底色（极浅）。
  final Color surface;
  final Color border;
  final Color text;
}

/// 六色低饱和分类色，与参考实现的 Tailwind 色阶对齐。
ScheduleTagTheme scheduleTagTheme(BuildContext context, TagColorKey key) {
  final DesignTokens tokens = context.tokens;
  final bool dark = tokens.isDark;

  final (Color lightDot, Color lightSurface) = switch (key) {
    TagColorKey.obsidian => (const Color(0xFF18181B), const Color(0xFFF4F4F5)),
    TagColorKey.cobalt => (const Color(0xFF0284C7), const Color(0xFFF0F9FF)),
    TagColorKey.moss => (const Color(0xFF059669), const Color(0xFFECFDF5)),
    TagColorKey.amber => (const Color(0xFFD97706), const Color(0xFFFFFBEB)),
    TagColorKey.rose => (const Color(0xFFE11D48), const Color(0xFFFFF1F2)),
    TagColorKey.violet => (const Color(0xFF7C3AED), const Color(0xFFF5F3FF)),
  };

  final Color dot = dark
      ? Color.alphaBlend(
          const Color(0xFFFFFFFF).withValues(alpha: 0.36),
          lightDot,
        )
      : lightDot;
  final Color surface = dark
      ? Color.alphaBlend(dot.withValues(alpha: 0.14), tokens.bgCanvas)
      : lightSurface;
  final Color border = dark
      ? dot.withValues(alpha: 0.38)
      : lightDot.withValues(alpha: 0.2);

  return ScheduleTagTheme(
    dot: dot,
    surface: surface,
    border: border,
    text: tokens.inkPrimary,
  );
}
