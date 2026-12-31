import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/landmark.dart';
import '../../../domain/models/roam_place.dart';
import '../../../domain/models/route.dart';

/// 地区筛选。
enum RegionFilter { all, china, intl }

/// 难度筛选（1-2 / 3 / 4-5）。
enum DifficultyFilter { all, easy, mid, hard }

/// 解锁方式筛选。
enum PriceFilter { all, free, paid }

/// 地图聚焦请求（转换为 `MapFocusTarget`）。
class MapFocusRequest {
  const MapFocusRequest({
    required this.lat,
    required this.lng,
    required this.zoom,
    required this.nonce,
  });

  final double lat;
  final double lng;
  final double zoom;
  final int nonce;
}

/// 区域预设跳转请求（转换为 `MapFocusBounds`）。
class MapFocusBoundsRequest {
  const MapFocusBoundsRequest({
    required this.bounds,
    required this.maxZoom,
    required this.nonce,
  });

  final GeoBounds bounds;
  final double maxZoom;
  final int nonce;
}

/// 探索页瞬态状态（对应 Web `ExploreMapView` 的 useState 集合）。
///
/// 地图优先布局：首屏只有搜索胶囊；筛选、区域预设与路线列表收进搜索面板；
/// 选中路线用内联气泡；拖动地图时底栏与地图控件让位。
class ExploreState {
  const ExploreState({
    this.searchQuery = '',
    this.regionFilter = RegionFilter.all,
    this.difficultyFilter = DifficultyFilter.all,
    this.priceFilter = PriceFilter.all,
    this.selectedRouteId,
    this.selectedRoamPlaceId,
    this.roamHighlightVisible = true,
    this.visibleRouteIds = const <String>[],
    this.searchOpen = false,
    this.activeRegionId = 'global',
    this.focusTarget,
    this.focusBounds,
    this.focusNonce = 0,
  });

  final String searchQuery;
  final RegionFilter regionFilter;
  final DifficultyFilter difficultyFilter;
  final PriceFilter priceFilter;
  final String? selectedRouteId;

  /// 选中的漫游地点 id（与 [selectedRouteId] 互斥）。
  final String? selectedRoamPlaceId;

  /// 漫游地点高亮是否可见（入口 feature flag 之外的运行期开关）。
  final bool roamHighlightVisible;

  /// 当前视野内路线（由地图 `onVisibleRoutesChange` 回写）。
  final List<String> visibleRouteIds;

  /// 搜索面板是否展开。
  final bool searchOpen;

  final String activeRegionId;
  final MapFocusRequest? focusTarget;
  final MapFocusBoundsRequest? focusBounds;
  final int focusNonce;

  int get activeFilterCount =>
      (regionFilter == RegionFilter.all ? 0 : 1) +
      (difficultyFilter == DifficultyFilter.all ? 0 : 1) +
      (priceFilter == PriceFilter.all ? 0 : 1);

  ExploreState copyWith({
    String? searchQuery,
    RegionFilter? regionFilter,
    DifficultyFilter? difficultyFilter,
    PriceFilter? priceFilter,
    String? selectedRouteId,
    bool clearSelectedRoute = false,
    String? selectedRoamPlaceId,
    bool clearSelectedRoamPlace = false,
    bool? roamHighlightVisible,
    List<String>? visibleRouteIds,
    bool? searchOpen,
    String? activeRegionId,
    MapFocusRequest? focusTarget,
    bool clearFocusTarget = false,
    MapFocusBoundsRequest? focusBounds,
    bool clearFocusBounds = false,
    int? focusNonce,
  }) => ExploreState(
    searchQuery: searchQuery ?? this.searchQuery,
    regionFilter: regionFilter ?? this.regionFilter,
    difficultyFilter: difficultyFilter ?? this.difficultyFilter,
    priceFilter: priceFilter ?? this.priceFilter,
    selectedRouteId: clearSelectedRoute
        ? null
        : (selectedRouteId ?? this.selectedRouteId),
    selectedRoamPlaceId: clearSelectedRoamPlace
        ? null
        : (selectedRoamPlaceId ?? this.selectedRoamPlaceId),
    roamHighlightVisible: roamHighlightVisible ?? this.roamHighlightVisible,
    visibleRouteIds: visibleRouteIds ?? this.visibleRouteIds,
    searchOpen: searchOpen ?? this.searchOpen,
    activeRegionId: activeRegionId ?? this.activeRegionId,
    focusTarget: clearFocusTarget ? null : (focusTarget ?? this.focusTarget),
    focusBounds: clearFocusBounds ? null : (focusBounds ?? this.focusBounds),
    focusNonce: focusNonce ?? this.focusNonce,
  );
}

