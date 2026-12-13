import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// FocusTrail 标准图标按钮：shadcn ShadIconButton 的薄封装。
///
/// 默认 44dp 热区（移动端无障碍），图标统一 Lucide，label 必填供 Semantics。
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.size = 24,
    this.hitSize = 44,
    this.variant = AppIconButtonVariant.ghost,
    this.enabled = true,
  });

  /// Lucide 图标数据；内部包成 [Icon]（shadcn 的 icon 参数是 Widget）。
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;

  /// 可点击区域尺寸；视觉图标大小仍由 [size] 控制。
  final double hitSize;
  final AppIconButtonVariant variant;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = enabled && onPressed != null;
    final VoidCallback? action = isEnabled ? onPressed : null;
    final Widget iconWidget = Icon(icon, size: size);

    final ShadIconButton button = switch (variant) {
      AppIconButtonVariant.primary => ShadIconButton(
        icon: iconWidget,
        onPressed: action,
        width: hitSize,
        height: hitSize,
        enabled: isEnabled,
      ),
      AppIconButtonVariant.outline => ShadIconButton.outline(
        icon: iconWidget,
        onPressed: action,
        width: hitSize,
        height: hitSize,
        enabled: isEnabled,
      ),
      AppIconButtonVariant.destructive => ShadIconButton.destructive(
        icon: iconWidget,
        onPressed: action,
        width: hitSize,
        height: hitSize,
        enabled: isEnabled,
      ),
      AppIconButtonVariant.ghost => ShadIconButton.ghost(
        icon: iconWidget,
        onPressed: action,
        width: hitSize,
        height: hitSize,
        enabled: isEnabled,
      ),
    };
    return Semantics(
      button: true,
      enabled: isEnabled,
      label: label,
      child: button,
    );
  }
}

enum AppIconButtonVariant { primary, outline, destructive, ghost }
