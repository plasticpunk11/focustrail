import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 漫游结算底部动作条：再漫游一次 / 生成分享卡 / 查看手账 / 返回首页。
class SettlementRoamBottomActions extends StatelessWidget {
  const SettlementRoamBottomActions({
    super.key,
    required this.posterBusy,
    required this.onReplay,
    required this.onPoster,
    required this.onViewJournal,
    required this.onBackHome,
    required this.tokens,
  });

  final bool posterBusy;
  final VoidCallback onReplay;
  final Future<void> Function() onPoster;
  final VoidCallback onViewJournal;
  final VoidCallback onBackHome;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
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
                    label: l10n.roamSettlementAgain,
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
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    label: l10n.roamSettlementViewJournal,
                    icon: const Icon(LucideIcons.bookOpen, size: 16),
                    onPressed: onViewJournal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    key: const Key('roam-settle-back-home'),
                    label: l10n.roamSettlementBackHome,
                    variant: AppButtonVariant.outline,
                    icon: const Icon(LucideIcons.house, size: 16),
                    onPressed: onBackHome,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
