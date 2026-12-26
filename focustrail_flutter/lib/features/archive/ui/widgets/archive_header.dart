import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ArchiveHeader extends StatelessWidget {
  const ArchiveHeader({
    super.key,
    required this.backLabel,
    required this.onBackToCurrent,
  });

  /// 空串表示当前周期，不显示「回到…」按钮。
  final String backLabel;
  final VoidCallback onBackToCurrent;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            l10n.tabArchive,
            style: AppTextStyles.sans(
              size: 34,
              weight: FontWeight.w600,
              height: 1.2,
              letterSpacing: -1.19,
              color: tokens.inkPrimary,
            ),
          ),
        ),
        if (backLabel.isNotEmpty) ...<Widget>[
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: backLabel,
            child: GestureDetector(
              key: const ValueKey<String>('archive-back-to-current'),
              behavior: HitTestBehavior.opaque,
              onTap: onBackToCurrent,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.bgElevated,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        LucideIcons.rotateCcw,
                        size: 14,
                        color: tokens.inkSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        backLabel,
                        maxLines: 1,
                        style: AppTextStyles.sans(
                          size: 13,
                          weight: FontWeight.w500,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