/// 探索页控制器（Feature Controller，仅瞬态 UI 状态）。
class ExploreController extends Notifier<ExploreState> {
  /// 底栏与地图控件是否让位（拖动地图期间）。
  ///
  /// 1.4 / P13：独立于 [ExploreState] 的 `ValueNotifier`。`chromeHidden`
  /// 每次拖动起手/恢复都会翻转，放进 Riverpod 状态会让 `ExploreView` 整棵树
  /// 重建（含搜索胶囊、气泡、地图 section）；拆出来后只通知真正关心它的
  /// 两处控件子树（底栏、地图 `controlsHidden`）。
  final ValueNotifier<bool> chromeHidden = ValueNotifier<bool>(false);

  @override
  ExploreState build() {
    ref.onDispose(chromeHidden.dispose);
    return const ExploreState();
  }

  void setSearchQuery(String value) {
    state = state.copyWith(searchQuery: value);
  }

  void setVisibleRouteIds(List<String> ids) {
    state = state.copyWith(visibleRouteIds: ids);
  }

  void openSearch() {
    state = state.copyWith(searchOpen: true);
    chromeHidden.value = false;
  }

  void closeSearch() {
    state = state.copyWith(searchOpen: false);
  }

  void setChromeHidden(bool hidden) {
    if (chromeHidden.value == hidden) return;
    chromeHidden.value = hidden;
  }

  void setRegionFilter(RegionFilter value) {
    state = state.copyWith(regionFilter: value);
  }

  void setDifficultyFilter(DifficultyFilter value) {
    state = state.copyWith(difficultyFilter: value);
  }

  void setPriceFilter(PriceFilter value) {
    state = state.copyWith(priceFilter: value);
  }

  void resetFilters() {
    state = state.copyWith(
      regionFilter: RegionFilter.all,
      difficultyFilter: DifficultyFilter.all,
      priceFilter: PriceFilter.all,
    );
  }

  /// 选中路线：同时把地图飞到路线中点（zoom 9，保持区域上下文）。
  void selectRoute(Route route) {
    if (route.coordinates.isEmpty) {
      state = state.copyWith(
        selectedRouteId: route.id,
        clearSelectedRoamPlace: true,
        searchOpen: false,
      );
      chromeHidden.value = false;
      return;
    }
    final LatLngPoint mid = route.coordinates[route.coordinates.length ~/ 2];
    final int nonce = state.focusNonce + 1;
    state = state.copyWith(
      selectedRouteId: route.id,
      clearSelectedRoamPlace: true,
      searchOpen: false,
      focusTarget: MapFocusRequest(
        lat: mid.lat,
        lng: mid.lng,
        zoom: 9,
        nonce: nonce,
      ),
      focusNonce: nonce,
    );
    chromeHidden.value = false;
  }

  /// Pin 卡单击：只选中并显示气泡，不移动相机（参考 `selectDest` 不飞行）。
  void selectRouteOnly(Route route) {
    state = state.copyWith(
      selectedRouteId: route.id,
      clearSelectedRoamPlace: true,
      searchOpen: false,
    );
    chromeHidden.value = false;
  }

  /// 选中漫游地点：与路线选中互斥，并把地图飞到地点中心。
  void selectRoamPlace(RoamPlace place) {
    final int nonce = state.focusNonce + 1;
    state = state.copyWith(
      selectedRoamPlaceId: place.id,
      clearSelectedRoute: true,
      roamHighlightVisible: true,
      searchOpen: false,
      clearFocusBounds: true,
      focusTarget: MapFocusRequest(
        lat: place.centerLat,
        lng: place.centerLng,
        zoom: 12.5,
        nonce: nonce,
      ),
      focusNonce: nonce,
    );
    chromeHidden.value = false;
  }

