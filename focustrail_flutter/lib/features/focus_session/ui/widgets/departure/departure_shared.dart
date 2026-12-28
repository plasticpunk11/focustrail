import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';

import '../../../../../core/theme/design_tokens.dart';
import '../../../../../core/theme/text_styles.dart';

/// 番茄周期 → 短歇分钟（对齐 design demo：15→3 / 25→5 / 50→10）。
int pomoBreakMinutes(int focusMinutes) => switch (focusMinutes) {
  15 => 3,
  50 => 10,
  _ => 5,
};

class DeparturePanel extends StatelessWidget {
  const DeparturePanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: child,
    );
  }
}

/// 出发配置区块标题（图标 + 文案）。
class DepartureSectionLabel extends StatelessWidget {
  const DepartureSectionLabel({
    super.key,
    required this.icon,
    required this.label,
  });

  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AppIcon(icon, size: 14, color: tokens.inkSecondary),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w600,
            color: tokens.inkSecondary,
          ),
        ),
      ],
    );
  }
}
