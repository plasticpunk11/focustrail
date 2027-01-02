import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/motion_tokens.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 返回按钮：圆形表面（未收起时），焦点可达、Enter/Space 触发。
class RouteDetailBackButton extends StatelessWidget {
  const RouteDetailBackButton({
    super.key,
    required this.tokens,
    required this.collapsed,
    required this.onTap,
  });

  final DesignTokens tokens;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      semanticsLabel: AppLocalizations.of(context).commonBack,
      excludeChildSemantics: true,
      pressedScale: 0.96,
      child: AnimatedContainer(
        duration: MotionTokens.adaptive(context, MotionTokens.viewIn),
        curve: MotionTokens.easeOutStrong,
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tokens.surfaceDefault.withValues(alpha: collapsed ? 0 : 0.8),
          border: Border.all(
            color: tokens.borderHairline.withValues(alpha: collapsed ? 0 : 1),
          ),
        ),
        child: AppIcon(
          const KubaiLineIcon(KubaiLineIcons.chevronLeft),
          size: 18,
          color: tokens.textPrimary,
        ),
      ),
    );
  }
}
