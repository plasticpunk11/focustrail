import 'package:flutter/widgets.dart';

import '../../core/theme/design_tokens.dart';

/// 自建页面骨架（无 Material Scaffold）。
///
/// 职责：背景色 + 键盘 inset。不引入 Scaffold/AppBar/SnackBar 等
/// Material 覆盖层 API，也不内置 SafeArea——由各子页面按需处理，
/// 保持与迁移前 Material Scaffold(body: Stack) 相同的几何语义。
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
  });

  final Widget body;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return ColoredBox(
      color: backgroundColor ?? tokens.semantic.surfaceCanvas,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: resizeToAvoidBottomInset
              ? MediaQuery.viewInsetsOf(context).bottom
              : 0,
        ),
        child: body,
      ),
    );
  }
}