  void clearRoamSelection() {
    state = state.copyWith(clearSelectedRoamPlace: true);
  }

  /// 显示/隐藏漫游地点高亮；隐藏时同时清掉漫游选中态。
  void setRoamHighlightVisible(bool visible) {
    if (state.roamHighlightVisible == visible) return;
    state = state.copyWith(
      roamHighlightVisible: visible,
      clearSelectedRoamPlace: !visible,
    );
  }

  void clearSelection() {
    state = state.copyWith(
      clearSelectedRoute: true,
      clearSelectedRoamPlace: true,
      clearFocusTarget: true,
    );
  }

  /// 全球全览（对齐 Web `onResetGlobal`）。
  void resetToGlobal() {
    state = state.copyWith(
      activeRegionId: 'global',
      clearSelectedRoute: true,
      clearSelectedRoamPlace: true,
      clearFocusTarget: true,
      clearFocusBounds: true,
    );
  }

  void jumpToPreset(MapRegionPreset preset) {
    final int nonce = state.focusNonce + 1;
    state = state.copyWith(
      activeRegionId: preset.id,
      searchOpen: false,
      clearSelectedRoute: true,
      clearSelectedRoamPlace: true,
      clearFocusTarget: true,
      focusBounds: MapFocusBoundsRequest(
        bounds: preset.bounds,
        maxZoom: (preset.maxZoom ?? 10).toDouble(),
        nonce: nonce,
      ),
      focusNonce: nonce,
    );
  }
}

final NotifierProvider<ExploreController, ExploreState>
exploreControllerProvider = NotifierProvider<ExploreController, ExploreState>(
  ExploreController.new,
);

/// 纯函数：搜索 + 地区/难度/价格筛选（对齐 Web `filteredRoutes`）。
///
/// [searchIndex] 为 P3-10 的跨语言别名索引：并入后，任一语言下按中文名、
/// 官方英文名、日文名或繁中名都能命中同一条路线。为 null 时退化为仅
/// 当前 locale 的字段匹配（供无需索引的单测使用）。
List<Route> filterRoutes(
  List<Route> routes,
  ExploreState state, {
  RouteSearchIndex? searchIndex,
}) {
  final String query = state.searchQuery.trim().toLowerCase();
  return routes
      .where((Route route) {
        if (query.isNotEmpty) {
          final String aliasHay = searchIndex == null
              ? ''
              : ' ${searchIndex.aliasesFor(route.id).join(' ')}';
          final String hay =
              ('${route.name} ${route.englishName} ${route.region} '
                      '${route.themes.join(' ')}$aliasHay')
                  .toLowerCase();
          if (!hay.contains(query)) return false;
        }
        final bool isChina = route.resolvedCountryCode == 'CN';
        if (state.regionFilter == RegionFilter.china && !isChina) {
          return false;
        }
        if (state.regionFilter == RegionFilter.intl && isChina) {
          return false;
        }
        switch (state.difficultyFilter) {
          case DifficultyFilter.easy:
            if (route.difficulty > 2) return false;
          case DifficultyFilter.mid:
            if (route.difficulty != 3) return false;
          case DifficultyFilter.hard:
            if (route.difficulty < 4) return false;
          case DifficultyFilter.all:
            break;
        }
        if (state.priceFilter == PriceFilter.free &&
            route.priceType != RoutePriceType.free) {
          return false;
        }
        if (state.priceFilter == PriceFilter.paid &&
            route.priceType == RoutePriceType.free) {
          return false;
        }
        return true;
      })
      .toList(growable: false);
}

/// 视野内筛选结果（搜索面板 / 计数使用）。
List<Route> visibleFilteredRoutes({
  required List<Route> filtered,
  required List<String> visibleRouteIds,
}) {
  final List<Route> inView = filtered
      .where((Route route) => visibleRouteIds.contains(route.id))
      .toList(growable: false);
  return inView.isNotEmpty ? inView : filtered;
}

/// 地图是否可交互（同一时刻只允许一个实例）。
bool mapInteractionAllowed({
  required bool tabActive,
  required bool overlayEmpty,
}) => tabActive && overlayEmpty;
