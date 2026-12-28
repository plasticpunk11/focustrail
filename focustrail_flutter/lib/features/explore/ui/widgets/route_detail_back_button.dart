import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 返回按钮：圆形玻璃底（未收起时），焦点可达、Enter/Space 触发。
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
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).commonBack,
      child: Focus(
        onKeyEvent: (FocusNode node, KeyEvent event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            onTap();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: collapsed
                  ? const Color(0x00000000)
                  : tokens.bgCanvas.withValues(alpha: 0.8),
              border: collapsed ? null : Border.all(color: tokens.hairline),
            ),
            child: AppIcon(
              const KubaiLineIcon(KubaiLineIcons.chevronLeft),
              size: 17,
              color: tokens.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
