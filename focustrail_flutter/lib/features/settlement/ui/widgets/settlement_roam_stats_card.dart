import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'settlement_stats_card.dart';

/// 漫游结算统计卡：专注时长 / 已漫游里程 / 路过数量；无进度条与总路线里程。
class SettlementRoamStatsCard extends StatelessWidget {
  const SettlementRoamStatsCard({
    super.key,
    required this.effectiveSeconds,
    required this.walkedMeters,
    required this.encounterCount,
    required this.tokens,
  });

  final double effectiveSeconds;
  final double walkedMeters;
  final int encounterCount;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: SettlementStat(
                  label: l10n.roamSettlementFocus,
                  value: formatTimerMmSs(effectiveSeconds),
                  tokens: tokens,
                ),
              ),
              Expanded(
                child: SettlementStat(
                  label: l10n.roamSettlementWalked,
                  value: formatDistance(walkedMeters),
                  tokens: tokens,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.roamSettlementEncounterCount(encounterCount),
            textAlign: TextAlign.center,
            style: AppTextStyles.mono(
              size: 12,
              weight: FontWeight.w600,
              color: tokens.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
