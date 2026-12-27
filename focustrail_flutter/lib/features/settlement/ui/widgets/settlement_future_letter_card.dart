import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/future_letter.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 结算页未来信回显：路线完成时展示当时写给自己的话。
class SettlementFutureLetterCard extends StatelessWidget {
  const SettlementFutureLetterCard({
    super.key,
    required this.letter,
    required this.tokens,
  });

  final FutureLetter letter;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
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
            l10n.settlementFutureLetterTitle,
            style: AppTextStyles.sans(
              size: 11,
              weight: FontWeight.w600,
              letterSpacing: 0.4,
              color: tokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.settlementFutureLetterEcho,
            style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
          ),
          const SizedBox(height: 4),
          Text(
            letter.body,
            style: AppTextStyles.sans(
              size: 13,
              height: 1.55,
              color: tokens.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
