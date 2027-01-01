import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../domain/models/milestone.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/trek.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_card_parts.dart';

/// 当前旅程条：封面缩略 + 路线名 + 进度微条。
class HomeCurrentStrip extends StatelessWidget {
  const HomeCurrentStrip({
    super.key,
    required this.trek,
    required this.route,
    required this.nextMilestone,
    required this.progressPct,
    required this.onTap,
  });

  final Trek trek;
  final Route route;
  final Milestone? nextMilestone;
  final double progressPct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: homeCardDecoration(tokens, radius: 16),
        padding: const EdgeInsets.all(10),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: SizedBox(
                width: 46,
                height: 46,
                child: InvertedImage(
                  assetPath: route.coverImage,
                  cacheWidth: 160,
                  invertInDark: false,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.homeCurrentTrek(route.region),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sans(
                      size: 10,
                      color: tokens.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    route.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 13.5,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  homeMiniBar(tokens, progressPct / 100),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${progressPct.toStringAsFixed(1)}%',
              style: AppTextStyles.mono(
                size: 13,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
