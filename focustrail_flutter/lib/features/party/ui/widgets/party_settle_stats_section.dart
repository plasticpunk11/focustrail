import 'package:flutter/widgets.dart' hide Route;
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'party_settle_models.dart';

/// 结伴结算共同专注/里程统计与进度条区块。
class PartySettleStatsSection extends StatelessWidget {
  const PartySettleStatsSection({
    super.key,
    required this.summary,
    required this.startLabel,
    required this.finishLabel,
    required this.tokens,
  });

  final PartySettleSummary summary;
  final String startLabel;
  final String finishLabel;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String pct = summary.progressPct.toStringAsFixed(1);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _StatItem(
                value: formatDistance(summary.teamTotalMeters),
                label: l10n.partySettleTotalDistance,
                tokens: tokens,
              ),
              _StatItem(
                value: l10n.partySettleAvgMinutes(summary.avgFocusMinutes),
                label: l10n.partySettleAvgFocus,
                tokens: tokens,
              ),
              _StatItem(
                value: l10n.partySettlePeopleCount(summary.partnerCount),
                label: l10n.partySettlePartners,
                tokens: tokens,
              ),
              _StatItem(
                value: '$pct%',
                label: l10n.partySettleProgress,
                tokens: tokens,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ProgressStrip(
            factor: (summary.progressPct / 100).clamp(0.0, 1.0),
            leftLabel: l10n.partySettleStartLabel(startLabel),
            rightLabel: l10n.partySettleProgressLabel(finishLabel, pct),
            tokens: tokens,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.value,
    required this.label,
    required this.tokens,
  });

  final String value;
  final String label;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.mono(
              size: 15,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: AppTextStyles.sans(size: 10, color: tokens.textMuted),
          ),
        ],
      ),
    );
  }
}

class _ProgressStrip extends StatelessWidget {
  const _ProgressStrip({
    required this.factor,
    required this.leftLabel,
    required this.rightLabel,
    required this.tokens,
  });

  final double factor;
  final String leftLabel;
  final String rightLabel;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 8,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.inkPrimary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: factor,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: tokens.inkPrimary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Text(
              leftLabel,
              style: AppTextStyles.sans(size: 10.5, color: tokens.textMuted),
            ),
            const Spacer(),
            Text(
              rightLabel,
              style: AppTextStyles.mono(size: 10.5, color: tokens.inkSecondary),
            ),
          ],
        ),
      ],
    );
  }
}
