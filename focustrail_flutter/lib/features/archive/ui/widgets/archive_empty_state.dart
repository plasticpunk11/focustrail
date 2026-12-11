import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import 'archive_card.dart';

class ArchiveEmptyState extends StatelessWidget {
  const ArchiveEmptyState({
    super.key,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return ArchiveCard(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 34),
      child: Column(
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              LucideIcons.barChart3,
              size: 25,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(
              size: 19,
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
              height: 1.65,
              color: tokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 20),
          Semantics(
            button: true,
            child: GestureDetector(
              key: const ValueKey<String>('archive-empty-action'),
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.ctaBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  actionLabel,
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
