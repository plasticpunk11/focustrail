import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_separator.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/landmark.dart';
import '../../../../domain/models/route.dart';
import '../../controller/explore_controller.dart';
import 'explore_filter_sheet.dart';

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
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final ExploreState state = ref.watch(exploreControllerProvider);
    final ExploreController controller = ref.read(
      exploreControllerProvider.notifier,
    );

    final List<Route> filtered = catalog == null
        ? const <Route>[]
        : filterRoutes(catalog.routes, state);
    final bool searching = state.searchQuery.trim().isNotEmpty;
    final List<Route> results = searching
        ? filtered
        : visibleFilteredRoutes(
            filtered: filtered,
            visibleRouteIds: state.visibleRouteIds,
          );

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: AppInput(
                      key: const Key('explore-search'),
                      controller: _input,
                      autofocus: true,
                      onChanged: controller.setSearchQuery,
                      placeholder: '搜索路线、山脉或地区...',
                    ),
                  ),
                  if (state.searchQuery.isNotEmpty)
                    GestureDetector(
                      key: const Key('explore-search-clear'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _input.clear();
                        controller.setSearchQuery('');
                      },
                      child: Semantics(
                        button: true,
                        label: '清空搜索',
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            LucideIcons.x,
                            size: 14,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ),
                    ),
                  AppButton(
                    key: const Key('explore-search-cancel'),
                    label: '取消',
                    variant: AppButtonVariant.ghost,
                    height: 36,
                    onPressed: controller.closeSearch,
                  ),
                ],
              ),
            ),

            // 区域灵感（原顶部标签条，只在搜索面板出现）。
            if (catalog != null &&
                catalog.regionPresets.isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              SizedBox(
                height: 30,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: catalog.regionPresets.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(width: 6),
                  itemBuilder: (BuildContext context, int index) {
                    final MapRegionPreset preset = catalog.regionPresets[index];
                    final bool active = state.activeRegionId == preset.id;
                    return GestureDetector(
                      key: Key('explore-preset-${preset.id}'),
                      onTap: () => controller.jumpToPreset(preset),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: active ? tokens.ctaBg : tokens.bgSurface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: active
                                ? const Color(0x00000000)
                                : tokens.hairline,
                          ),
                        ),
                        child: Text(
                          preset.label,
                          style: AppTextStyles.sans(
                            size: 11,
                            weight: FontWeight.w500,
                            color: active ? tokens.ctaInk : tokens.inkPrimary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 10, 4),
              child: Row(
                children: <Widget>[
                  Text(
                    searching
                        ? '找到 ${results.length} 条路线'
                        : '此区域 ${results.length} 条路线',
                    key: const Key('explore-result-count'),
                    style: AppTextStyles.sans(
                      size: 11,
                      weight: FontWeight.w500,
                      color: tokens.inkMuted,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    key: const Key('explore-filter-button'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => ExploreFilterSheet.show(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      child: Text(
                        state.activeFilterCount > 0
                            ? '筛选 (${state.activeFilterCount})'
                            : '筛选',
                        style: AppTextStyles.sans(
                          size: 11,
                          weight: FontWeight.w600,
                          color: tokens.inkPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: results.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text(
                        '没有符合条件的路线，试试调整筛选或搜索词。',
                        style: AppTextStyles.sans(
                          size: 11,
                          color: tokens.inkMuted,
                        ),
                      ),
                    )
                  : ListView.separated(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: results.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const AppSeparator(),
                      itemBuilder: (BuildContext context, int index) {
                        final Route route = results[index];
                        return _RouteResultRow(
                          key: Key('route-row-${route.id}'),
                          route: route,
                          tokens: tokens,
                          onTap: () => controller.selectRoute(route),
                        );
                      },
                    ),
            ),
          ],
        ),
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
    return Semantics(
      button: true,
      label: '${route.name}，${route.region}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 64,
          child: Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 44,
                  height: 44,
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      route.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.editorial(
                        size: 13,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${route.region} · ${route.distanceKm.toStringAsFixed(1)} km'
                      ' · ${'★' * route.difficulty}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.mono(
                        size: 10,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 16, color: tokens.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
