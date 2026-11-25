import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 标准卡片容器：shadcn ShadCard 的薄封装。
///
/// 卡片统一 16dp 圆角（控件 10dp 由主题负责），内容 padding 可覆盖。
/// [onTap] 非空时增加 Focus + Semantics + 键盘激活（迁移计划 §5.5），
/// 按压反馈用 AnimatedScale，不改变布局边界。
class AppSurface extends StatefulWidget {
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
  State<AppSurface> createState() => _AppSurfaceState();
}

class _AppSurfaceState extends State<AppSurface> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final ShadCard card = ShadCard(
      padding: widget.padding,
      radius: const BorderRadius.all(Radius.circular(16)),
      child: widget.child,
    );
    if (widget.onTap == null) return card;

    return Semantics(
      button: true,
      enabled: true,
      label: widget.semanticsLabel,
      child: Focus(
        onKeyEvent: (FocusNode node, KeyEvent event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            widget.onTap!();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.99 : 1,
            duration: const Duration(milliseconds: 120),
            child: card,
          ),
        ),
      ),
    );
  }
}
