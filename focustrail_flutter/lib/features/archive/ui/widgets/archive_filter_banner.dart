import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 标签筛选状态条：只看「X」 清除。
class ArchiveFilterBanner extends StatelessWidget {
  const ArchiveFilterBanner({
    super.key,
    required this.tagName,
    required this.onClear,
  });

  final String tagName;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          KubaiLineIcon(
            KubaiLineIcons.filter,
            size: 15,
            color: tokens.inkPrimary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.archiveFilterBanner(tagName),
                maxLines: 1,
                style: AppTextStyles.sans(
                  size: 13,
                  weight: FontWeight.w500,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: l10n.archiveClearTagFilter,
            child: GestureDetector(
              key: const ValueKey<String>('archive-filter-clear'),
              behavior: HitTestBehavior.opaque,
              onTap: onClear,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                child: Text(
                  l10n.archiveClearTagFilter,
                  style: AppTextStyles.sans(
                    size: 13,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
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
