import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 用户资料卡：山野图标头像 + 昵称 + 账号状态 + 连接同步（B5 试点）。
class SettingsProfileCard extends StatelessWidget {
  const SettingsProfileCard({
    super.key,
    required this.tokens,
    required this.nickname,
    required this.accountText,
    required this.cloudConnected,
    required this.onSync,
  });

  final DesignTokens tokens;
  final String nickname;
  final String accountText;
  final bool cloudConnected;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final double textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final bool stacked = textScale > 1.3;
    final Widget identity = Row(
      children: <Widget>[
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: AppIcon(
            const KubaiDuotoneIcon(KubaiDuotoneIcons.mountain),
            size: 24,
            color: tokens.textPrimary,
          ),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                nickname,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label(color: tokens.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                accountText,
                style: AppTextStyles.caption(color: tokens.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
    final Widget sync = AppButton(
      label: cloudConnected
          ? AppLocalizations.of(context).settingsSyncDisconnect
          : AppLocalizations.of(context).settingsSyncConnect,
      variant: AppButtonVariant.outline,
      height: 44,
      onPressed: onSync,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: tokens.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: tokens.borderHairline),
        boxShadow: AppShadows.sm(tokens),
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                identity,
                const SizedBox(height: AppSpacing.s3),
                Align(alignment: Alignment.centerRight, child: sync),
              ],
            )
          : Row(
              children: <Widget>[
                Expanded(child: identity),
                const SizedBox(width: AppSpacing.s2),
                sync,
              ],
            ),
    );
  }
}
