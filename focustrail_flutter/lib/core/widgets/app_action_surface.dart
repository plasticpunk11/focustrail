import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';

import '../../app/theme/design_tokens.dart';

/// 自定义可点击卡片：由公共层统一 Focus、Semantics、键盘与按压反馈
/// （迁移计划 §5.4 / H7）。
///
/// 与 [AppSurface]（不可点或整卡可点的标准 ShadCard 容器）和
/// [AppActionRow]（单行列表行）的分工：本组件面向整卡可点、内容完全
/// 自定义的场景（如带封面的旅程卡）。按压反馈用 AnimatedScale，
/// 不改变布局边界；键盘 Enter/Space 由 Focus 统一处理。
class AppActionSurface extends StatefulWidget {
  const AppActionSurface({
    super.key,
    required this.child,
    required this.onTap,
    this.radius = 16,
    this.semanticsLabel,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final String? semanticsLabel;
  final bool enabled;

  @override
  State<AppActionSurface> createState() => _AppActionSurfaceState();
}

class _AppActionSurfaceState extends State<AppActionSurface> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final bool actionable = widget.enabled && widget.onTap != null;
    final BorderRadius borderRadius = BorderRadius.circular(widget.radius);

    Widget surface = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: borderRadius,
        border: Border.all(color: tokens.hairline),
      ),
      child: ClipRRect(borderRadius: borderRadius, child: widget.child),
    );

    surface = AnimatedScale(
      scale: _pressed && actionable ? 0.98 : 1,
      duration: const Duration(milliseconds: 120),
      child: surface,
    );

    if (!actionable) {
      return Semantics(
        enabled: false,
        label: widget.semanticsLabel,
        child: surface,
      );
    }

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
          behavior: HitTestBehavior.opaque,
          child: surface,
        ),
      ),
    );
  }
}
