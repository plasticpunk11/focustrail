import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'archive_card.dart';

/// 首次使用空态：隐藏筛选器，只保留插画、价值预览与开始按钮。
class ArchiveFirstRun extends StatelessWidget {
  const ArchiveFirstRun({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> values = <String>[
      l10n.archiveFirstRunValue1,
      l10n.archiveFirstRunValue2,
      l10n.archiveFirstRunValue3,
    ];
    return ArchiveCard(
      padding: const EdgeInsets.fromLTRB(22, 34, 22, 28),
      child: Column(
        children: <Widget>[
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              shape: BoxShape.circle,
            ),
            child: AppIcon(
              const KubaiLineIcon(KubaiLineIcons.footprints),
              size: 36,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.archiveEmptyStartTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(
              size: 21,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.archiveEmptyStartDescription,
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(
              size: 13,
              height: 1.6,
              color: tokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final String value in values) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: <Widget>[
                        AppIcon(
                          const KubaiLineIcon(KubaiLineIcons.check),
                          size: 15,
                          color: tokens.inkPrimary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            value,
                            style: AppTextStyles.sans(
                              size: 13,
                              color: tokens.inkSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          Semantics(
            button: true,
            child: GestureDetector(
              key: const ValueKey<String>('archive-empty-action'),
              behavior: HitTestBehavior.opaque,
              onTap: onStart,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.ctaBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.archiveStartFocus,
                  style: AppTextStyles.sans(
                    size: 14,
                    weight: FontWeight.w600,
                    color: tokens.ctaInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
