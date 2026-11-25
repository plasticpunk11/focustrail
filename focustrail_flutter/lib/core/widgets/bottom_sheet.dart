import 'package:flutter/material.dart';

import '../../app/theme/design_tokens.dart';

/// 真·底部抽屉（探索筛选 / 专注 More Menu / 结束确认复用）。
///
/// 与 Web 的移动端抽屉一致：贴底、顶部圆角 24、最大宽度 430。
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool useSafeArea = true,
}) {
  final DesignTokens tokens = context.tokens;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    backgroundColor: tokens.bgSurface,
    barrierColor: const Color(0xB3000000),
    constraints: const BoxConstraints(maxWidth: 430),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext sheetContext) =>
        AppBottomSheet(child: builder(sheetContext)),
  );
}

class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 24),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: tokens.inkMuted.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Flexible(
          child: SingleChildScrollView(padding: padding, child: child),
        ),
      ],
    );
  }
}
