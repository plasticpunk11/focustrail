import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_progress.dart';
import '../../../../domain/models/settlement_result.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 结算统计卡：有效专注/本次里程 + 累计进度条 + 检查点与溢出提示。
class SettlementStatsCard extends StatelessWidget {
  const SettlementStatsCard({
    super.key,
    required this.result,
    required this.progressPct,
    required this.tokens,
  });

  final SettlementResult result;
  final double progressPct;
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
                  label: l10n.settlementEffectiveFocus,
                  value: formatTimerMmSs(result.session.effectiveSeconds),
                  tokens: tokens,
                ),
              ),
              Expanded(
                child: SettlementStat(
                  label: l10n.settlementSessionDistance,
                  value: '+${formatDistance(result.session.metersEarned)}',
                  tokens: tokens,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Text(
                l10n.settlementCumulativeProgress,
                style: AppTextStyles.sans(size: 12, color: tokens.textMuted),
              ),
              const Spacer(),
              Text(
                '${progressPct.toStringAsFixed(1)}%',
                style: AppTextStyles.mono(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppProgress(
            value: (progressPct / 100).clamp(0.0, 1.0),
            height: 6,
            semanticsLabel: l10n.settlementProgressSemantics(
              progressPct.toStringAsFixed(1),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Text(
                l10n.settlementWalkedKm(
                  (result.newWalkedMeters / 1000).toStringAsFixed(2),
                ),
                style: AppTextStyles.mono(size: 11, color: tokens.textMuted),
              ),
              const Spacer(),
              Text(
                l10n.settlementTotalKm(
                  result.route.distanceKm.toStringAsFixed(1),
                ),
                style: AppTextStyles.mono(size: 11, color: tokens.textMuted),
              ),
            ],
          ),
          if (!result.justFinished) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              l10n.settlementCheckpointSaved,
              textAlign: TextAlign.center,
              style: AppTextStyles.sans(
                size: 11,
                height: 1.5,
                color: tokens.inkSecondary,
              ),
            ),
          ],
          if (result.overflowMeters > 0) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              l10n.settlementOverflow(formatDistance(result.overflowMeters)),
              textAlign: TextAlign.center,
              style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class SettlementStat extends StatelessWidget {
  const SettlementStat({
    super.key,
    required this.label,
    required this.value,
    required this.tokens,
  });

  final String label;
  final String value;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          label,
          style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTextStyles.mono(
              size: 24,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
