import 'dart:typed_data';
import 'package:flutter/widgets.dart' hide Route;
import 'package:kubai_icons/kubai_icons.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 结伴结算底部操作条与海报预览浮层。
class PartySettleBottomActions extends StatelessWidget {
  const PartySettleBottomActions({
    super.key,
    required this.busy,
    required this.onPoster,
    required this.onAgain,
    required this.onHome,
    required this.tokens,
  });

  final bool busy;
  final VoidCallback onPoster;
  final VoidCallback onAgain;
  final VoidCallback onHome;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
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
            key: const Key('party-settle-generate'),
            label: l10n.partySettleGeneratePoster,
            expand: true,
            icon: const KubaiLineIcon(KubaiLineIcons.download, size: 16),
            onPressed: busy ? null : onPoster,
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const Key('party-settle-again'),
                  label: l10n.partySettleAgain,
                  variant: AppButtonVariant.ghost,
                  expand: true,
                  onPressed: onAgain,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  key: const Key('party-settle-home'),
                  label: l10n.partySettleGoHome,
                  variant: AppButtonVariant.ghost,
                  expand: true,
                  onPressed: onHome,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PartySettlePosterPreview extends StatelessWidget {
  const PartySettlePosterPreview({
    super.key,
    required this.bytes,
    required this.busy,
    required this.onClose,
    required this.onSave,
    required this.onShare,
    required this.tokens,
  });

  final Uint8List bytes;
  final bool busy;
  final VoidCallback onClose;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: ColoredBox(
          color: const Color(0xE6000000),
          child: SafeArea(
            child: Center(
              child: GestureDetector(
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Flexible(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.memory(bytes, fit: BoxFit.contain),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: AppButton(
                              label: l10n.partySettleSaveToGallery,
                              variant: AppButtonVariant.outline,
                              height: 44,
                              expand: true,
                              icon: const KubaiLineIcon(
                                KubaiLineIcons.download,
                                size: 15,
                              ),
                              onPressed: busy ? null : onSave,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppButton(
                              label: l10n.commonShare,
                              height: 44,
                              expand: true,
                              icon: const KubaiLineIcon(
                                KubaiLineIcons.share,
                                size: 15,
                              ),
                              onPressed: busy ? null : onShare,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AppButton(
                        label: l10n.commonClose,
                        variant: AppButtonVariant.ghost,
                        onPressed: onClose,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
