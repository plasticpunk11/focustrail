import 'package:flutter/widgets.dart' hide Route;
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 底部固定 CTA：解锁/开始/续走/再走一次 + 暂停上限提示。
class RouteDetailBottomCta extends StatelessWidget {
  const RouteDetailBottomCta({
    super.key,
    required this.tokens,
    required this.unlocked,
    required this.isCompleted,
    required this.walkedMeters,
    required this.route,
    required this.limitNotice,
    required this.starting,
    required this.onStart,
    required this.onUpgrade,
  });

  final DesignTokens tokens;
  final bool unlocked;
  final bool isCompleted;
  final double walkedMeters;
  final Route route;
  final String? limitNotice;
  final bool starting;
  final VoidCallback onStart;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String label = !unlocked
        ? (route.priceType == RoutePriceType.pro
              ? l10n.exploreUnlockPro
              : l10n.exploreUnlockPrice('${route.priceYuan}'))
        : isCompleted
        ? l10n.exploreHikeAgain
        : walkedMeters > 0
        ? l10n.exploreResumeFromCheckpoint(formatDistance(walkedMeters))
        : l10n.exploreStartFromHere;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.s6,
        AppSpacing.page,
        safeBottom < 20 ? 20 : safeBottom,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            tokens.surfaceCanvas.withValues(alpha: 0),
            tokens.surfaceCanvas,
            tokens.surfaceCanvas,
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (limitNotice != null) ...<Widget>[
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.s2),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s3,
                vertical: AppSpacing.s1,
              ),
              decoration: BoxDecoration(
                color: tokens.surfaceDefault,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                border: Border.all(color: tokens.borderHairline),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      limitNotice!,
                      style: AppTextStyles.caption(
                        color: tokens.textPrimary,
                        height: 1.4,
                      ),
                    ),
                  ),
                  AppPressable(
                    onTap: onUpgrade,
                    semanticsLabel: l10n.exploreUpgradePro,
                    excludeChildSemantics: true,
                    pressedScale: 0.96,
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: 44,
                        minWidth: 44,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s2,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        l10n.exploreUpgradePro,
                        style: AppTextStyles.label(
                          size: 13,
                          color: tokens.textPrimary,
                        ).copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          AppButton(
            key: const Key('route-detail-start'),
            label: label,
            variant: AppButtonVariant.primary,
            expand: true,
            isBusy: starting,
            icon: !unlocked
                ? const KubaiDuotoneIcon(KubaiDuotoneIcons.lock, size: 16)
                : null,
            onPressed: starting ? null : onStart,
          ),
        ],
      ),
    );
  }
}
