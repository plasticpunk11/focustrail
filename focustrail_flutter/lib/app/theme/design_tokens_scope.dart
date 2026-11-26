import 'package:flutter/widgets.dart';

import 'design_tokens.dart';

/// 根级 token 注入入口（迁移计划 §5.1 / §3.3）。
///
/// P11 移除 flutter `Theme(data: AppTheme)` 兼容桥后，token 改由本
/// InheritedWidget 在 `ShadApp.router` builder 内挂载，向自定义绘制、
/// core 薄封装与测试 Harness 提供同一份 [DesignTokens]。
/// 读取入口仍是 `context.tokens`（[DesignTokens.of] 先查 scope）。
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
