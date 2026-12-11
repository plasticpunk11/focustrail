import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';

/// 日程页复用的轻量操作按钮（首页「出发」也使用）。
class ScheduleSmallAction extends StatelessWidget {
  const ScheduleSmallAction({
    super.key,
    required this.label,
    required this.onTap,
    this.primary = false,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final bool primary;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 30),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: primary ? tokens.ctaBg : tokens.bgElevated,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[icon!, const SizedBox(width: 4)],
              Text(
                label,
                style: AppTextStyles.sans(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: primary ? tokens.ctaInk : tokens.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
