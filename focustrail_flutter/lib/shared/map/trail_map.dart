import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart' show Factory, kDebugMode, kIsWeb;
import 'package:flutter/gestures.dart' show OneSequenceGestureRecognizer;
import 'package:flutter/widgets.dart' hide Route;
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/theme/motion_tokens.dart';
import '../../core/theme/text_styles.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/landmark.dart';
import '../../domain/models/map_region.dart';
import '../../domain/models/milestone.dart';
import '../../domain/models/party.dart';
import '../../domain/models/roam_place.dart';
import '../../domain/models/route.dart';
import '../../domain/services/track_geometry.dart';
import '../../l10n/generated/app_localizations.dart';
import '../party/party_avatar.dart';
import 'debug_camera_panel.dart';
import 'focus_extras.dart';
import 'map_pin_card.dart';
import 'map_pin_layout.dart';
import 'map_runtime.dart';
import 'map_session.dart';
import 'style_registry.dart';
import 'trail_layers.dart';
import 'viewport_route_filter.dart';

part 'trail_map_camera.dart';
part 'trail_map_labels.dart';
part 'trail_map_layers.dart';
part 'trail_map_markers.dart';
part 'trail_map_offline.dart';
part 'trail_map_overlays.dart';

/// 5 种地图模式（对齐 Web `TrailMap.tsx`）。
enum TrailMapMode { explore, preview, focus, footprint, replay }

/// 外部相机跳转请求（`nonce` 变化即触发一次 flyTo）。
@immutable
class MapFocusTarget {
  const MapFocusTarget({
    required this.lat,
    required this.lng,
    required this.nonce,
    this.zoom = 12,
  });

  final double lat;
  final double lng;
  final double zoom;
  final int nonce;
}

/// 相机瞬时位姿（供 ExploreMapShell 计算地球↔平面交接）。
@immutable
class MapCameraSnapshot {
  const MapCameraSnapshot({
    required this.zoom,
    required this.lat,
    required this.lng,
  });

  final double zoom;
  final double lat;
  final double lng;
}

