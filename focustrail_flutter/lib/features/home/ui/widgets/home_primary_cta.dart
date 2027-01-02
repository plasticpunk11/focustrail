import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 首页首屏唯一主行动：有进行中旅程时继续，否则开始并去探索选路线。
///
/// 对应 `docs/design.md` §1.7.3：首屏聚焦「继续 / 开始专注」，
/// 其余内容流降为次级入口。
class HomePrimaryCta extends StatelessWidget {
  const HomePrimaryCta({
    super.key,
    required this.hasActiveJourney,
    required this.onPressed,
  });

  final bool hasActiveJourney;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String label = hasActiveJourney
        ? l10n.homeContinueJourney
        : l10n.homeStartJourney;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: AppButton(
        key: const Key('home-primary-cta'),
        label: label,
        icon: AppIcon(
          KubaiLineIcon(
            hasActiveJourney ? KubaiLineIcons.play : KubaiLineIcons.compass,
          ),
          size: 18,
          color: tokens.textOnCta,
        ),
        expand: true,
        height: 52,
        onPressed: onPressed,
      ),
    );
  }
}
