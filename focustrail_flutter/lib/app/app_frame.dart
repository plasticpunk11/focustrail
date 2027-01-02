import 'package:flutter/widgets.dart';

import '../core/theme/design_tokens.dart';
import '../core/theme/layout.dart';

/// 移动优先的 430dp 居中画框（对应 Web 的 `max-w-[430px]`）。
///
/// 手机上全宽；平板/折叠屏上居中并显示左右 hairline 分隔。
class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final sem = tokens.semantic;

    return ColoredBox(
      color: sem.surfaceCanvas,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth > kAppMaxWidth;
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: kAppMaxWidth,
                maxHeight: constraints.maxHeight,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: wide
                      ? Border(
                          left: BorderSide(color: sem.borderHairline),
                          right: BorderSide(color: sem.borderHairline),
                        )
                      : null,
                ),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}
