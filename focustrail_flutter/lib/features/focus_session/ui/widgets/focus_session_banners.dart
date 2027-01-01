import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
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
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          KubaiLineIcon(
            KubaiLineIcons.triangleAlert,
            size: 16,
            color: tokens.inkPrimary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.sans(size: 12, color: tokens.inkPrimary),
            ),
          ),
          AppButton(
            label: actionLabel,
            variant: AppButtonVariant.ghost,
            height: 32,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}

/// 遇见提示 toast（cta 底色）。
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
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: tokens.ctaBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          KubaiLineIcon(KubaiLineIcons.eye, size: 16, color: tokens.ctaInk),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: tokens.ctaInk,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 11,
                    color: tokens.ctaInk.withValues(alpha: 0.8),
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
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.inkPrimary.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            roam
                ? l10n.roamTargetReached(minutes)
                : l10n.focusSessionTargetReached(minutes),
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            roam ? l10n.roamTargetPrompt : l10n.focusSessionTargetPrompt,
            style: AppTextStyles.sans(
              size: 11,
              height: 1.5,
              color: tokens.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: roam
                      ? l10n.roamContinue
                      : l10n.focusSessionContinueOvertime,
                  variant: AppButtonVariant.outline,
                  height: 36,
                  expand: true,
                  onPressed: onContinue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  key: const Key('focus-settle'),
                  label: roam
                      ? l10n.roamEndConfirm
                      : l10n.focusSessionCampAndSettle,
                  height: 36,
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

/// 错误横幅（深红底）。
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
        color: const Color(0xFF3A1414),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: AppTextStyles.sans(size: 12, color: const Color(0xFFFFFFFF)),
      ),
    );
  }
}
