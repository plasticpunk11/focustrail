import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/navigation/app_tab.dart';
import '../../../core/navigation/app_tab_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/route_access.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/map/map_session.dart';
import '../../../shared/map/trail_map.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../../../shared/overlay/overlay_presentation.dart';
import '../controller/explore_controller.dart';
import '../globe/explore_map_shell.dart';
import 'widgets/explore_filter_sheet.dart';
import 'widgets/explore_search_panel.dart';
import 'widgets/route_bubble.dart';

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
                    child: _buildMap(
                      catalog: catalog,
                      state: state,
                      controller: controller,
                      filtered: filtered,
                      completedIds: completedIds,
                      settings: settings,
                      safeBottom: safeBottom,
                      mapActive: mapActive,
                    ),
                  ),
                ),

                Positioned(
                  top: 8,
                  left: 16,
                  right: 16,
                  child: _SearchCapsule(
                    tokens: tokens,
                    query: state.searchQuery,
                    filterCount: state.activeFilterCount,
                    onOpen: controller.openSearch,
                    onFilter: () => ExploreFilterSheet.show(context),
                  ),
                ),

                if (selectedRoute != null)
                  _buildBubble(
                    tokens: tokens,
                    route: selectedRoute,
                    anchor:
                        _bubbleAnchor ??
                        Offset(
                          constraints.maxWidth / 2,
                          constraints.maxHeight - 210,
                        ),
                    size: constraints.biggest,
                  ),

                if (state.searchOpen)
                  const Positioned.fill(
                    child: _ExploreSearchEntrance(child: ExploreSearchPanel()),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// A5：`explore_cinematic_v1` 打开时走 `ExploreMapShell`（平面常驻 + 地球淡入），
  /// 关闭时保持原 `TrailMap` 行为，便于回退与 2D 主线回归验证。
  Widget _buildMap({
    required TrailCatalog catalog,
    required ExploreState state,
    required ExploreController controller,
    required List<Route> filtered,
    required Set<String> completedIds,
    required UserSettings settings,
    required double safeBottom,
    required bool mapActive,
  }) {
    final MapFocusTarget? focusTarget = state.focusTarget == null
        ? null
        : MapFocusTarget(
            lat: state.focusTarget!.lat,
            lng: state.focusTarget!.lng,
            zoom: state.focusTarget!.zoom,
            nonce: state.focusTarget!.nonce,
          );
    final MapFocusBounds? focusBounds = state.focusBounds == null
        ? null
        : MapFocusBounds(
            bounds: state.focusBounds!.bounds,
            maxZoom: state.focusBounds!.maxZoom,
            nonce: state.focusBounds!.nonce,
          );
    void onSelectRoute(String routeId) {
      final Route? route = catalog.routeById(routeId);
      if (route != null) controller.selectRoute(route);
    }

    // Pin 卡单击只选中（不飞行）；再次点气泡/路线标签才飞往。
    void onSelectPin(String routeId) {
      final Route? route = catalog.routeById(routeId);
      if (route != null) controller.selectRouteOnly(route);
    }

    final EdgeInsets controlsInsets = EdgeInsets.only(
      right: 16,
      bottom: safeBottom + 84,
    );
    if (!kExploreCinematicV1) {
      return TrailMap(
        mode: TrailMapMode.explore,
        theme: settings.theme,
        routes: filtered,
        landmarks: catalog.landmarks,
        shortPlaceLabels: catalog.routeShortPlaceLabels,
        completedRouteIds: completedIds,
        selectedRouteId: state.selectedRouteId,
        focusTarget: focusTarget,
        focusBounds: focusBounds,
        onSelectRoute: onSelectRoute,
        onVisibleRoutesChange: controller.setVisibleRouteIds,
        onSelectedRouteAnchor: _handleAnchor,
        onMapBackgroundTap: controller.clearSelection,
        compactControls: true,
        showZoomControls: false,
        controlsHidden: state.chromeHidden,
        onResetGlobal: controller.resetToGlobal,
        controlsInsets: controlsInsets,
        attributionBottomInset: safeBottom + 84,
        active: mapActive,
      );
    }
    return ExploreMapShell(
      theme: settings.theme,
      routes: filtered,
      landmarks: catalog.landmarks,
      shortPlaceLabels: catalog.routeShortPlaceLabels,
      completedRouteIds: completedIds,
      selectedRouteId: state.selectedRouteId,
      focusTarget: focusTarget,
      focusBounds: focusBounds,
      onSelectRoute: onSelectRoute,
      onSelectPin: onSelectPin,
      onVisibleRoutesChange: controller.setVisibleRouteIds,
      onSelectedRouteAnchor: _handleAnchor,
      onMapBackgroundTap: controller.clearSelection,
      controlsHidden: state.chromeHidden,
      onResetGlobal: controller.resetToGlobal,
      controlsInsets: controlsInsets,
      attributionBottomInset: safeBottom + 84,
      active: mapActive,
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

  Widget _buildBubble({
    required DesignTokens tokens,
    required Route route,
    required Offset anchor,
    required Size size,
  }) {
    const double width = 236;
    const double bubbleHeight = 58;
    const double gap = 16;
    if (anchor.dx < -24 ||
        anchor.dy < -24 ||
        anchor.dx > size.width + 24 ||
        anchor.dy > size.height + 24) {
      return const SizedBox.shrink();
    }
    final double maxLeft = (size.width - width - 16)
        .clamp(16.0, double.infinity)
        .toDouble();
    final double left = (anchor.dx - width / 2).clamp(16.0, maxLeft).toDouble();
    final bool below = anchor.dy - bubbleHeight - gap < 64;
    final double rawTop = below
        ? anchor.dy + 18
        : anchor.dy - bubbleHeight - gap;
    final double maxTop = (size.height - bubbleHeight - 96)
        .clamp(64.0, double.infinity)
        .toDouble();
    final double top = rawTop.clamp(64.0, maxTop).toDouble();
    return Positioned(
      left: left,
      top: top,
      width: width,
      child: RouteBubble(
        route: route,
        tailAbove: below,
        onTap: () => _openDetail(route),
      ),
    );
  }

  void _openDetail(Route route) {
    ref
        .read(overlayControllerProvider.notifier)
        .open(RouteDetailOverlay(routeId: route.id));
  }
}

/// 唯一的常驻浮层：搜索胶囊（右端为筛选入口）。
class _SearchCapsule extends StatelessWidget {
  const _SearchCapsule({
    required this.tokens,
    required this.query,
    required this.filterCount,
    required this.onOpen,
    required this.onFilter,
  });

  final DesignTokens tokens;
  final String query;
  final int filterCount;
  final VoidCallback onOpen;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(999);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          height: 44,
          padding: const EdgeInsets.only(left: 14, right: 6),
          decoration: BoxDecoration(
            color: tokens.bgSurface.withValues(alpha: 0.9),
            borderRadius: radius,
            border: Border.all(color: tokens.hairline),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.12),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  button: true,
                  label: AppLocalizations.of(context).exploreSearchHint,
                  child: GestureDetector(
                    key: const Key('explore-search-capsule'),
                    behavior: HitTestBehavior.opaque,
                    onTap: onOpen,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          LucideIcons.search,
                          size: 16,
                          color: tokens.inkMuted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            query.isEmpty
                                ? AppLocalizations.of(context).exploreSearchHint
                                : query,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sans(
                              size: 12,
                              color: query.isEmpty
                                  ? tokens.inkMuted
                                  : tokens.inkPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: AppLocalizations.of(context).exploreFilter,
                child: GestureDetector(
                  key: const Key('explore-filter-capsule'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onFilter,
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Icon(
                          LucideIcons.slidersHorizontal,
                          size: 15,
                          color: tokens.inkPrimary,
                        ),
                        if (filterCount > 0)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: tokens.inkPrimary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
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

/// 搜索面板入场：从顶部 −8dp 滑下 + 淡入 180ms；减弱动效只做 100ms 淡入。
class _ExploreSearchEntrance extends StatefulWidget {
  const _ExploreSearchEntrance({required this.child});

  final Widget child;

  @override
  State<_ExploreSearchEntrance> createState() => _ExploreSearchEntranceState();
}

class _ExploreSearchEntranceState extends State<_ExploreSearchEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!_started) {
      _started = true;
      _controller.duration = _reduceMotion
          ? MotionTokens.viewOut
          : MotionTokens.searchPanelIn;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double value = _controller.value.clamp(0.0, 1.0);
        Widget content = Opacity(opacity: value, child: child);
        if (!_reduceMotion) {
          final double eased = MotionTokens.easeOutStrong.transform(value);
          content = Transform.translate(
            offset: Offset(0, -8 * (1 - eased)),
            child: content,
          );
        }
        return content;
      },
    );
  }
}
