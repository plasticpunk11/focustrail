import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';

/// 路线详情收起后的固定标题栏（替代 SliverAppBar pinned）。
class RouteDetailCollapsedBar extends StatelessWidget {
  const RouteDetailCollapsedBar({
    super.key,
    required this.tokens,
    required this.topInset,
    required this.barHeight,
    required this.collapsed,
    required this.routeName,
  });

  final DesignTokens tokens;
  final double topInset;
  final double barHeight;
  final bool collapsed;
  final String routeName;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !collapsed,
      child: AnimatedOpacity(
        opacity: collapsed ? 1 : 0,
        duration: const Duration(milliseconds: 160),
        child: Container(
          height: topInset + barHeight,
          padding: EdgeInsets.only(top: topInset),
          decoration: BoxDecoration(
            color: tokens.bgCanvas,
            border: Border(bottom: BorderSide(color: tokens.hairline)),
          ),
          alignment: Alignment.center,
          child: Text(
            routeName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sans(
              size: 14,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
