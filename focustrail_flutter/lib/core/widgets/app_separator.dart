import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 标准分割线：shadcn ShadSeparator 的薄封装。
class AppSeparator extends StatelessWidget {
  const AppSeparator({
    super.key,
    this.vertical = false,
    this.indent = 0,
    this.endIndent = 0,
  });

  final bool vertical;
  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    final Widget line = vertical
        ? const ShadSeparator.vertical()
        : const ShadSeparator.horizontal();
    if (indent == 0 && endIndent == 0) return line;
    return Padding(
      padding: vertical
          ? EdgeInsets.only(top: indent, bottom: endIndent)
          : EdgeInsets.only(left: indent, right: endIndent),
      child: line,
    );
  }
}
