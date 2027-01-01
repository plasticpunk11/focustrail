import 'package:flutter/widgets.dart' hide Route;
import 'package:kubai_icons/kubai_icons.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 等待厅顶栏、底部出发操作条与出发倒计时遮罩。
class PartyWaitingTopBar extends StatelessWidget {
  const PartyWaitingTopBar({
    super.key,
    required this.onBack,
    required this.onShare,
  });

  final VoidCallback onBack;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        children: <Widget>[
          AppIconButton(
            key: const Key('party-waiting-back'),
            icon: const KubaiLineIcon(KubaiLineIcons.arrowLeft),
            label: l10n.partyWaitingBackToCreate,
            size: 20,
            onPressed: onBack,
          ),
          Expanded(
            child: Column(
              children: <Widget>[
                Text(
                  l10n.partyTitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sans(
                    size: 15,
                    weight: FontWeight.w700,
                    color: tokens.inkPrimary,
                  ),
                ),
                Text(
                  'PARTY TREK',
                  style: AppTextStyles.mono(
                    size: 8.5,
                    letterSpacing: 2,
                    color: tokens.textMuted,
                  ),
                ),
              ],
            ),
          ),
          AppIconButton(
            key: const Key('party-waiting-share'),
            icon: const KubaiLineIcon(KubaiLineIcons.share),
            label: l10n.partyWaitingShareInvite,
            size: 20,
            onPressed: onShare,
          ),
        ],
      ),
    );
  }
}

class PartyWaitingBottomBar extends StatelessWidget {
  const PartyWaitingBottomBar({
    super.key,
    required this.enabled,
    required this.onStart,
    required this.onInvite,
  });

  final bool enabled;
  final VoidCallback onStart;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            tokens.bgCanvas.withValues(alpha: 0),
            tokens.bgCanvas,
            tokens.bgCanvas,
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppButton(
            key: const Key('party-waiting-start'),
            label: l10n.partyWaitingStart,
            expand: true,
            icon: const KubaiLineIcon(KubaiLineIcons.arrowRight, size: 16),
            onPressed: enabled ? onStart : null,
          ),
          const SizedBox(height: 8),
          AppButton(
            key: const Key('party-waiting-invite-more'),
            label: l10n.partyWaitingInviteMore,
            variant: AppButtonVariant.ghost,
            expand: true,
            onPressed: onInvite,
          ),
        ],
      ),
    );
  }
}

class PartyCountdownOverlay extends StatelessWidget {
  const PartyCountdownOverlay({
    super.key,
    required this.count,
    required this.routeName,
  });

  final int count;
  final String routeName;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xEB0A0A0B),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              AppLocalizations.of(context).partyWaitingCountdownTitle,
              style: AppTextStyles.sans(
                size: 12,
                letterSpacing: 2.4,
                color: const Color(0x99FFFFFF),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                '$count',
                style: AppTextStyles.mono(
                  size: 72,
                  weight: FontWeight.w600,
                  color: const Color(0xFFFFFFFF),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              routeName,
              style: AppTextStyles.editorial(
                size: 18,
                color: const Color(0xD9FFFFFF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
