import 'package:flutter/widgets.dart';

export 'semantic_tokens.dart' show DesignTokensSemantics;

/// 设计 token：与 Web 端 `src/index.css` 的 9 个 CSS 变量逐项对应。
///
/// 变量名映射：
/// `--bg-canvas` → [bgCanvas] 等。数值必须与 CSS 完全一致（含 alpha）。
///
/// 纯 widgets 实现（不继承 Material 的 `ThemeExtension`）：token 是底层
/// 设计常量，core 层不得为了主题回退引入 Material。读取统一走
/// [DesignTokensScope]（根级注入），见 [DesignTokens.of]。
@immutable
class DesignTokens {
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
    this.success = const Color(0xFF3F6B52),
    this.warning = const Color(0xFF8A6532),
    this.danger = const Color(0xFF9B463D),
  });

  /// 浅色主题（CSS `:root`）。
  static const DesignTokens light = DesignTokens(
    bgCanvas: Color(0xFFF6F6F4),
    bgSurface: Color(0xFFFFFFFF),
    bgElevated: Color(0xFFECECE8),
    inkPrimary: Color(0xFF111112),
    inkSecondary: Color(0xFF5C5C62),
    // 原 #8C8C94 在 12px 小字上对比度仅约 3:1，加深到 4.6:1。
    inkMuted: Color(0xFF6E6E76),
    hairline: Color.fromRGBO(17, 17, 18, 0.1),
    ctaBg: Color(0xFF141416),
    ctaInk: Color(0xFFF8F8F6),
    success: Color(0xFF3F6B52),
    warning: Color(0xFF806037),
    danger: Color(0xFF9B463D),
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
    success: Color(0xFF9BC7A9),
    warning: Color(0xFFD6B783),
    danger: Color(0xFFE0A198),
  );

  /// 底部面板 / Sheet 的统一遮罩（32% 黑）。
  ///
  /// 不放进 [tokenOrder]（保持与 Web `index.css` 的 9 个 CSS 变量 1:1），
  /// 由 `docs/page-transition-motion-design.md` §5.3 / §10 #13 定值。
  static const Color scrim = Color(0x52000000);

  final Color bgCanvas;
  final Color bgSurface;
  final Color bgElevated;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color hairline;
  final Color ctaBg;
  final Color ctaInk;
  final Color success;
  final Color warning;
  final Color danger;

  /// 当前 token 集是否为深色主题。
  ///
  /// tokens 与主题同源派生，同一 token 集唯一对应一个亮度。
  /// 以 bgCanvas 判定，避免依赖 identity。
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

  /// 读取当前 token：优先根级 [DesignTokensScope]。
  ///
  /// scope 缺席时（测试 Harness / 极早的构建阶段）按平台亮度回退到内置
  /// token 集；不再依赖 Material Theme extension。
  static DesignTokens of(BuildContext context) {
    final DesignTokensScope? scope = context
        .dependOnInheritedWidgetOfExactType<DesignTokensScope>();
    if (scope != null) return scope.tokens;
    final Brightness brightness =
        MediaQuery.maybeOf(context)?.platformBrightness ?? Brightness.dark;
    return brightness == Brightness.dark ? dark : light;
  }

  @override
  bool operator ==(Object other) =>
      other is DesignTokens &&
      other.bgCanvas == bgCanvas &&
      other.bgSurface == bgSurface &&
      other.bgElevated == bgElevated &&
      other.inkPrimary == inkPrimary &&
      other.inkSecondary == inkSecondary &&
      other.inkMuted == inkMuted &&
      other.hairline == hairline &&
      other.ctaBg == ctaBg &&
      other.ctaInk == ctaInk &&
      other.success == success &&
      other.warning == warning &&
      other.danger == danger;

  @override
  int get hashCode => Object.hash(
    bgCanvas,
    bgSurface,
    bgElevated,
    inkPrimary,
    inkSecondary,
    inkMuted,
    hairline,
    ctaBg,
    ctaInk,
    success,
    warning,
    danger,
  );
}

/// 根级 token 注入入口（迁移计划 §5.1 / §3.3）。
///
/// 由 `ShadApp.router` builder 挂载；core 层封装与测试 Harness 提供同一份
/// [DesignTokens]。读取入口是 `context.tokens`（[DesignTokens.of]）。
class DesignTokensScope extends InheritedWidget {
  const DesignTokensScope({
    super.key,
    required this.tokens,
    required super.child,
  });

  final DesignTokens tokens;

  static DesignTokensScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DesignTokensScope>();

  @override
  bool updateShouldNotify(DesignTokensScope oldWidget) =>
      tokens != oldWidget.tokens;
}

extension DesignTokensContext on BuildContext {
  DesignTokens get tokens => DesignTokens.of(this);
}
