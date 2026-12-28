import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 海报预览浮层：预览图 + 保存/分享/关闭。
class SettlementPosterPreview extends StatelessWidget {
  const SettlementPosterPreview({
    super.key,
    required this.bytes,
    required this.busy,
    required this.onSave,
    required this.onShare,
    required this.onClose,
  });

  final Uint8List bytes;
  final bool busy;
  final Future<void> Function() onSave;
  final Future<void> Function() onShare;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: ColoredBox(
          color: const Color(0xBF000000),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                constraints: const BoxConstraints(maxWidth: 348),
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.bgSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.memory(
                        bytes,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 8,
                      children: <Widget>[
                        AppButton(
                          label: l10n.settlementSaveCard,
                          height: 40,
                          icon: const KubaiLineIcon(
                            KubaiLineIcons.download,
                            size: 14,
                          ),
                          isBusy: busy,
                          onPressed: () => unawaited(onSave()),
                        ),
                        AppButton(
                          label: l10n.commonShare,
                          variant: AppButtonVariant.outline,
                          height: 40,
                          icon: const KubaiLineIcon(
                            KubaiLineIcons.share,
                            size: 14,
                          ),
                          onPressed: busy ? null : () => unawaited(onShare()),
                        ),
                        AppButton(
                          label: l10n.commonClose,
                          variant: AppButtonVariant.ghost,
                          height: 40,
                          onPressed: busy ? null : onClose,
                        ),
                      ],
                    ),
                    if (busy) ...<Widget>[
                      const SizedBox(height: 12),
                      const AppSpinner(size: 20),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
