import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/overlay/app_confirm.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../domain/models/active_focus_snapshot.dart';
import '../../../../domain/models/route.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_card_parts.dart';

/// 未结算专注恢复卡（保留原逻辑）。
class HomeSnapshotCard extends StatelessWidget {
  const HomeSnapshotCard({
    super.key,
    required this.snapshot,
    required this.route,
    required this.onDiscard,
    required this.onResume,
  });

  final ActiveFocusSnapshot snapshot;
  final Route route;
  final VoidCallback onDiscard;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int minutes = math
        .max(1, (snapshot.effectiveSeconds / 60).round())
        .toInt();
    return Container(
      decoration: homeCardDecoration(tokens, radius: 16),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.homePendingFocusDetected(route.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.homePendingFocusMinutes(minutes),
                  style: AppTextStyles.mono(size: 11, color: tokens.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          AppButton(
            label: l10n.homeDiscard,
            variant: AppButtonVariant.ghost,
            height: 32,
            semanticsLabel: l10n.homeDiscardPendingSemantics,
            onPressed: () => _confirmDiscard(context, minutes),
          ),
          AppButton(
            label: l10n.homeResumeTimer,
            height: 32,
            onPressed: onResume,
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDiscard(BuildContext context, int minutes) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.homeDiscardPendingTitle,
      message: l10n.homeDiscardPendingMessage(minutes),
      confirmLabel: l10n.homeDiscard,
      destructive: true,
    );
    if (confirmed) onDiscard();
  }
}
