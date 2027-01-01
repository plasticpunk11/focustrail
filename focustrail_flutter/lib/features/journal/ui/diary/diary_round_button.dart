import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_pressable.dart';

/// 日记页圆形图标按钮（刊头、月历弹窗、预览层共用）。
///
/// 视觉圆 38，热区至少 44；配色全部取自 [DesignTokens]。
class DiaryRoundButton extends StatelessWidget {
  const DiaryRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 38,
    this.hitSize = 44,
    this.iconSize = 18,
    this.backgroundColor,
    this.borderColor,
    this.foregroundColor,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;
  final double hitSize;
  final double iconSize;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final bool enabled = onPressed != null;
    final Color fg = enabled
        ? (foregroundColor ?? tokens.inkPrimary)
        : tokens.textMuted;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: AppPressable(
        enabled: enabled,
        onTap: onPressed,
        pressedScale: 0.94,
        child: SizedBox(
          width: hitSize,
          height: hitSize,
          child: Center(
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: backgroundColor ?? tokens.bgSurface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: borderColor ?? tokens.hairline,
                  width: 1,
                ),
              ),
              child: AppIcon(icon, size: iconSize, color: fg),
            ),
          ),
        ),
      ),
    );
  }
}
