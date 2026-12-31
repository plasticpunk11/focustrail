import 'package:flutter/widgets.dart' hide Route;

import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/roam_place.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/user_settings.dart';
import '../../../../shared/map/trail_map.dart';
import '../../controller/explore_controller.dart';
import '../../globe/explore_map_shell.dart';

/// 探索页底图 section：统一处理相机目标映射与 2D / 地球壳切换。
class ExploreMapSection extends StatelessWidget {
  const ExploreMapSection({
    super.key,
    required this.catalog,
    required this.state,
    required this.controller,
    required this.filtered,
    required this.completedIds,
    required this.settings,
    required this.safeBottom,
    required this.mapActive,
    required this.onSelectedRouteAnchor,
    this.roamPlaces = const <RoamPlace>[],
    this.roamPlaceLabels = const <String, String>{},
    this.onSelectRoamPlace,
  });

  final TrailCatalog catalog;
  final ExploreState state;
  final ExploreController controller;
  final List<Route> filtered;
  final Set<String> completedIds;
  final UserSettings settings;
  final double safeBottom;
  final bool mapActive;
  final ValueChanged<Offset?> onSelectedRouteAnchor;

  /// 漫游地点（feature flag 关闭或未加载时为空）。
  final List<RoamPlace> roamPlaces;
  final Map<String, String> roamPlaceLabels;
  final ValueChanged<String>? onSelectRoamPlace;

  @override
  Widget build(BuildContext context) {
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
      return ValueListenableBuilder<bool>(
        valueListenable: controller.chromeHidden,
        builder: (BuildContext context, bool chromeHidden, Widget? _) =>
            TrailMap(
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
              onSelectedRouteAnchor: onSelectedRouteAnchor,
              onMapBackgroundTap: controller.clearSelection,
              compactControls: true,
              showZoomControls: false,
              controlsHidden: chromeHidden,
              onResetGlobal: controller.resetToGlobal,
              controlsInsets: controlsInsets,
              attributionBottomInset: safeBottom + 84,
              active: mapActive,
              roamPlaces: roamPlaces,
              roamPlaceLabels: roamPlaceLabels,
              selectedRoamPlaceId: state.selectedRoamPlaceId,
              onSelectRoamPlace: onSelectRoamPlace,
            ),
      );
    }
    // 1.4：`chromeHidden` 是独立 `ValueListenable`，只重建地图 section。
    return ValueListenableBuilder<bool>(
      valueListenable: controller.chromeHidden,
      builder: (BuildContext context, bool chromeHidden, Widget? _) =>
          ExploreMapShell(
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
            onSelectedRouteAnchor: onSelectedRouteAnchor,
            onMapBackgroundTap: controller.clearSelection,
            controlsHidden: chromeHidden,
            onResetGlobal: controller.resetToGlobal,
            controlsInsets: controlsInsets,
            attributionBottomInset: safeBottom + 84,
            active: mapActive,
            roamPlaces: roamPlaces,
            roamPlaceLabels: roamPlaceLabels,
            selectedRoamPlaceId: state.selectedRoamPlaceId,
            onSelectRoamPlace: onSelectRoamPlace,
          ),
    );
  }
}
