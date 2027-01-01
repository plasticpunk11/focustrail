import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../domain/models/route.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_card_parts.dart';
import 'home_catalog_data.dart';

/// 时令策展大卡（横滑）。
class HomeSeasonCard extends StatelessWidget {
  const HomeSeasonCard({
    super.key,
    required this.pick,
    required this.route,
    required this.onTap,
  });

  final HomeSeasonPick pick;
  final Route route;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: 300,
          height: 200,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              InvertedImage(
                assetPath: route.coverImage,
                cacheWidth: 720,
                invertInDark: false,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Color(0x00000000),
                      Color(0x22000000),
                      Color(0xCC000000),
                    ],
                    stops: <double>[0.35, 0.62, 1],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 15,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      pick.kicker,
                      style: AppTextStyles.mono(
                        size: 10,
                        letterSpacing: 1.2,
                        color: const Color(0xFFFFFFFF).withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      pick.title,
                      style: AppTextStyles.editorial(
                        size: 19,
                        weight: FontWeight.w600,
                        color: const Color(0xFFFFFFFF),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      pick.desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 11,
                        color: const Color(0xFFFFFFFF).withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: <Widget>[
                        for (final String theme in route.themes.take(2))
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: homeTagChip(tokens, theme, onImage: true),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 编辑精选错落拼贴：1 大 + 2 小。
class HomeEditorialCollage extends StatelessWidget {
  const HomeEditorialCollage({super.key, required this.picks});

  final List<HomePick> picks;

  @override
  Widget build(BuildContext context) {
    if (picks.length < 3) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      height: 236,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: HomeBigPick(pick: picks[0])),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              children: <Widget>[
                Expanded(child: HomeSmallPick(pick: picks[1])),
                const SizedBox(height: 11),
                Expanded(child: HomeSmallPick(pick: picks[2])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HomeBigPick extends StatelessWidget {
  const HomeBigPick({super.key, required this.pick});

  final HomePick pick;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Route route = pick.route;
    return GestureDetector(
      onTap: () => openHomeDetail(context, pick.route.id),
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            InvertedImage(
              assetPath: route.coverImage,
              cacheWidth: 560,
              invertInDark: false,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0x00000000),
                    Color(0x1A000000),
                    Color(0xCC000000),
                  ],
                  stops: <double>[0.4, 0.62, 1],
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: homeDiffBadge(tokens, l10n, route.difficulty),
            ),
            Positioned(
              left: 13,
              right: 13,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    route.region,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: 9.5,
                      color: const Color(0xFFFFFFFF).withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    route.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 16,
                      weight: FontWeight.w600,
                      height: 1.2,
                      color: const Color(0xFFFFFFFF),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    pick.quote,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 11,
                      italic: true,
                      height: 1.35,
                      color: const Color(0xFFFFFFFF).withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeSmallPick extends StatelessWidget {
  const HomeSmallPick({super.key, required this.pick});

  final HomePick pick;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Route route = pick.route;
    return GestureDetector(
      onTap: () => openHomeDetail(context, route.id),
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            InvertedImage(
              assetPath: route.coverImage,
              cacheWidth: 480,
              invertInDark: false,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0x00000000), Color(0xCC000000)],
                  stops: <double>[0.35, 1],
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: homeDiffBadge(tokens, l10n, route.difficulty),
            ),
            Positioned(
              left: 11,
              right: 11,
              bottom: 9,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    route.region,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: 9,
                      color: const Color(0xFFFFFFFF).withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    route.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 13.5,
                      weight: FontWeight.w600,
                      height: 1.2,
                      color: const Color(0xFFFFFFFF),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 按心境挑选卡（横滑）。
class HomeMoodCard extends StatelessWidget {
  const HomeMoodCard({
    super.key,
    required this.title,
    required this.route,
    required this.onTap,
  });

  final String title;
  final Route route;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 152,
        decoration: homeCardDecoration(tokens, radius: 16),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              height: 92,
              child: InvertedImage(
                assetPath: route.coverImage,
                cacheWidth: 380,
                invertInDark: false,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 14,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.homeRouteMeta(
                      route.distanceKm.toStringAsFixed(1),
                      route.difficulty,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: 10,
                      color: tokens.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 世界路线大卡（横滑）。
class HomeWorldCard extends StatelessWidget {
  const HomeWorldCard({super.key, required this.pick, required this.onTap});

  final HomePick pick;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Route route = pick.route;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 214,
        decoration: homeCardDecoration(tokens, radius: 20),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              height: 132,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  InvertedImage(
                    assetPath: route.coverImage,
                    cacheWidth: 520,
                    invertInDark: false,
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: homeDiffBadge(tokens, l10n, route.difficulty),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 11, 13, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    route.region,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: 9.5,
                      color: tokens.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    route.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 15,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    pick.quote,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 11,
                      italic: true,
                      height: 1.4,
                      color: tokens.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: <Widget>[
                      for (final String theme in route.themes.take(2))
                        homeTagChip(tokens, theme),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${route.bestSeason} · ${route.distanceKm.toStringAsFixed(1)} km',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: 9.5,
                      color: tokens.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
