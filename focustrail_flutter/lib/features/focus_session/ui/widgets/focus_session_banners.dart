import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 离开提醒横幅（带「知道了」动作）。
class FocusSessionNoticeBanner extends StatelessWidget {
  const FocusSessionNoticeBanner({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    required this.tokens,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s2),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: tokens.borderHairline),
        boxShadow: AppShadows.sm(tokens),
      ),
      child: Row(
        children: <Widget>[
          AppIcon(
            const KubaiLineIcon(KubaiLineIcons.triangleAlert),
            size: 18,
            color: tokens.statusWarning,
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.body(color: tokens.textPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          AppButton(
            label: actionLabel,
            variant: AppButtonVariant.ghost,
            height: 44,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}

/// 遇见提示 toast（主色底）。
class FocusSessionEncounterToast extends StatelessWidget {
  const FocusSessionEncounterToast({
    super.key,
    required this.title,
    required this.subtitle,
    required this.tokens,
  });

  final String title;
  final String subtitle;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final Color fg = tokens.actionPrimaryInk;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: tokens.actionPrimary,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        children: <Widget>[
          AppIcon(const KubaiLineIcon(KubaiLineIcons.eye), size: 18, color: fg),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label(color: fg),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(
                    color: fg.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 达标提示卡：继续超时 / 收营结算。
class FocusSessionTargetPrompt extends StatelessWidget {
  const FocusSessionTargetPrompt({
    super.key,
    required this.minutes,
    required this.onContinue,
    required this.onSettle,
    required this.tokens,
    this.roam = false,
  });

  final int minutes;
  final VoidCallback onContinue;
  final VoidCallback onSettle;
  final DesignTokens tokens;

  /// 漫游模式：到点提示可继续/结束，不出现「扎营/结算」语义。
  final bool roam;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s2),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: tokens.borderHairline),
        boxShadow: AppShadows.md(tokens),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            roam
                ? l10n.roamTargetReached(minutes)
                : l10n.focusSessionTargetReached(minutes),
            style: AppTextStyles.label(color: tokens.textPrimary),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            roam ? l10n.roamTargetPrompt : l10n.focusSessionTargetPrompt,
            style: AppTextStyles.body(color: tokens.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s3),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: roam
                      ? l10n.roamContinue
                      : l10n.focusSessionContinueOvertime,
                  variant: AppButtonVariant.outline,
                  height: 48,
                  expand: true,
                  onPressed: onContinue,
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: AppButton(
                  key: const Key('focus-settle'),
                  label: roam
                      ? l10n.roamEndConfirm
                      : l10n.focusSessionCampAndSettle,
                  height: 48,
                  expand: true,
                  onPressed: onSettle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 错误横幅（状态色 soft 底 + 图标，不只靠颜色）。
class FocusSessionErrorBanner extends StatelessWidget {
  const FocusSessionErrorBanner({
    super.key,
    required this.message,
    required this.tokens,
  });

  final String message;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.statusDangerSoft,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: tokens.statusDanger.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppIcon(
            const KubaiLineIcon(KubaiLineIcons.triangleAlert),
            size: 18,
            color: tokens.statusDanger,
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.label(color: tokens.statusDanger),
            ),
          ),
        ],
      ),
    );
  }
}
