import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 顶部标题区：返回圆钮 + 28/700 大标题 + 「本地优先」徽章（B5 删除 kicker）。
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({super.key, required this.tokens, required this.onBack});

  final DesignTokens tokens;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final bool stacked = textScale > 1.3;
    final Widget back = AppIconButton(
      key: const Key('settings-back'),
      icon: const KubaiLineIcon(KubaiLineIcons.arrowLeft),
      label: l10n.commonBack,
      variant: AppIconButtonVariant.outline,
      onPressed: onBack,
    );
    final Widget title = Text(
      l10n.settingsTitle,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.headline(color: tokens.textPrimary),
    );
    final Widget badge = SettingsLocalFirstBadge(tokens: tokens);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.s2,
        AppSpacing.page,
        AppSpacing.s3,
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    back,
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(child: title),
                  ],
                ),
                const SizedBox(height: AppSpacing.s2),
                Align(alignment: Alignment.centerRight, child: badge),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                back,
                const SizedBox(width: AppSpacing.s3),
                Expanded(child: title),
                const SizedBox(width: AppSpacing.s2),
                badge,
              ],
            ),
    );
  }
}

class SettingsLocalFirstBadge extends StatelessWidget {
  const SettingsLocalFirstBadge({super.key, required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          KubaiLineIcon(
            KubaiLineIcons.shieldCheck,
            size: 14,
            color: tokens.textSecondary,
          ),
          const SizedBox(width: AppSpacing.s1),
          Text(
            AppLocalizations.of(context).settingsLocalFirst,
            style: AppTextStyles.label(size: 12, color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}
