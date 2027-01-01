import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/settlement_result.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 新达成里程碑卡：奖杯图标 + 名称串 + 最后一条 note。
class SettlementMilestoneCard extends StatelessWidget {
  const SettlementMilestoneCard({
    super.key,
    required this.result,
    required this.tokens,
  });

  final SettlementResult result;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String names = result.newlyHitMilestones
        .map((m) => m.name)
        .join(' · ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tokens.ctaBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: KubaiDuotoneIcon(
              KubaiDuotoneIcons.trophy,
              size: 20,
              color: tokens.ctaInk,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.settlementMilestoneUnlocked(names),
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  result.newlyHitMilestones.last.note,
                  style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
