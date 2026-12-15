import 'package:flutter/widgets.dart' hide Route;
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
                    style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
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

/// 未开始时的「开启旅程」条。
class HomeStartStrip extends StatelessWidget {
  const HomeStartStrip({super.key, required this.onTap});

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
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tokens.hairline),
              ),
              child: Icon(
                LucideIcons.compass,
                size: 20,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.homeStartJourney,
                    style: AppTextStyles.editorial(
                      size: 15,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.homeStartJourneySubtitle,
                    style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.arrowUpRight, size: 18, color: tokens.inkMuted),
          ],
        ),
      ),
    );
  }
}

/// 旅程页「结伴徒步」入口卡（视觉对齐 design-demo `.party-banner`）。
///
/// 先发起再选路线：默认带入进行中路线（无则回退默认精选武功山），
/// 点击进入创建房间抽屉，在抽屉里确认路线、目标与人数。
class HomePartyBanner extends StatelessWidget {
  const HomePartyBanner({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.homePartySemantics,
      child: GestureDetector(
        key: const Key('home-party-banner'),
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          decoration: homeCardDecoration(tokens, radius: 20),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: tokens.ctaBg,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x2E000000),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  LucideIcons.usersRound,
                  size: 23,
                  color: tokens.ctaInk,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'PARTY TREK',
                      style: AppTextStyles.mono(
                        size: 9.5,
                        letterSpacing: 1.6,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.homePartyTitle,
                      style: AppTextStyles.sans(
                        size: 14.5,
                        weight: FontWeight.w700,
                        letterSpacing: -0.1,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.homePartySubtitle,
                      style: AppTextStyles.sans(
                        size: 11.5,
                        height: 1.35,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.homePartyCreate,
                    style: AppTextStyles.sans(
                      size: 12,
                      weight: FontWeight.w600,
                      color: tokens.inkSecondary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 14,
                    color: tokens.inkSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
