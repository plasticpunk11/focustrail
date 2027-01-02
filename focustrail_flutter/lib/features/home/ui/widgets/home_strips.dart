import 'package:flutter/widgets.dart' hide Route;
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../domain/models/milestone.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/trek.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_card_parts.dart';

/// 当前旅程卡：白框封面缩略图 + 地区/路线名 + 进度数字 + 山径微条。
///
/// B5 试点：与 demo `.trek-card` 对齐（64 缩略图 + 3dp 白框、20/600 路线名、
/// 16/700 tabular 百分比、64×3 微条、chevron）。整卡可点，键盘可达。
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
    return AppPressable(
      onTap: onTap,
      pressedScale: 0.98,
      semanticsLabel: '${l10n.homeCurrentTrek(route.region)} ${route.name}',
      excludeChildSemantics: true,
      child: Container(
        decoration: homeCardDecoration(tokens, radius: AppRadii.md),
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: Row(
          children: <Widget>[
            HomePhotoFrame(
              frame: 3,
              radius: AppRadii.md,
              child: SizedBox(
                width: 58,
                height: 58,
                child: InvertedImage(
                  assetPath: route.coverImage,
                  cacheWidth: 180,
                  invertInDark: false,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.homeCurrentTrek(route.region),
                    style: AppTextStyles.caption(color: tokens.textMuted),
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    route.name,
                    style: AppTextStyles.title(color: tokens.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  '${progressPct.toStringAsFixed(1)}%',
                  style: AppTextStyles.numeric(
                    size: 16,
                    weight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                SizedBox(
                  width: 64,
                  child: homeMiniBar(tokens, progressPct / 100),
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.s1),
            AppIcon(
              const KubaiLineIcon(KubaiLineIcons.chevronRight),
              size: 16,
              color: tokens.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
