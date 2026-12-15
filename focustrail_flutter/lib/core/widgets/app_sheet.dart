import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/design_tokens.dart';
import '../theme/layout.dart';
import '../theme/motion_tokens.dart';

/// 标准底部 Sheet 入口：shadcn `showShadSheet` 的薄封装
/// （迁移计划 §6：`showModalBottomSheet / AppBottomSheet` → `AppSheet`）。
///
/// 统一贴底、顶部圆角 24、最大宽度 [kAppMaxWidth]（窄屏占满）、背景与 barrier
/// 来自 DesignTokens；拖动关闭、barrier 点击、返回键由 ShadSheet 提供。
/// feature 不直接调用 `showShadSheet`。
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  EdgeInsets? padding,
}) {
  return _showShadSheet<T>(
    context,
    heightRatio: kSheetHeightRatio,
    builder: (BuildContext sheetContext) => AppSheet(
      padding: padding ?? const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: builder(sheetContext),
    ),
  );
}

/// 编辑器类 Sheet：内容自己管理滚动与固定底栏。
///
/// 与 [showAppSheet] 的区别是不再包一层滚动视图，改为撑满
/// [kSheetFrameHeightRatio] 高度，交给内部 `Column(Expanded(scroll), footer)`。
Future<T?> showAppSheetFrame<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return _showShadSheet<T>(
    context,
    heightRatio: kSheetFrameHeightRatio,
    builder: (BuildContext sheetContext) {
      final MediaQueryData media = MediaQuery.of(sheetContext);
      final double available = media.size.height - media.viewInsets.bottom;
      // ShadSheet 内部会把 child 放进滚动视口，这里给编辑器一个确定的高度，
      // 内部才能使用 Expanded + 固定底栏。
      return SizedBox(
        height: available * kSheetFrameHeightRatio,
        child: AppSheetFrame(child: builder(sheetContext)),
      );
    },
  );
}

/// 两个入口共用的 `showShadSheet` 参数（圆角 / barrier / 宽度约束 / 拖动条 padding）。
Future<T?> _showShadSheet<T>(
  BuildContext context, {
  required double heightRatio,
  required WidgetBuilder builder,
}) {
  final double width = MediaQuery.sizeOf(context).width;
  return showShadSheet<T>(
    context: context,
    useRootNavigator: true,
    backgroundColor: context.tokens.bgSurface,
    barrierColor: const Color(0xB3000000),
    animateIn: const [
      SlideEffect(
        begin: Offset(0, 1),
        end: Offset.zero,
        duration: MotionTokens.sheetIn,
        curve: MotionTokens.easeDrawer,
      ),
    ],
    animateOut: const [
      SlideEffect(
        begin: Offset.zero,
        end: Offset(0, 1),
        duration: MotionTokens.sheetOut,
        curve: MotionTokens.easeDrawer,
      ),
    ],
    builder: (BuildContext sheetContext) => ShadSheet(
      constraints: BoxConstraints(
        minWidth: width < kAppMaxWidth ? width : kAppMaxWidth,
        maxWidth: kAppMaxWidth,
        maxHeight: MediaQuery.sizeOf(sheetContext).height * heightRatio,
      ),
      radius: const BorderRadius.vertical(top: Radius.circular(24)),
      // 旧 AppBottomSheet 由 AppSheet 自己负责 padding；ShadSheet 默认
      // padding 会叠加导致 kAppMaxWidth 内内容溢出，故清零交给内容容器。
      padding: EdgeInsets.zero,
      closeIcon: const SizedBox.shrink(),
      child: builder(sheetContext),
    ),
  );
}

/// 顶部拖动指示条（两个内容容器共用一份尺寸/颜色）。
class _SheetGrabber extends StatelessWidget {
  const _SheetGrabber();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: context.tokens.inkMuted.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(top: 8, bottom: 8),
          child: _SheetGrabber(),
        ),
        Flexible(
          child: SingleChildScrollView(padding: padding, child: child),
        ),
      ],
    );
  }
}

/// 撑满 Sheet 的内容容器：拖动条 + 自适应正文。
class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(top: 8, bottom: 6),
          child: _SheetGrabber(),
        ),
        Expanded(child: child),
      ],
    );
  }
}
