import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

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
    required this.onContinue,
    required this.tokens,
  });

  final bool justFinished;
  final bool posterBusy;
  final VoidCallback onReplay;
  final Future<void> Function() onPoster;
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
                    icon: const KubaiLineIcon(
                      KubaiLineIcons.rotateCw,
                      size: 14,
                    ),
                    onPressed: onReplay,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: l10n.settlementGenerateShareCard,
                    variant: AppButtonVariant.outline,
                    icon: const KubaiLineIcon(KubaiLineIcons.share, size: 14),
                    isBusy: posterBusy,
                    onPressed: () => unawaited(onPoster()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppButton(
              label: continueLabel,
              expand: true,
              icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.home, size: 16),
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}
