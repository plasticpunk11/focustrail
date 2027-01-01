import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/services/roam_journal_composer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'roam_route_thumbnail.dart';

/// 漫游结算页手账预览：标题 + 开篇 + 路过句 + 收尾 + 路线缩略图。
class SettlementRoamJournalPreview extends StatelessWidget {
  const SettlementRoamJournalPreview({
    super.key,
    required this.draft,
    required this.tokens,
  });

  final RoamJournalDraft draft;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> lines = draft.encounterLines.take(2).toList();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.roamSettlementJournalPreviewTitle,
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            draft.title,
            style: AppTextStyles.editorial(
              size: 18,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            draft.opening,
            style: AppTextStyles.sans(
              size: 12,
              height: 1.55,
              color: tokens.inkSecondary,
            ),
          ),
          for (final String line in lines) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              line,
              style: AppTextStyles.sans(
                size: 12,
                height: 1.55,
                color: tokens.inkSecondary,
              ),
            ),
          ],
          if (draft.closing.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              draft.closing,
              style: AppTextStyles.sans(
                size: 12,
                height: 1.55,
                color: tokens.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 14),
          RoamRouteThumbnail(
            coordinates: draft.routeCoordinates,
            tokens: tokens,
            height: 120,
          ),
        ],
      ),
    );
  }
}
