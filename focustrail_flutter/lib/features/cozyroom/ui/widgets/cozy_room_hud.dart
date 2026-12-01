import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// CozyRoom HUD 的自定义按钮，保留 48dp 触摸区和键盘激活能力。
class CozyRoomHudButton extends StatelessWidget {
  const CozyRoomHudButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.child,
    this.color = const Color(0xF7FFFFFF),
    this.shape,
    this.padding = const EdgeInsets.all(12),
  });

  final String label;
  final VoidCallback onPressed;
  final Widget child;
  final Color color;
  final BorderRadius? shape;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Semantics(
    key: key is ValueKey<String>
        ? ValueKey<String>('${(key as ValueKey<String>).value}-semantics')
        : null,
    button: true,
    label: label,
    excludeSemantics: true,
    child: FocusableActionDetector(
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            onPressed();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          padding: padding,
          decoration: BoxDecoration(
            color: color,
            shape: shape == null ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: shape,
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x22100F17),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Center(child: child),
        ),
      ),
    ),
  );
}

class CozyCoinBadge extends StatelessWidget {
  const CozyCoinBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 22,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Color(0xFFFBBF24),
      border: Border.fromBorderSide(
        BorderSide(color: Color(0xFFF59E0B), width: 2),
      ),
    ),
    child: const Center(
      child: Icon(
        LucideIcons.circleDollarSign,
        size: 13,
        color: Color(0xFFB45309),
      ),
    ),
  );
}