/// 立即跳转（不做补间）请求：地球交接回平面时先把相机放到目标位姿再淡入。
@immutable
class MapJumpTarget {
  const MapJumpTarget({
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

/// 区域预设跳转请求。
@immutable
class MapFocusBounds {
  const MapFocusBounds({
    required this.bounds,
    required this.maxZoom,
    required this.nonce,
  });

  final GeoBounds bounds;
  final double maxZoom;
  final int nonce;
}

/// 全球全览包围盒（探索 / 足迹模式初始视野）。
const GeoBounds globalTrailBounds = GeoBounds(
  south: 21.0,
  west: -10.5,
  north: 48.5,
  east: 141.0,
);

/// 统一地图组件：探索 / 预览 / 专注 / 足迹 / 回放。
///
/// - 平台运行时存在时挂载 `MapLibreMap`；
/// - 单元测试、桌面预览与样式加载失败时回退到离线示意图层（轨迹仍完整）；
/// - 轨迹三层（描边 / 未走虚线 / 已走实线）由 GeoJSON 图层绘制；
/// - 起点图钉、地标徽标、徒步者由 Flutter 覆盖层绘制（保证中文标签字形）。
class TrailMap extends StatefulWidget {
  const TrailMap({
    super.key,
    required this.mode,

    required this.theme,
    this.routes = const <Route>[],
    this.route,
    this.landmarks = const <TrailLandmark>[],
    this.shortPlaceLabels = const <String, String>{},
    this.pinLabels = const <String, String>{},
    this.pinMinZoom,
    this.walkedMeters = 0,
    this.completedRouteIds = const <String>{},
    this.selectedRouteId,
    this.focusTarget,
    this.focusBounds,
    this.onSelectRoute,
    this.onVisibleRoutesChange,

    this.onSelectedRouteAnchor,
    this.onMapBackgroundTap,
    this.showZoomControls = false,
    this.compactControls = false,
    this.controlsHidden = false,
    this.attributionBottomInset = 0,
    this.onResetGlobal,
    this.controlsInsets = const EdgeInsets.only(top: 12, right: 12),
    this.active = true,
    this.animationQuality = AnimationQuality.high,
    this.cameraFollowPaused = false,
    this.teammates = const <TrailTeammate>[],
    this.minZoom = 2.0,
    this.onCameraChanged,
    this.jumpTarget,
    this.mapGesturesEnabled = true,
    this.onMapReady,
    this.onSelectPin,
    this.roamPlaces = const <RoamPlace>[],
    this.roamPlaceLabels = const <String, String>{},
    this.selectedRoamPlaceId,
    this.onSelectRoamPlace,
    this.roamMode = false,
    this.roamZoom,
  });

  final TrailMapMode mode;

  final AppThemeMode theme;
  final List<Route> routes;
  final Route? route;
  final List<TrailLandmark> landmarks;
  final Map<String, String> shortPlaceLabels;

  /// 路线 id → 短地名（Pin 卡短名取第一段；缺省回退路线名前 4 字）。
  final Map<String, String> pinLabels;

  /// Pin 卡最早出现的 zoom（探索页 = 交接点；null 表示不画 Pin 卡）。
  final double? pinMinZoom;
  final double walkedMeters;
  final Set<String> completedRouteIds;
  final String? selectedRouteId;
  final MapFocusTarget? focusTarget;
  final MapFocusBounds? focusBounds;
  final ValueChanged<String>? onSelectRoute;
  final ValueChanged<List<String>>? onVisibleRoutesChange;

  /// 选中路线的屏幕锚点（用于探索页内联气泡跟随标记）。
  final ValueChanged<Offset?>? onSelectedRouteAnchor;

  /// 点击地图空白处（用于收起气泡 / 取消选中）。
  final VoidCallback? onMapBackgroundTap;

  final bool showZoomControls;

  /// 探索页紧凑控件：两个 40px 圆钮（图层 / 全球全览）。
  final bool compactControls;

  /// 拖动地图时让位（淡出且不可点击）。
  final bool controlsHidden;

  /// 版权按钮距底部的内边距（探索页需避开悬浮底栏）。
  final double attributionBottomInset;

  final VoidCallback? onResetGlobal;
  final EdgeInsets controlsInsets;

  /// `false` 时卸载平台视图（切 Tab / 打开全屏覆盖层），保持单实例。
  final bool active;

  /// 动画质量：`low` 时专注页回退 `soft_*` 底图，关闭 extrusion / 光晕 / 脉冲。
  final AnimationQuality animationQuality;

  /// 专注页暂停时冻结相机（不跟随前进方向）。
  final bool cameraFollowPaused;

  /// 结伴徒步模式：地图上的队友（含自己）头像；非空时以头像代替单人 hiker 点。
  final List<TrailTeammate> teammates;

  /// 最小 zoom：探索页需要缩到全球尺度以交接地球（A5），其余模式保持 2.0。
  final double minZoom;

  /// 相机位姿回调（缩放 / 拖动，用于 A5 交接判定）。
  final ValueChanged<MapCameraSnapshot>? onCameraChanged;

  /// 立即跳转请求（nonce 变化触发一次 `moveCamera`，无补间）。
  final MapJumpTarget? jumpTarget;

  /// 是否把原生手势让给上层 Flutter 图层（地球态为 false）。
  final bool mapGesturesEnabled;

  /// 样式加载完成且首帧可绘制（探索页交接就绪门槛）。
  final VoidCallback? onMapReady;

  /// Pin 卡点击（只选中、不飞行；缺省回退 [onSelectRoute]）。
  final ValueChanged<String>? onSelectPin;

  /// 漫游策展地点（仅探索模式 2D 地图渲染；3D 地球高亮为 M2b）。
  final List<RoamPlace> roamPlaces;

  /// 漫游地点 id → 本地化展示名（缺省回退 `RoamPlace.name`）。
  final Map<String, String> roamPlaceLabels;

  /// 选中的漫游地点 id（与 [selectedRouteId] 互斥，由 ExploreController 保证）。
  final String? selectedRoamPlaceId;

  /// 漫游地点标记点击（放大后的地点名标记）。
  final ValueChanged<String>? onSelectRoamPlace;

  /// 漫游专注页（配合 `mode: focus`）：跳过 Catmull-Rom 加密、只画已走轨迹 +
  /// 头像、追尾相机（tilt 50 / bearing 前进方向）、禁用旋转与倾斜手势。
  final bool roamMode;

  /// 漫游相机缩放（按地点 `radiusM` 取 14–15；null 回退 14.5）。
  final double? roamZoom;

  @override
  State<TrailMap> createState() => _TrailMapState();
}

class _TrailMapState extends State<TrailMap>
    with SingleTickerProviderStateMixin {
  static int _ownerSequence = 0;

  late final String _ownerId;
  late final AnimationController _pulse;

  MapLibreMapController? _controller;
  bool _styleLoaded = false;
  bool _styleFailed = false;
  bool _installing = false;
  bool _mapEverCreated = false;
  bool _registered = false;

  Timer? _styleTimer;
  Timer? _labelTimer;
  Timer? _visibleTimer;
  Timer? _hintTimer;
  Timer? _followTimer;

  final ValueNotifier<List<_ProjectedMarker>> _projectedNotifier =
      ValueNotifier<List<_ProjectedMarker>>(const <_ProjectedMarker>[]);
  // 当前已显示标记的规格（含经纬度），拖动时直接复用它做同步投影，避免重建。
  List<TrailMarkerSpec> _lastInViewSpecs = const <TrailMarkerSpec>[];
  // 每 mercator 单位对应的屏幕像素相对理论值（512*2^zoom）的校正系数，
  // 由原生 toScreenLocation 的真实结果标定，用来吸收 tileSize / 像素密度差异。
  double _projectionScale = 1.0;
  MapViewBounds _bounds = MapViewBounds.fromGeoBounds(globalTrailBounds);
  String? _hint;
  Size _mapSize = const Size(390, 700);
  double _zoom = 3;
  double _focusZoom = 13.8;
  double? _debugZoomOverride;
  double? _debugTiltOverride;
  int _labelGeneration = 0;
  int _appliedFocusTargetNonce = 0;
  int _appliedFocusBoundsNonce = 0;
  int _appliedJumpTargetNonce = 0;

  bool _followInFlight = false;
  bool _attributionOpen = false;
  bool _followPending = false;
  bool _focusExtrasLogged = false;
  double _roamBearing = 0;
  CumulativeTrack? _track;

  /// 同库 part/extension 装配代码用的 setState 包装（setState 是
  /// @protected 成员，extension 不能直接调用）。
  void updateState(VoidCallback fn) => setState(fn);

  bool get _isFocus => widget.mode == TrailMapMode.focus;

  bool get _isRoam => widget.roamMode;

  double get _roamZoom => widget.roamZoom ?? 14.5;

  bool get _highQuality => widget.animationQuality == AnimationQuality.high;

  @override
  void initState() {
    super.initState();
    _ownerId = 'map-${widget.mode.name}-${_ownerSequence += 1}';
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );
    if (widget.route != null) {
      _focusZoom = widget.roamMode
          ? _roamZoom
          : FocusCamera.zoomForRoute(widget.route!);
    }
    // 仅平台运行时持续脉冲；测试与离线示意图保持静止，避免 pumpAndSettle 无法收敛。
    if (mapRuntimeSupported && widget.active && _highQuality) {
      _pulse.repeat();
    }
    _track = _buildTrack(widget.route);
    _maybeRegister();
    _startStyleTimer();
  }

  @override
  void didUpdateWidget(TrailMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      if (widget.active) {
        _maybeRegister();
        _startStyleTimer();
        if (_highQuality && mapRuntimeSupported) _pulse.repeat();
      } else {
        _unregister();
        _styleTimer?.cancel();
        _followTimer?.cancel();
        _controller = null;
        _styleLoaded = false;
        _applyProjected(const <_ProjectedMarker>[]);
        _pulse.stop();
      }
    }
    // 只有解析出的底图变体真变化才重建运行时。App 主题切换在 Storybook 下
    // 不改变变体，若按 `theme` 重置会清空 controller 且 key 不变导致
    // `onMapCreated` 不再触发（9s 后误判样式失败）。
    if (_resolvedVariant(oldWidget) != _resolvedVariant(widget)) {
      _resetMapRuntime();
    }
    if (oldWidget.animationQuality != widget.animationQuality) {
      if (widget.active && _highQuality && mapRuntimeSupported) {
        _pulse.repeat();
      } else {
        _pulse.stop();
      }
    }
    if (oldWidget.route != widget.route ||
        oldWidget.roamMode != widget.roamMode) {
      _track = _buildTrack(widget.route);
      if (widget.route != null) {
        _focusZoom = widget.roamMode
            ? _roamZoom
            : FocusCamera.zoomForRoute(widget.route!);
      }
    } else if (oldWidget.roamZoom != widget.roamZoom && widget.roamMode) {
      _focusZoom = _roamZoom;
    }
    final bool layersDirty =
        oldWidget.route != widget.route ||
        oldWidget.routes != widget.routes ||
        oldWidget.walkedMeters != widget.walkedMeters ||
        oldWidget.selectedRouteId != widget.selectedRouteId ||
        oldWidget.completedRouteIds != widget.completedRouteIds ||
        oldWidget.teammates != widget.teammates ||
        oldWidget.roamPlaces != widget.roamPlaces ||
        oldWidget.roamPlaceLabels != widget.roamPlaceLabels ||
        oldWidget.selectedRoamPlaceId != widget.selectedRoamPlaceId ||
        oldWidget.roamMode != widget.roamMode;
    if (layersDirty) {
      unawaited(_syncLayers());
      _scheduleLabelRefresh();
    }
    if (_isFocus && oldWidget.walkedMeters != widget.walkedMeters) {
      _scheduleFollow();
    }
    if (_isFocus &&
        oldWidget.cameraFollowPaused &&
        !widget.cameraFollowPaused) {
      _scheduleFollow();
    }
    if (_nonceChanged(
      oldWidget.focusTarget,
      widget.focusTarget,
      (MapFocusTarget value) => value.nonce,
    )) {
      _applyCameraRequests();
    }
    if (_nonceChanged(
      oldWidget.focusBounds,
      widget.focusBounds,
      (MapFocusBounds value) => value.nonce,
    )) {
      _applyCameraRequests();
    }
    if (_nonceChanged(
      oldWidget.jumpTarget,
      widget.jumpTarget,
      (MapJumpTarget value) => value.nonce,
    )) {
      _applyJumpTarget();
    }
  }

  bool _nonceChanged<T>(T? oldValue, T? newValue, int Function(T) nonceOf) {
    if (oldValue == null || newValue == null) {
      return oldValue != newValue;
    }
    return nonceOf(oldValue) != nonceOf(newValue);
  }

  /// 某份 widget 配置解析出的底图变体（用于判断是否需要重建平台视图）。
  String _resolvedVariant(TrailMap config) {
    return MapStyleRegistry.resolve(
      theme: config.theme,
      focusMode:
          config.mode == TrailMapMode.focus &&
          !focusUsesFlatBasemap(config.animationQuality),
      locale: Localizations.maybeLocaleOf(context),
    ).variant;
  }

  CumulativeTrack? _buildTrack(Route? route) {
    if (route == null || route.coordinates.isEmpty) return null;
    // 漫游：跳过 Catmull-Rom 加密，直接用 OSM way 原始几何（避免街角被抹圆/切建筑）。
    if (widget.roamMode) return buildRoamTrack(route);
    // 真实轨迹已足够密（maxSegment ≤ 60m 或 点数 ≥ 里程×15）时直接用原始坐标，
    // 不再加密，避免回头弯被抹圆/过冲；仅遗留稀疏示意线才做 Catmull-Rom。
    final List<LatLngPoint> trackPoints =
        isDenseTrack(route.coordinates, route.distanceKm)
        ? route.coordinates
        : densifyTrack(route.coordinates);
    return buildCumulativeTrack(trackPoints, route.distanceKm);
  }

  @override
  void dispose() {
    _styleTimer?.cancel();
    _labelTimer?.cancel();
    _visibleTimer?.cancel();
    _hintTimer?.cancel();
    _followTimer?.cancel();
    _pulse.dispose();
    _projectedNotifier.dispose();
    _unregister();
    super.dispose();
  }

  void _maybeRegister() {
    if (!widget.active || !mapRuntimeSupported || _registered) return;
    MapSession.instance.didMount(_ownerId);
    _registered = true;
  }

  void _unregister() {
    if (!_registered) return;
    MapSession.instance.didUnmount(_ownerId);
    _registered = false;
  }

  void _startStyleTimer() {
    if (!mapRuntimeSupported || !widget.active) return;
    _styleTimer?.cancel();
    _styleTimer = Timer(const Duration(seconds: 9), () {
      if (!mounted || _styleLoaded) return;
      setState(() => _styleFailed = true);
    });
  }

  void _resetMapRuntime() {
    _styleTimer?.cancel();
    _followTimer?.cancel();
    _controller = null;
    _styleLoaded = false;
    _styleFailed = false;
    _focusExtrasLogged = false;
    _followInFlight = false;
    _followPending = false;
    _applyProjected(const <_ProjectedMarker>[]);
    _startStyleTimer();
    if (mounted) setState(() {});
  }

  void _applyJumpTarget() {
    final MapLibreMapController? controller = _controller;
    final MapJumpTarget? target = widget.jumpTarget;
    if (controller == null || target == null || !_styleLoaded) return;
    if (target.nonce == _appliedJumpTargetNonce) return;
    _appliedJumpTargetNonce = target.nonce;
    unawaited(
      controller
          .moveCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: LatLng(target.lat, target.lng),
                zoom: target.zoom,
              ),
            ),
          )
          .catchError((Object error) {
            // i18n-ignore: 调试日志
            debugPrint('[trail-map] 交接相机跳转失败: $error');
            return null;
          }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    // 地图可能被独立挂载（测试/预览）而缺少 Localizations 祖先，回退中文。
    final AppLocalizations l10n =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        lookupAppLocalizations(const Locale('zh'));
    final bool focusSoft =
        _isFocus && focusUsesFlatBasemap(widget.animationQuality);
    final MapStyleSpec spec = MapStyleRegistry.resolve(
      theme: widget.theme,
      focusMode: _isFocus && !focusSoft,
      locale: Localizations.maybeLocaleOf(context),
    );
    final TrailPalette palette = _isFocus
        ? TrailPalette.forFocus(dark: spec.isDarkSurface)
        : TrailPalette.forSpec(spec);

    if (!widget.active) {
      // 占位色用底图陆地色：切 Tab / 深色主题时不会闪一块深色。
      return ColoredBox(color: palette.basemap);
    }

    if (!mapRuntimeSupported) {
      return _buildOfflineFallback(palette, tokens, l10n);
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        _mapSize = Size(
          math.max(1, constraints.maxWidth),
          math.max(1, constraints.maxHeight),
        );
        // 探索/预览/足迹是纯顶视地图：禁用旋转与倾斜，避免回 3D 时
        // 丢失 bearing/pitch（对齐参考 maxPitch:0 / dragRotate:false）。
        // 专注页依赖 tilt 做伪 3D，保持现状。
        final bool lockViewAngle =
            widget.roamMode ||
            switch (widget.mode) {
              TrailMapMode.explore ||
              TrailMapMode.preview ||
              TrailMapMode.footprint => true,
              TrailMapMode.focus || TrailMapMode.replay => false,
            };
        return Stack(
          children: <Widget>[
            MapLibreMap(
              key: ValueKey<String>('map-$_ownerId-${spec.variant}'),
              styleString: spec.styleString,
              initialCameraPosition: _initialCamera(),
              compassEnabled: false,
              logoEnabled: false,
              trackCameraPosition: true,
              attributionButtonPosition: widget.mode == TrailMapMode.explore
                  ? AttributionButtonPosition.bottomLeft
                  : widget.mode == TrailMapMode.preview
                  ? AttributionButtonPosition.bottomRight
                  : null,
              attributionButtonMargins: widget.mode == TrailMapMode.explore
                  ? math.Point<int>(12, widget.attributionBottomInset.round())
                  : widget.mode == TrailMapMode.preview
                  ? const math.Point<int>(10, 10)
                  : null,
              minMaxZoomPreference: MinMaxZoomPreference(widget.minZoom, 18.0),
              rotateGesturesEnabled: !lockViewAngle,
              tiltGesturesEnabled: !lockViewAngle,
              gestureRecognizers: widget.mapGesturesEnabled
                  ? null
                  : const <Factory<OneSequenceGestureRecognizer>>{},
              onMapCreated: (MapLibreMapController controller) {
                _controller = controller;
                _mapEverCreated = true;
              },
              onStyleLoadedCallback: _handleStyleLoaded,
              onCameraIdle: _handleCameraIdle,
              onCameraMove: _handleCameraMove,
              onMapClick: _handleMapClick,
            ),
            Positioned.fill(
              child: ValueListenableBuilder<List<_ProjectedMarker>>(
                valueListenable: _projectedNotifier,
                builder:
                    (
                      BuildContext context,
                      List<_ProjectedMarker> projected,
                      Widget? child,
                    ) {
                      if (projected.isEmpty) return const SizedBox.shrink();
                      return Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          for (final _ProjectedMarker marker in projected)
                            _buildMarker(marker, palette, tokens, l10n),
                        ],
                      );
                    },
              ),
            ),
            if (_styleFailed)
              Positioned(
                left: 10,
                bottom: 10,
                child: _Chip(label: l10n.mapOfflineMode, tokens: tokens),
              ),
            if (_hint != null)
              Positioned(
                left: 12,
                bottom: 12,
                child: _Chip(label: _hint!, tokens: tokens),
              ),
            _buildToolbar(tokens),
            if (kIsWeb &&
                (widget.mode == TrailMapMode.explore ||
                    widget.mode == TrailMapMode.preview))
              Positioned(
                left: 12,
                bottom: widget.mode == TrailMapMode.explore
                    ? math.max(8.0, widget.attributionBottomInset)
                    : 10,
                child: _AttributionBadge(
                  surface: MapSurfaceTokens.forSpec(spec),
                  text: spec.attribution,
                  open: _attributionOpen,
                  onToggle: () =>
                      setState(() => _attributionOpen = !_attributionOpen),
                ),
              ),
            if (_isFocus && kDebugMode)
              Positioned(
                top: 72,
                right: 12,
                child: DebugCameraPanel(
                  zoom: _debugZoomOverride ?? _focusZoom,
                  tilt: _debugTiltOverride ?? FocusCamera.tilt,
                  minZoom: 10,
                  maxZoom: 16,
                  onZoomChanged: (double value) {
                    setState(() => _debugZoomOverride = value);
                    unawaited(_applyFocusCamera(jump: true));
                  },
                  onTiltChanged: (double value) {
                    setState(() => _debugTiltOverride = value);
                    unawaited(_applyFocusCamera(jump: true));
                  },
                  onReset: () {
                    setState(() {
                      _debugZoomOverride = null;
                      _debugTiltOverride = null;
                    });
                    unawaited(_applyFocusCamera(jump: true));
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  CameraPosition _initialCamera() {
    final CameraPosition? remembered = _mapEverCreated
        ? MapSession.instance.cameraFor(_ownerId)
        : null;
    if (remembered != null) return remembered;

    final CumulativeTrack? focusTrack = _isFocus ? _track : null;
    if (focusTrack != null) {
      // B4：初始与跟随都用顶视（center 锁位置），与探索页视角一致。
      return _focusCameraPosition(focusTrack);
    }

    final ({GeoBounds bounds, double padding, double maxZoom}) fit =
        switch (widget.mode) {
          TrailMapMode.explore => (
            bounds: _allRoutesBounds(),
            padding: 28.0,
            maxZoom: 4.0,
          ),
          TrailMapMode.footprint => (
            bounds: _allRoutesBounds(),
            padding: 16.0,
            maxZoom: 3.0,
          ),
          TrailMapMode.preview => (
            bounds: _routeBounds(widget.route),
            padding: 36.0,
            maxZoom: 13.0,
          ),
          TrailMapMode.focus => (
            bounds: _routeBounds(widget.route),
            padding: 36.0,
            maxZoom: 14.0,
          ),
          TrailMapMode.replay => (
            bounds: _routeBounds(widget.route),
            padding: 36.0,
            maxZoom: 13.0,
          ),
        };
    final FitCamera camera = fitBoundsCamera(
      bounds: fit.bounds,
      width: _mapSize.width,
      height: _mapSize.height,
      padding: fit.padding,
      maxZoom: fit.maxZoom,
    );
    _zoom = camera.zoom;
    return CameraPosition(
      target: LatLng(camera.lat, camera.lng),
      zoom: camera.zoom,
      tilt: 0,
      bearing: 0,
    );
  }

  GeoBounds _allRoutesBounds() {
    final List<LatLngPoint> points = <LatLngPoint>[
      for (final Route r in widget.routes) ...r.coordinates,
    ];
    if (points.isEmpty) return globalTrailBounds;
    final MapViewBounds b = MapViewBounds.fromPoints(points);
    return GeoBounds(
      south: b.south,
      west: b.west,
      north: b.north,
      east: b.east,
    );
  }

  GeoBounds _routeBounds(Route? route) {
    if (route == null || route.coordinates.isEmpty) {
      return globalTrailBounds;
    }
    final MapViewBounds bounds = MapViewBounds.fromPoints(route.coordinates);
    return GeoBounds(
      south: bounds.south,
      west: bounds.west,
      north: bounds.north,
      east: bounds.east,
    );
  }

  Future<void> _handleStyleLoaded() async {
    if (!mounted) return;
    _styleTimer?.cancel();
    setState(() {
      _styleLoaded = true;
      _styleFailed = false;
    });
    widget.onMapReady?.call();
    await _installLayers();
    await _syncLayers();
    _applyCameraRequests();
    _applyJumpTarget();
    if (_isFocus) {
      await _applyFocusCamera(jump: true);
    }
    await _refreshLabels();
    unawaited(_handleCameraIdle());
  }
}
