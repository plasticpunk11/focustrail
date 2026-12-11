import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/design_tokens.dart';

/// 标准底部 Sheet 入口：shadcn `showShadSheet` 的薄封装
/// （迁移计划 §6：`showModalBottomSheet / AppBottomSheet` → `AppSheet`）。
///
/// 统一贴底、顶部圆角 24、最大宽度 430（窄屏占满）、背景与 barrier 来自
/// DesignTokens；拖动关闭、barrier 点击、返回键由 ShadSheet 提供。
/// feature 不直接调用 `showShadSheet`。
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  EdgeInsets? padding,
}) {
  final double width = MediaQuery.sizeOf(context).width;
  return showShadSheet<T>(
    context: context,
    useRootNavigator: true,
    backgroundColor: context.tokens.bgSurface,
    barrierColor: const Color(0xB3000000),
    builder: (BuildContext sheetContext) => ShadSheet(
      constraints: BoxConstraints(
        minWidth: width < 430 ? width : 430,
        maxWidth: 430,
        maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.9,
      ),
      radius: const BorderRadius.vertical(top: Radius.circular(24)),
      // 旧 AppBottomSheet 由 AppSheet 自己负责 padding；ShadSheet 默认
      // padding 会叠加导致 430dp 内内容溢出，故清零交由 [AppSheet]。
      padding: EdgeInsets.zero,
      closeIcon: const SizedBox.shrink(),
      child: AppSheet(
        padding: padding ?? const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: builder(sheetContext),
      ),
    ),
  );
}

/// Sheet 内容容器：顶部拖动指示条 + 可滚动正文（与 Web 移动端抽屉一致）。
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 24),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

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

/// 编辑器类 Sheet：内容自己管理滚动与固定底栏。
///
/// 与 [showAppSheet] 的区别是不再包一层滚动视图，改为撑满 90% 高度，
/// 交给内部 `Column(Expanded(scroll), footer)` 布局。
Future<T?> showAppSheetFrame<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final double width = MediaQuery.sizeOf(context).width;
  return showShadSheet<T>(
    context: context,
    useRootNavigator: true,
    backgroundColor: context.tokens.bgSurface,
    barrierColor: const Color(0xB3000000),
    builder: (BuildContext sheetContext) {
      final MediaQueryData media = MediaQuery.of(sheetContext);
      // ShadSheet 内部会把 child 放进滚动视口，这里给编辑器一个确定的
      // 高度，内部才能使用 Expanded + 固定底栏。
      final double available =
          media.size.height - media.viewInsets.bottom;
      return ShadSheet(
        constraints: BoxConstraints(
          minWidth: width < 430 ? width : 430,
          maxWidth: 430,
          maxHeight: media.size.height * 0.92,
        ),
        radius: const BorderRadius.vertical(top: Radius.circular(24)),
        padding: EdgeInsets.zero,
        closeIcon: const SizedBox.shrink(),
        child: SizedBox(
          height: available * 0.8,
          child: AppSheetFrame(child: builder(sheetContext)),
        ),
      );
    },
  );
}

/// 撑满 Sheet 的内容容器：拖动条 + 自适应正文。
class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 6),
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: tokens.inkMuted.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}
