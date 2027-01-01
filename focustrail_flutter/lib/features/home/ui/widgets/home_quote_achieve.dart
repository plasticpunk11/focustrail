import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/view_swap.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_card_parts.dart';

/// 编辑手记引用块：左侧竖线 + ViewSwap 轮换句子。
class HomeQuoteBlock extends StatelessWidget {
  const HomeQuoteBlock({super.key, required this.quote, required this.index});

  final String quote;
  final int index;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: tokens.inkPrimary, width: 3)),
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
                height: 1.3,
                color: tokens.inkPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.homeEditorsNote,
            style: AppTextStyles.mono(
              size: 10,
              letterSpacing: 1.6,
              color: tokens.textMuted,
            ),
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
        decoration: homeCardDecoration(tokens, radius: 15),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
        child: Column(
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    value,
                    style: AppTextStyles.mono(
                      size: 18,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 2, bottom: 1),
                    child: Text(
                      unit,
                      style: AppTextStyles.sans(
                        size: 10,
                        color: tokens.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: AppTextStyles.sans(size: 9.5, color: tokens.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
