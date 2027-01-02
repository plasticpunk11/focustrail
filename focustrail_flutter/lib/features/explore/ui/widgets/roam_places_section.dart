import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/roam_place.dart';
import '../../../../domain/support/roam_policy.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/l10n/roam_place_copy.dart';
import '../../controller/explore_controller.dart';
import 'roam_place_sheet.dart';

/// 搜索面板「漫游地点」分区：首批策展地点卡（地点名、区域、一句编辑手记、
/// 最佳时段、预计时长）。点击卡片选中地点并打开 [RoamPlaceSheet]。
class RoamPlacesSection extends ConsumerWidget {
  const RoamPlacesSection({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kRoamModeEnabled) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final List<RoamPlace> all =
        ref.watch(roamPlacesProvider).valueOrNull ?? const <RoamPlace>[];
    if (all.isEmpty) return const SizedBox.shrink();
    final String q = query.trim().toLowerCase();
    final List<RoamPlace> places = q.isEmpty
        ? all
        : all
              .where((RoamPlace place) {
                final RoamPlaceCopy copy = roamPlaceCopy(l10n, place);
                final String hay =
                    '${copy.name} ${copy.englishName} ${copy.region} '
                            '${copy.blurb} ${copy.tags.join(' ')}'
                        .toLowerCase();
                return hay.contains(q);
              })
              .toList(growable: false);
    if (places.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.s4,
            AppSpacing.page,
            AppSpacing.s2,
          ),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s1,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: tokens.statusWarning,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Text(
                    l10n.roamPlacesSection,
                    key: const Key('roam-places-section-title'),
                    style: AppTextStyles.label(
                      size: 13,
                      color: tokens.textPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                l10n.roamPlaceCount(places.length),
                style: AppTextStyles.caption(color: tokens.textMuted),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          key: const Key('roam-places-list'),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < places.length; i += 1) ...<Widget>[
                if (i > 0) const SizedBox(width: AppSpacing.s3),
                _RoamPlaceCard(place: places[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RoamPlaceCard extends ConsumerWidget {
  const _RoamPlaceCard({required this.place});

  final RoamPlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RoamPlaceCopy copy = roamPlaceCopy(l10n, place);
    return AppPressable(
      key: Key('roam-place-card-${place.id}'),
      onTap: () {
        ref.read(exploreControllerProvider.notifier).selectRoamPlace(place);
        RoamPlaceSheet.show(context, place: place);
      },
      semanticsLabel: l10n.roamPlaceCardSemantics(copy.name, copy.region),
      excludeChildSemantics: true,
      pressedScale: 0.98,
      child: Container(
        width: 236,
        padding: const EdgeInsets.all(AppSpacing.s3),
        decoration: BoxDecoration(
          color: tokens.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: tokens.statusWarning.withValues(alpha: 0.35),
          ),
          boxShadow: AppShadows.sm(tokens),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: tokens.statusWarning,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Text(
                    copy.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 16,
                      weight: FontWeight.w600,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(
              copy.englishName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(color: tokens.textMuted),
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(
              copy.region,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(color: tokens.textMuted),
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              copy.blurb,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body(
                size: 14,
                height: 1.5,
                color: tokens.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.s2),
            Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  l10n.roamPlaceBestTime(copy.bestTime),
                  style: AppTextStyles.caption(color: tokens.textMuted),
                ),
                Text(
                  l10n.roamPlaceDurationRange(kRoamMinMinutes, kRoamMaxMinutes),
                  style: AppTextStyles.caption(color: tokens.textMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
