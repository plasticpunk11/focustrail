import 'dart:async';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/navigation/app_tab_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/roam_place.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/route_access.dart';
import '../../../domain/support/roam_policy.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n/roam_place_copy.dart';
import '../../../shared/map/map_session.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../../../shared/overlay/overlay_presentation.dart';
import '../controller/explore_controller.dart';
import 'widgets/explore_bubble_overlay.dart';
import 'widgets/explore_filter_sheet.dart';
import 'widgets/explore_map_section.dart';
import 'widgets/explore_search_capsule.dart';
import 'widgets/explore_search_entrance.dart';
import 'widgets/explore_search_panel.dart';
import 'widgets/explore_world_now_card.dart';
import 'widgets/roam_place_sheet.dart';

/// 探索 Tab（Map-First）：
///
/// - 首屏只有一张地图 + 一个搜索胶囊；
/// - 筛选 / 区域灵感 / 路线列表收进搜索面板；
/// - 点标记用内联气泡，底部不再常驻卡片；
/// - 拖动地图时底栏与地图控件让位（`chromeHidden`）。
class ExploreView extends ConsumerStatefulWidget {
  const ExploreView({super.key});

  @override
  ConsumerState<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends ConsumerState<ExploreView> {
  Timer? _chromeTimer;
  Offset? _dragStart;
  Offset? _bubbleAnchor;

  @override
  void initState() {
    super.initState();
    unawaited(MapSession.instance.preWarm());
  }

  @override
  void dispose() {
    _chromeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AsyncValue<TrailCatalog> catalogState = ref.watch(catalogProvider);
    final TrailCatalog? catalog = catalogState.valueOrNull;
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final ExploreState state = ref.watch(exploreControllerProvider);
    final ExploreController controller = ref.read(
      exploreControllerProvider.notifier,
    );
    // 切换选中路线后，旧气泡锚点立刻失效，否则新气泡会先出现在旧标记位置
    // 直到地图下一次投影回报（A3-explore-03）。
    ref.listen(
      exploreControllerProvider.select(
        (ExploreState state) => state.selectedRouteId,
      ),
      (_, _) => _bubbleAnchor = null,
    );
    // 呈现态：退场帧还在舞台上时仍视为「有覆盖层」，地图不抢交互。
    final bool overlayEmpty = OverlayPresentationScope.isEmptyOf(context);
    final bool tabActive = AppTabScope.of(context) == AppTab.explore.index;
    final bool mapActive = mapInteractionAllowed(
      tabActive: tabActive,
      overlayEmpty: overlayEmpty,
    );

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: SafeArea(
          bottom: false,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppSpinner(size: 22, color: tokens.inkMuted),
                const SizedBox(height: 12),
                Text(
                  AppLocalizations.of(context).exploreLoadingRoutes,
                  style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final RouteSearchIndex? searchIndex = ref
        .watch(routeSearchIndexProvider)
        .valueOrNull;
    final List<Route> filtered = filterRoutes(
      catalog.routes,
      state,
      searchIndex: searchIndex,
    );
    final Set<String> completedIds = RouteAccess.completedRouteIds(treks);
    final Route? selectedRoute = state.selectedRouteId == null
        ? null
        : catalog.routeById(state.selectedRouteId!);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<RoamPlace> roamPlaces =
        kRoamModeEnabled && state.roamHighlightVisible
        ? (ref.watch(roamPlacesProvider).valueOrNull ?? const <RoamPlace>[])
        : const <RoamPlace>[];
    final Map<String, String> roamPlaceLabels = <String, String>{
      for (final RoamPlace place in roamPlaces)
        place.id: roamPlaceCopy(l10n, place).name,
    };
    final double safeBottom = MediaQuery.paddingOf(context).bottom;

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return Stack(
              children: <Widget>[
                Positioned.fill(
                  child: Listener(
                    onPointerDown: _onPointerDown,
                    onPointerMove: (PointerMoveEvent event) =>
                        _onPointerMove(controller, event),
                    onPointerUp: _onPointerEnd,
                    onPointerCancel: _onPointerEnd,
                    child: ExploreMapSection(
                      catalog: catalog,
                      state: state,
                      controller: controller,
                      filtered: filtered,
                      completedIds: completedIds,
                      settings: settings,
                      safeBottom: safeBottom,
                      mapActive: mapActive,
                      onSelectedRouteAnchor: _handleAnchor,
                      roamPlaces: roamPlaces,
                      roamPlaceLabels: roamPlaceLabels,
                      onSelectRoamPlace: _openRoamPlace,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 16,
                  right: 16,
                  child: ExploreSearchCapsule(
                    tokens: tokens,
                    query: state.searchQuery,
                    filterCount: state.activeFilterCount,
                    onOpen: controller.openSearch,
                    onFilter: () => ExploreFilterSheet.show(context),
                  ),
                ),
                if (!state.chromeHidden)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: safeBottom + 84,
                    child: ExploreWorldNowCard(
                      catalog: catalog,
                      clock: ref.read(clockProvider),
                    ),
                  ),
                if (selectedRoute != null)
                  ExploreBubbleOverlay(
                    route: selectedRoute,
                    anchor:
                        _bubbleAnchor ??
                        Offset(
                          constraints.maxWidth / 2,
                          constraints.maxHeight - 210,
                        ),
                    size: constraints.biggest,
                    onOpenDetail: () => _openDetail(selectedRoute),
                  ),
                if (state.searchOpen)
                  const Positioned.fill(
                    child: ExploreSearchEntrance(child: ExploreSearchPanel()),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _onPointerDown(PointerDownEvent event) {
    _dragStart = event.localPosition;
  }

  void _onPointerMove(ExploreController controller, PointerMoveEvent event) {
    final Offset? start = _dragStart;
    if (start == null) return;
    if ((event.localPosition - start).distance < 6) return;
    _dragStart = null;
    _chromeTimer?.cancel();
    controller.setChromeHidden(true);
    _chromeTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) {
        ref.read(exploreControllerProvider.notifier).setChromeHidden(false);
      }
    });
  }

  void _onPointerEnd(PointerEvent event) {
    _dragStart = null;
  }

  void _handleAnchor(Offset? anchor) {
    if (!mounted || _bubbleAnchor == anchor) return;
    setState(() => _bubbleAnchor = anchor);
  }

  void _openDetail(Route route) {
    ref
        .read(overlayControllerProvider.notifier)
        .open(RouteDetailOverlay(routeId: route.id));
  }

  void _openRoamPlace(String placeId) {
    final List<RoamPlace> places =
        ref.read(roamPlacesProvider).valueOrNull ?? const <RoamPlace>[];
    RoamPlace? place;
    for (final RoamPlace item in places) {
      if (item.id == placeId) {
        place = item;
        break;
      }
    }
    if (place == null) return;
    ref.read(exploreControllerProvider.notifier).selectRoamPlace(place);
    RoamPlaceSheet.show(context, place: place);
  }
}
