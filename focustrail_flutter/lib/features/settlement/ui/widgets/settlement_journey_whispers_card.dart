import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/journey_whisper.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 结算「这一路」：本次专注出现的 3–5 条第一人称路途感受。
class SettlementJourneyWhispersCard extends StatelessWidget {
  const SettlementJourneyWhispersCard({
    super.key,
    required this.whispers,
    required this.tokens,
  });

  final List<JourneyWhisper> whispers;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<JourneyWhisper> shown = whispers.length <= 5
        ? whispers
        : whispers.sublist(whispers.length - 5);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.settlementJourneyWhispersTitle,
            style: AppTextStyles.sans(
              size: 11,
              weight: FontWeight.w600,
              letterSpacing: 0.4,
              color: tokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 8),
          if (shown.isEmpty)
            Text(
              l10n.settlementJourneyWhispersEmpty,
              style: AppTextStyles.sans(
                size: 11.5,
                height: 1.4,
                color: tokens.inkMuted,
              ),
            )
          else
            for (final JourneyWhisper whisper in shown) ...<Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tokens.inkMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      whisper.text,
                      style: AppTextStyles.sans(
                        size: 12,
                        height: 1.5,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              if (whisper != shown.last) const SizedBox(height: 6),
            ],
        ],
      ),
    );
  }
}
