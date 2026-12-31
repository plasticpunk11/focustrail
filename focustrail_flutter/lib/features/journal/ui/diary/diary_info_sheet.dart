import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'diary_l10n.dart';

/// 「关于这页内容」浮层：由日记刊头的说明钮打开，只读说明四项来源。
Future<void> showDiaryInfoSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showAppSheet<void>(
    context,
    builder: (BuildContext sheetContext) {
      final DesignTokens tokens = sheetContext.tokens;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.journalDiaryInfoTitle,
                      style: AppTextStyles.editorial(
                        size: 18,
                        weight: FontWeight.w600,
                        height: 1.4,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.journalDiaryInfoSubtitle,
                      style: AppTextStyles.sans(
                        size: 12,
                        height: 1.6,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AppIconButton(
                key: const ValueKey<String>('diary-info-close'),
                icon: const KubaiLineIcon(KubaiLineIcons.x),
                label: l10n.commonClose,
                size: 18,
                hitSize: 48,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoItem(
            title: l10n.journalDiaryInfoFactsTitle,
            body: l10n.journalDiaryInfoFactsBody,
            tokens: tokens,
          ),
          const SizedBox(height: 10),
          _InfoItem(
            title: l10n.journalDiaryInfoTextTitle,
            body: l10n.journalDiaryInfoTextBody,
            tokens: tokens,
          ),
          const SizedBox(height: 10),
          _InfoItem(
            title: l10n.journalDiaryInfoImageTitle,
            body: l10n.journalDiaryInfoImageBody,
            tokens: tokens,
          ),
          const SizedBox(height: 10),
          _InfoItem(
            title: l10n.journalDiaryInfoReadonlyTitle,
            body: l10n.journalDiaryInfoReadonlyBody,
            tokens: tokens,
          ),
        ],
      );
    },
  );
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.title,
    required this.body,
    required this.tokens,
  });

  final String title;
  final String body;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: tokens.bgCanvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: diaryHairlineSoft(tokens), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: AppTextStyles.sans(
              size: 13,
              weight: FontWeight.w600,
              height: 1.5,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: AppTextStyles.sans(
              size: 12,
              height: 1.75,
              color: tokens.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
