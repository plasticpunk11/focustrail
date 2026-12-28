import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// FocusTrail 标准图标按钮：shadcn ShadIconButton 的薄封装。
///
/// 默认 44dp 热区（移动端无障碍），图标统一 Kubai Line，label 必填供 Semantics。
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

  /// Kubai 图标 widget；通过 [AppIcon] 注入 [size] 与主题色。
  final Widget icon;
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
    final Widget iconWidget = AppIcon(icon, size: size);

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
    // 整块热区（含按钮内边距）的 hover/点击/键盘聚焦都触发图标动效。
    return KubaiMotionArea(
      enabled: isEnabled,
      child: Semantics(
        button: true,
        enabled: isEnabled,
        label: label,
        child: button,
      ),
    );
  }
}

enum AppIconButtonVariant { primary, outline, destructive, ghost }
