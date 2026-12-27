import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 底部动作条：再来一次 / 生成分享卡 / 继续旅程。
class SettlementBottomActions extends StatelessWidget {
  const SettlementBottomActions({
    super.key,
    required this.justFinished,
    required this.posterBusy,
    required this.onReplay,
    required this.onPoster,
    this.onWorldPostcard,
    this.worldPostcardBusy = false,
    required this.onContinue,
    required this.tokens,
  });

  final bool justFinished;
  final bool posterBusy;
  final VoidCallback onReplay;
  final Future<void> Function() onPoster;
  final Future<void> Function()? onWorldPostcard;
  final bool worldPostcardBusy;
  final VoidCallback onContinue;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String continueLabel = justFinished
        ? l10n.settlementContinueSouvenir
        : l10n.settlementBackHome;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: tokens.bgCanvas,
          border: Border(top: BorderSide(color: tokens.hairline)),
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    label: l10n.settlementAgain,
                    variant: AppButtonVariant.outline,
                    icon: const Icon(LucideIcons.refreshCw, size: 14),
                    onPressed: onReplay,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: l10n.settlementGenerateShareCard,
                    variant: AppButtonVariant.outline,
                    icon: const Icon(LucideIcons.share, size: 14),
                    isBusy: posterBusy,
                    onPressed: () => unawaited(onPoster()),
                  ),
                ),
              ],
            ),
            if (onWorldPostcard != null) ...<Widget>[
              const SizedBox(height: 10),
              AppButton(
                key: const Key('settlement-world-postcard'),
                label: l10n.postcardEntry,
                variant: AppButtonVariant.outline,
                icon: const Icon(LucideIcons.mail, size: 14),
                isBusy: worldPostcardBusy,
                expand: true,
                onPressed: () => unawaited(onWorldPostcard!()),
              ),
            ],
            const SizedBox(height: 10),
            AppButton(
              label: continueLabel,
              expand: true,
              icon: const Icon(LucideIcons.house, size: 16),
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}
