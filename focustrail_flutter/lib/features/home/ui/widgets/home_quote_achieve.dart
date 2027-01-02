import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/view_swap.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_card_parts.dart';

/// 编辑手记引用块：左侧墨线 + ViewSwap 轮换句子。
class HomeQuoteBlock extends StatelessWidget {
  const HomeQuoteBlock({super.key, required this.quote, required this.index});

  final String quote;
  final int index;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.only(left: AppSpacing.s4),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: tokens.actionPrimary, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ViewSwap(
            child: Text(
              '「$quote」',
              key: ValueKey<int>(index),
              style: AppTextStyles.editorial(
                size: 22,
                weight: FontWeight.w600,
                height: AppFonts.isCjkLocale ? 1.5 : 1.3,
                color: tokens.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            l10n.homeEditorsNote,
            style: AppTextStyles.caption(color: tokens.textMuted),
          ),
        ],
      ),
    );
  }
}

/// 成就三格单元。
class HomeAchieveCell extends StatelessWidget {
  const HomeAchieveCell({
    super.key,
    required this.value,
    required this.unit,
    required this.label,
  });

  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Expanded(
      child: Container(
        decoration: homeCardDecoration(tokens, radius: AppRadii.md),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s2,
          vertical: AppSpacing.s3,
        ),
        child: Column(
          children: <Widget>[
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 2,
              children: <Widget>[
                Text(
                  value,
                  style: AppTextStyles.numericLg(color: tokens.textPrimary),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s1),
                  child: Text(
                    unit,
                    style: AppTextStyles.caption(color: tokens.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(color: tokens.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
