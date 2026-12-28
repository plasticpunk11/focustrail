import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import 'archive_card.dart';

/// 紧凑空态卡：用于「所选周期/区间无记录」与「标签筛选为空」。
class ArchiveEmptyState extends StatelessWidget {
  const ArchiveEmptyState({
    super.key,
    required this.title,
    required this.description,
    required this.primaryLabel,
    required this.onPrimary,
    required this.isFiltered,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String description;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final bool isFiltered;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return ArchiveCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(16),
            ),
            child: AppIcon(
              isFiltered
                  ? const KubaiLineIcon(KubaiLineIcons.filter)
                  : const KubaiDuotoneIcon(KubaiDuotoneIcons.calendar),
              size: 22,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(
              size: 17,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            description,
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(
              size: 13,
              height: 1.6,
              color: tokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 18),
          _ActionButton(
            actionKey: const ValueKey<String>('archive-empty-action'),
            label: primaryLabel,
            filled: true,
            tokens: tokens,
            onTap: onPrimary,
          ),
          if (secondaryLabel != null && onSecondary != null) ...<Widget>[
            const SizedBox(height: 8),
            _ActionButton(
              actionKey: const ValueKey<String>(
                'archive-empty-secondary-action',
              ),
              label: secondaryLabel!,
              filled: false,
              tokens: tokens,
              onTap: onSecondary!,
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.actionKey,
    required this.label,
    required this.filled,
    required this.tokens,
    required this.onTap,
  });

  final Key actionKey;
  final String label;
  final bool filled;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        key: actionKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? tokens.ctaBg : tokens.bgElevated,
            borderRadius: BorderRadius.circular(12),
            border: filled ? null : Border.all(color: tokens.hairline),
          ),
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 14,
              weight: FontWeight.w600,
              color: filled ? tokens.ctaInk : tokens.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
