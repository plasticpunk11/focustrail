import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 顶部标题区：返回圆钮 + kicker/大标题 + 「本地优先」徽章。
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({super.key, required this.tokens, required this.onBack});

  final DesignTokens tokens;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: <Widget>[
          AppIconButton(
            key: const Key('settings-back'),
            icon: const KubaiLineIcon(KubaiLineIcons.chevronLeft),
            label: l10n.commonBack,
            variant: AppIconButtonVariant.outline,
            onPressed: onBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.settingsHeaderKicker,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w500,
                    color: tokens.inkSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.settingsTitle,
                  style: AppTextStyles.sans(
                    size: 30,
                    weight: FontWeight.w700,
                    height: 1.12,
                    letterSpacing: -1,
                    color: tokens.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
          SettingsLocalFirstBadge(tokens: tokens),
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
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: tokens.bgElevated.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          KubaiLineIcon(
            KubaiLineIcons.shieldCheck,
            size: 13,
            color: tokens.inkPrimary,
          ),
          const SizedBox(width: 5),
          Text(
            AppLocalizations.of(context).settingsLocalFirst,
            style: AppTextStyles.sans(
              size: 11,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
