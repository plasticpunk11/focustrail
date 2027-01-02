import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/app_separator.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/landmark.dart';
import '../../../../domain/models/route.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/explore_controller.dart';
import 'explore_filter_sheet.dart';
import 'roam_places_section.dart';

/// 探索页搜索面板：区域灵感 chips + 结果计数 / 筛选 + 路线结果行。
///
/// 首屏只留搜索胶囊，列表与数量信息全部收在这里（地图优先）。
class ExploreSearchPanel extends ConsumerStatefulWidget {
  const ExploreSearchPanel({super.key});

  @override
  ConsumerState<ExploreSearchPanel> createState() => _ExploreSearchPanelState();
}

class _ExploreSearchPanelState extends ConsumerState<ExploreSearchPanel> {
  late final TextEditingController _input;

  @override
  void initState() {
    super.initState();
    _input = TextEditingController(
      text: ref.read(exploreControllerProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final ExploreState state = ref.watch(exploreControllerProvider);
    final ExploreController controller = ref.read(
      exploreControllerProvider.notifier,
    );

    final RouteSearchIndex? searchIndex = ref
        .watch(routeSearchIndexProvider)
        .valueOrNull;
    final List<Route> filtered = catalog == null
        ? const <Route>[]
        : filterRoutes(catalog.routes, state, searchIndex: searchIndex);
    final bool searching = state.searchQuery.trim().isNotEmpty;
    final List<Route> results = searching
        ? filtered
        : visibleFilteredRoutes(
            filtered: filtered,
            visibleRouteIds: state.visibleRouteIds,
          );
    final double safeBottom = MediaQuery.paddingOf(context).bottom;

    return ColoredBox(
      color: tokens.surfaceCanvas,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.s2,
                AppSpacing.page,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: AppInput(
                      key: const Key('explore-search'),
                      controller: _input,
                      autofocus: true,
                      onChanged: controller.setSearchQuery,
                      placeholder: l10n.exploreSearchHint,
                    ),
                  ),
                  if (state.searchQuery.isNotEmpty)
                    AppPressable(
                      key: const Key('explore-search-clear'),
                      onTap: () {
                        _input.clear();
                        controller.setSearchQuery('');
                      },
                      semanticsLabel: l10n.exploreClearSearch,
                      excludeChildSemantics: true,
                      pressedColor: tokens.statePressed,
                      pressedScale: 1,
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Center(
                          child: AppIcon(
                            const KubaiLineIcon(KubaiLineIcons.x),
                            size: 18,
                            color: tokens.textMuted,
                          ),
                        ),
                      ),
                    ),
                  AppButton(
                    key: const Key('explore-search-cancel'),
                    label: l10n.commonCancel,
                    variant: AppButtonVariant.ghost,
                    height: 44,
                    onPressed: controller.closeSearch,
                  ),
                ],
              ),
            ),
            Expanded(
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: <Widget>[
                  // 区域灵感（原顶部标签条，只在搜索面板出现）。
                  if (catalog != null && catalog.regionPresets.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s3),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.page,
                          ),
                          child: Row(
                            children: <Widget>[
                              for (
                                int i = 0;
                                i < catalog.regionPresets.length;
                                i += 1
                              ) ...<Widget>[
                                if (i > 0) const SizedBox(width: AppSpacing.s2),
                                _RegionPresetChip(
                                  key: Key(
                                    'explore-preset-${catalog.regionPresets[i].id}',
                                  ),
                                  preset: catalog.regionPresets[i],
                                  active:
                                      state.activeRegionId ==
                                      catalog.regionPresets[i].id,
                                  tokens: tokens,
                                  onTap: () => controller.jumpToPreset(
                                    catalog.regionPresets[i],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  // 漫游地点分区（首批策展地点卡；feature flag 关闭时不渲染）。
                  SliverToBoxAdapter(
                    child: RoamPlacesSection(query: state.searchQuery),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        AppSpacing.s4,
                        AppSpacing.page,
                        AppSpacing.s1,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.s2,
                        runSpacing: AppSpacing.s1,
                        children: <Widget>[
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              searching
                                  ? l10n.exploreSearchResultsCount(
                                      results.length,
                                    )
                                  : l10n.exploreSearchAreaCount(results.length),
                              key: const Key('explore-result-count'),
                              style: AppTextStyles.caption(
                                color: tokens.textMuted,
                              ),
                            ),
                          ),
                          AppPressable(
                            key: const Key('explore-filter-button'),
                            onTap: () => ExploreFilterSheet.show(context),
                            semanticsLabel: state.activeFilterCount > 0
                                ? l10n.exploreFilterWithCount(
                                    state.activeFilterCount,
                                  )
                                : l10n.exploreFilter,
                            excludeChildSemantics: true,
                            pressedScale: 0.98,
                            child: Container(
                              constraints: const BoxConstraints(
                                minHeight: 44,
                                minWidth: 44,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    state.activeFilterCount > 0
                                        ? l10n.exploreFilterWithCount(
                                            state.activeFilterCount,
                                          )
                                        : l10n.exploreFilter,
                                    style: AppTextStyles.label(
                                      size: 13,
                                      color: tokens.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (results.isEmpty)
                    SliverToBoxAdapter(
                      child: _ExploreSearchEmptyState(
                        tokens: tokens,
                        onReset: () {
                          _input.clear();
                          controller.setSearchQuery('');
                          controller.resetFilters();
                        },
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        0,
                        AppSpacing.page,
                        safeBottom + AppSpacing.s6,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((
                          BuildContext context,
                          int index,
                        ) {
                          if (index.isOdd) return const AppSeparator();
                          final Route route = results[index ~/ 2];
                          return _RouteResultRow(
                            key: Key('route-row-${route.id}'),
                            route: route,
                            tokens: tokens,
                            onTap: () => controller.selectRoute(route),
                          );
                        }, childCount: results.length * 2 - 1),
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

class _RegionPresetChip extends StatelessWidget {
  const _RegionPresetChip({
    super.key,
    required this.preset,
    required this.active,
    required this.tokens,
    required this.onTap,
  });

  final MapRegionPreset preset;
  final bool active;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      semanticsLabel: preset.label,
      semanticsSelected: active,
      excludeChildSemantics: true,
      pressedScale: 0.98,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
        decoration: BoxDecoration(
          color: active ? tokens.actionPrimary : tokens.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(
            color: active ? tokens.actionPrimary : tokens.borderHairline,
          ),
        ),
        child: Text(
          preset.label,
          style: AppTextStyles.label(
            size: 13,
            color: active ? tokens.actionPrimaryInk : tokens.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _ExploreSearchEmptyState extends StatelessWidget {
  const _ExploreSearchEmptyState({required this.tokens, required this.onReset});

  final DesignTokens tokens;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      key: const Key('explore-empty-state'),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s6,
        AppSpacing.s6,
        AppSpacing.s6,
        MediaQuery.paddingOf(context).bottom + AppSpacing.s6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppIcon(
            const KubaiLineIcon(KubaiLineIcons.search),
            size: 28,
            color: tokens.textMuted,
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            l10n.exploreEmptyTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.title(size: 18, color: tokens.textPrimary),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            l10n.exploreNoResults,
            textAlign: TextAlign.center,
            style: AppTextStyles.body(size: 14, color: tokens.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s4),
          AppButton(
            key: const Key('explore-empty-reset'),
            label: l10n.exploreEmptyAction,
            variant: AppButtonVariant.outline,
            onPressed: onReset,
          ),
        ],
      ),
    );
  }
}

class _RouteResultRow extends StatelessWidget {
  const _RouteResultRow({
    super.key,
    required this.route,
    required this.tokens,
    required this.onTap,
  });

  final Route route;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String distance = l10n.mapPinDistance(
      route.distanceKm.toStringAsFixed(1),
    );
    final String meta =
        '${route.region} · $distance · ${'★' * route.difficulty}';
    return AppPressable(
      onTap: onTap,
      semanticsLabel: l10n.exploreRouteRowSemantics(
        route.name,
        route.region,
        distance,
      ),
      excludeChildSemantics: true,
      pressedColor: tokens.statePressed,
      pressedScale: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: tokens.photoFrame,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: tokens.borderHairline),
                  boxShadow: AppShadows.sm(tokens),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.xs),
                  child: InvertedImage(
                    assetPath: route.coverImage,
                    cacheWidth: 160,
                    invertInDark: false,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      route.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.editorial(
                        size: 15,
                        weight: FontWeight.w600,
                        color: tokens.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      meta,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption(color: tokens.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              AppIcon(
                const KubaiLineIcon(KubaiLineIcons.chevronRight),
                size: 18,
                color: tokens.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
