import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../domain/models/route.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_card_parts.dart';
import 'home_catalog_data.dart';

/// 时令策展大卡（横滑）：5dp 暖白画框 + 24 圆角 + 照片遮罩与季节徽标。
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
    return AppPressable(
      onTap: onTap,
      pressedScale: 0.98,
      semanticsLabel: '${pick.season} ${pick.title}',
      excludeChildSemantics: true,
      child: HomePhotoFrame(
        frame: 5,
        radius: AppRadii.lg,
        child: SizedBox(
          width: 300,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: InvertedImage(
                  assetPath: route.coverImage,
                  cacheWidth: 720,
                  invertInDark: false,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        tokens.photoScrim.withValues(alpha: 0.44),
                        tokens.photoScrim.withValues(alpha: 0.66),
                        tokens.photoScrim.withValues(alpha: 0.84),
                      ],
                      stops: <double>[0.0, 0.55, 1.0],
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 214),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s2,
                          vertical: AppSpacing.s1,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.textOnMedia.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(
                            color: tokens.textOnMedia.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Text(
                          pick.season,
                          style: AppTextStyles.badge(color: tokens.textOnMedia)
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.08,
                              ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        pick.title,
                        style: AppTextStyles.editorial(
                          size: 24,
                          weight: FontWeight.w600,
                          height: AppFonts.isCjkLocale ? 1.4 : 1.25,
                          color: tokens.textOnMedia,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      Wrap(
                        spacing: AppSpacing.s2,
                        runSpacing: AppSpacing.s1,
                        children: <Widget>[
                          for (final String theme in route.themes.take(2))
                            homeTagChip(tokens, theme, onImage: true),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 编辑精选：两列白卡网格（白框照片 + 地区 + 路线名 + 难度胶囊）。
class HomeEditorialCollage extends StatelessWidget {
  const HomeEditorialCollage({super.key, required this.picks});

  final List<HomePick> picks;

  @override
  Widget build(BuildContext context) {
    if (picks.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double cardWidth = width >= 340 ? (width - 10) / 2 : width;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final HomePick pick in picks)
              SizedBox(
                width: cardWidth,
                child: HomePickCard(pick: pick),
              ),
          ],
        );
      },
    );
  }
}

/// 编辑精选路线卡（白底 + 3dp 白框照片 + 元信息）。
class HomePickCard extends StatelessWidget {
  const HomePickCard({super.key, required this.pick});

  final HomePick pick;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Route route = pick.route;
    return AppPressable(
      onTap: () => openHomeDetail(context, route.id),
      pressedScale: 0.98,
      semanticsLabel: '${route.region} ${route.name}',
      excludeChildSemantics: true,
      child: Container(
        decoration: homeCardDecoration(tokens, radius: AppRadii.md),
        padding: const EdgeInsets.all(AppSpacing.s1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            HomePhotoFrame(
              frame: 3,
              radius: AppRadii.sm,
              shadow: false,
              child: SizedBox(
                height: 116,
                child: InvertedImage(
                  assetPath: route.coverImage,
                  cacheWidth: 520,
                  invertInDark: false,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s2,
                AppSpacing.s2,
                AppSpacing.s2,
                AppSpacing.s1,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    route.region,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(color: tokens.textMuted),
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    route.name,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label(color: tokens.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surfaceRaised,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      l10n.homeDifficultyShort(route.difficulty),
                      style: AppTextStyles.badge(color: tokens.textSecondary),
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
    return AppPressable(
      onTap: onTap,
      pressedScale: 0.98,
      semanticsLabel: '$title ${route.name}',
      excludeChildSemantics: true,
      child: Container(
        width: 168,
        decoration: homeCardDecoration(tokens, radius: AppRadii.md),
        clipBehavior: Clip.antiAlias,
        padding: const EdgeInsets.all(AppSpacing.s1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            HomePhotoFrame(
              frame: 3,
              radius: AppRadii.sm,
              shadow: false,
              child: SizedBox(
                width: double.infinity,
                height: 92,
                child: InvertedImage(
                  assetPath: route.coverImage,
                  cacheWidth: 380,
                  invertInDark: false,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label(color: tokens.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    l10n.homeRouteMeta(
                      route.distanceKm.toStringAsFixed(1),
                      route.difficulty,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(color: tokens.textMuted),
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
    return AppPressable(
      onTap: onTap,
      pressedScale: 0.98,
      semanticsLabel: '${route.region} ${route.name}',
      excludeChildSemantics: true,
      child: Container(
        width: 214,
        decoration: homeCardDecoration(tokens, radius: AppRadii.md),
        padding: const EdgeInsets.all(AppSpacing.s1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            HomePhotoFrame(
              frame: 3,
              radius: AppRadii.sm,
              shadow: false,
              child: SizedBox(
                height: 132,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    InvertedImage(
                      assetPath: route.coverImage,
                      cacheWidth: 520,
                      invertInDark: false,
                    ),
                    Positioned(
                      top: AppSpacing.s2,
                      left: AppSpacing.s2,
                      child: homeDiffBadge(tokens, l10n, route.difficulty),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    route.region,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(color: tokens.textMuted),
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    route.name,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label(color: tokens.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    pick.quote,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 12,
                      italic: true,
                      height: 1.4,
                      color: tokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Wrap(
                    spacing: AppSpacing.s1,
                    runSpacing: AppSpacing.s1,
                    children: <Widget>[
                      for (final String theme in route.themes.take(2))
                        homeTagChip(tokens, theme),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    l10n.homeWorldMeta(
                      route.bestSeason,
                      route.distanceKm.toStringAsFixed(1),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(color: tokens.textMuted),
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
