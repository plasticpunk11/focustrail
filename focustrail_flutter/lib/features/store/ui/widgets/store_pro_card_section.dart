import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 商店 Pro 权益卡片区块（含年/月订阅选项）。
class StoreProCardSection extends StatelessWidget {
  const StoreProCardSection({
    super.key,
    required this.tokens,
    required this.isPro,
    required this.annual,
    required this.onBilling,
    required this.onActivate,
  });

  final DesignTokens tokens;
  final bool isPro;
  final bool annual;
  final ValueChanged<bool> onBilling;
  final VoidCallback? onActivate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.inkPrimary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'FOCUSTRAIL PRO',
                      style: AppTextStyles.sans(
                        size: 11,
                        letterSpacing: 1.5,
                        color: tokens.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.storeProPassTitle,
                      style: AppTextStyles.editorial(
                        size: 20,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              KubaiDuotoneIcon(
                KubaiDuotoneIcons.sparkles,
                size: 20,
                color: tokens.inkPrimary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final String line in <String>[
            l10n.storeProBenefitRoutes,
            l10n.storeProBenefitJourneys,
            l10n.storeProBenefitReports,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: AppTextStyles.sans(
                  size: 12,
                  height: 1.5,
                  color: tokens.inkSecondary,
                ),
              ),
            ),
          if (!isPro) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _BillingOption(
                    title: l10n.storeAnnualPrice,
                    hint: l10n.storeAnnualRenewal,
                    selected: annual,
                    tokens: tokens,
                    onTap: () => onBilling(true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BillingOption(
                    title: l10n.storeMonthlyPrice,
                    hint: l10n.storeCancelAnytime,
                    selected: !annual,
                    tokens: tokens,
                    onTap: () => onBilling(false),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          GestureDetector(
            onTap: isPro || onActivate == null ? null : onActivate,
            behavior: HitTestBehavior.opaque,
            child: Opacity(
              opacity: isPro ? 0.6 : 1,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.ctaBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  isPro ? l10n.storeProActive : l10n.storeStartTrial,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w500,
                    color: tokens.ctaInk,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.storeTrialDisclaimer,
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(size: 10, color: tokens.textMuted),
          ),
        ],
      ),
    );
  }
}

class _BillingOption extends StatelessWidget {
  const _BillingOption({
    required this.title,
    required this.hint,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final String title;
  final String hint;
  final bool selected;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? tokens.bgElevated : const Color(0x00000000),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? tokens.inkPrimary : tokens.hairline,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              hint,
              style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// 免费策略下的商店顶部说明卡（不含价格 / 试用 / 购买入口）。
class StoreFreeModeCard extends StatelessWidget {
  const StoreFreeModeCard({super.key, required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.inkPrimary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.storeFreeModeTitle,
                  style: AppTextStyles.editorial(
                    size: 20,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: tokens.bgElevated,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Text(
                  l10n.storeFreeModeBadge,
                  style: AppTextStyles.sans(
                    size: 10,
                    weight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.storeFreeModeBody,
            style: AppTextStyles.sans(
              size: 12,
              height: 1.5,
              color: tokens.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
