import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_pressable.dart';

/// 标准卡片容器：shadcn ShadCard 的薄封装。
///
/// 卡片统一 16dp 圆角（控件 10dp 由主题负责），内容 padding 可覆盖。
/// [onTap] 非空时通过 [AppPressable] 统一 Focus / Semantics / 键盘激活，
/// 按压反馈用 0.99 缩放，不改变布局边界。
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.semanticsLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final ShadCard card = ShadCard(
      padding: padding,
      radius: const BorderRadius.all(Radius.circular(16)),
      child: child,
    );
    if (onTap == null) return card;
    return AppPressable(
      onTap: onTap,
      semanticsLabel: semanticsLabel,
      pressedScale: 0.99,
      child: card,
    );
  }
}
