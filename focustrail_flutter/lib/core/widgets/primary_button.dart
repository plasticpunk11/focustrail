import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/design_tokens.dart';

/// 主 CTA：对应 Web 的 `bg-[var(--cta-bg)] text-[var(--cta-ink)]` 胶囊按钮。
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.isBusy = false,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool isBusy;
  final double height;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final bool enabled = onPressed != null && !isBusy;

    final Widget content = isBusy
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: tokens.ctaInk,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: AppTextStyles.sans(
                  size: 14,
                  weight: FontWeight.w600,
                  color: tokens.ctaInk,
                ),
              ),
            ],
          );

    final ButtonStyle style = FilledButton.styleFrom(
      backgroundColor: tokens.ctaBg,
      foregroundColor: tokens.ctaInk,
      disabledBackgroundColor: tokens.ctaBg.withValues(alpha: 0.4),
      disabledForegroundColor: tokens.ctaInk.withValues(alpha: 0.6),
      elevation: 0,
      minimumSize: Size(expand ? double.infinity : 88, height),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: AppTextStyles.sans(size: 14, weight: FontWeight.w600),
    );

    return FilledButton(
      onPressed: enabled ? onPressed : null,
      style: style,
      child: content,
    );
  }
}
