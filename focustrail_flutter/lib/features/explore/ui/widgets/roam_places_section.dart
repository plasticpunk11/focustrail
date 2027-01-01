import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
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
          padding: const EdgeInsets.fromLTRB(18, 16, 16, 8),
          child: Row(
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B),
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: const Color(0xFFFFB020).withValues(alpha: 0.5),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.roamPlacesSection,
                key: const Key('roam-places-section-title'),
                style: AppTextStyles.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.roamPlaceCount(places.length),
                style: AppTextStyles.mono(size: 10.5, color: tokens.textMuted),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 136,
          child: ListView.separated(
            key: const Key('roam-places-list'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: places.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: 10),
            itemBuilder: (BuildContext context, int index) =>
                _RoamPlaceCard(place: places[index]),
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
    return Semantics(
      button: true,
      label: l10n.roamPlaceCardSemantics(copy.name, copy.region),
      child: GestureDetector(
        key: Key('roam-place-card-${place.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          ref.read(exploreControllerProvider.notifier).selectRoamPlace(place);
          RoamPlaceSheet.show(context, place: place);
        },
        child: Container(
          width: 236,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF59E0B),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      copy.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.editorial(
                        size: 15,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                  Text(
                    copy.englishName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: 9.5,
                      color: tokens.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                copy.region,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(size: 10.5, color: tokens.textMuted),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  copy.blurb,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 11,
                    height: 1.45,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.roamPlaceBestTime(copy.bestTime),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 10,
                        color: tokens.textMuted,
                      ),
                    ),
                  ),
                  Text(
                    l10n.roamPlaceDurationRange(
                      kRoamMinMinutes,
                      kRoamMaxMinutes,
                    ),
                    maxLines: 1,
                    style: AppTextStyles.mono(
                      size: 9.5,
                      color: tokens.textMuted,
                    ),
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
