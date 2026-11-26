import 'package:flutter/material.dart';

import 'design_tokens_scope.dart';

/// 设计 token：与 Web 端 `src/index.css` 的 9 个 CSS 变量逐项对应。
///
/// 变量名映射：
/// `--bg-canvas` → [bgCanvas] 等。数值必须与 CSS 完全一致（含 alpha）。
@immutable
class DesignTokens extends ThemeExtension<DesignTokens> {
  const DesignTokens({
    required this.bgCanvas,
    required this.bgSurface,
    required this.bgElevated,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.hairline,
    required this.ctaBg,
    required this.ctaInk,
  });

  /// 浅色主题（CSS `:root`）。
  static const DesignTokens light = DesignTokens(
    bgCanvas: Color(0xFFF6F6F4),
    bgSurface: Color(0xFFFFFFFF),
    bgElevated: Color(0xFFECECE8),
    inkPrimary: Color(0xFF111112),
    inkSecondary: Color(0xFF5C5C62),
    inkMuted: Color(0xFF8C8C94),
    hairline: Color.fromRGBO(17, 17, 18, 0.1),
    ctaBg: Color(0xFF141416),
    ctaInk: Color(0xFFF8F8F6),
  );

  /// 深色主题（CSS `.dark`）。
  static const DesignTokens dark = DesignTokens(
    bgCanvas: Color(0xFF0A0A0B),
    bgSurface: Color(0xFF131315),
    bgElevated: Color(0xFF1C1C20),
    inkPrimary: Color(0xFFF5F5F3),
    inkSecondary: Color(0xFFA1A1A8),
    inkMuted: Color(0xFF6E6E76),
    hairline: Color.fromRGBO(255, 255, 255, 0.1),
    ctaBg: Color(0xFFF5F5F3),
    ctaInk: Color(0xFF0A0A0B),
  );

  final Color bgCanvas;
  final Color bgSurface;
  final Color bgElevated;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color hairline;
  final Color ctaBg;
  final Color ctaInk;

  /// 当前 token 集是否为深色主题。
  ///
  /// 迁移期替代 feature 内的 `Theme.of(context).brightness`（§10.1 禁止
  /// feature 直接 import material）：tokens 与主题同源派生，同一 token
  /// 集唯一对应一个亮度。以 bgCanvas 判定，避免依赖 identity。
  bool get isDark => bgCanvas == dark.bgCanvas;

  /// token 顺序固定，供主题 Demo 与单测使用。
  static const List<String> tokenOrder = <String>[
    'bg-canvas',
    'bg-surface',
    'bg-elevated',
    'ink-primary',
    'ink-secondary',
    'ink-muted',
    'hairline',
    'cta-bg',
    'cta-ink',
  ];

  Map<String, Color> get byName => <String, Color>{
    'bg-canvas': bgCanvas,
    'bg-surface': bgSurface,
    'bg-elevated': bgElevated,
    'ink-primary': inkPrimary,
    'ink-secondary': inkSecondary,
    'ink-muted': inkMuted,
    'hairline': hairline,
    'cta-bg': ctaBg,
    'cta-ink': ctaInk,
  };

  static DesignTokens of(BuildContext context) {
    // P11 起 token 由根级 [DesignTokensScope]（InheritedWidget）注入，
    // 不再依赖 Material Theme 的 extension；scope 缺席时回退读取
    // Theme extension（测试 Harness / 旧注入路径）。
    final DesignTokensScope? scope = context
        .dependOnInheritedWidgetOfExactType<DesignTokensScope>();
    if (scope != null) return scope.tokens;
    final ThemeData theme = Theme.of(context);
    return theme.extension<DesignTokens>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  DesignTokens copyWith({
    Color? bgCanvas,
    Color? bgSurface,
    Color? bgElevated,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkMuted,
    Color? hairline,
    Color? ctaBg,
    Color? ctaInk,
  }) {
    return DesignTokens(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgSurface: bgSurface ?? this.bgSurface,
      bgElevated: bgElevated ?? this.bgElevated,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      hairline: hairline ?? this.hairline,
      ctaBg: ctaBg ?? this.ctaBg,
      ctaInk: ctaInk ?? this.ctaInk,
    );
  }

  @override
  DesignTokens lerp(DesignTokens? other, double t) {
    if (other == null) {
      return this;
    }
    return DesignTokens(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      ctaBg: Color.lerp(ctaBg, other.ctaBg, t)!,
      ctaInk: Color.lerp(ctaInk, other.ctaInk, t)!,
    );
  }
}

extension DesignTokensContext on BuildContext {
  DesignTokens get tokens => DesignTokens.of(this);
}
