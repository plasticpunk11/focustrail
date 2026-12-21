import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart' hide Route;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/theme/motion_tokens.dart';
import '../../core/theme/text_styles.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/landmark.dart';
import '../../domain/models/map_region.dart';
import '../../domain/models/milestone.dart';
import '../../domain/models/party.dart';
import '../../domain/models/route.dart';
import '../../domain/services/track_geometry.dart';
import '../../l10n/generated/app_localizations.dart';
import '../party/party_avatar.dart';
import 'debug_camera_panel.dart';
import 'focus_extras.dart';
import 'map_runtime.dart';
import 'map_session.dart';
import 'style_registry.dart';
import 'trail_layers.dart';
import 'viewport_route_filter.dart';

part 'trail_map_layers.dart';
part 'trail_map_camera.dart';
part 'trail_map_labels.dart';
part 'trail_map_markers.dart';
part 'trail_map_overlays.dart';
part 'trail_map_offline.dart';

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
  });

  final TrailMapMode mode;

  final AppThemeMode theme;
  final List<Route> routes;
  final Route? route;
  final List<TrailLandmark> landmarks;
  final Map<String, String> shortPlaceLabels;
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

  bool _followInFlight = false;
  bool _followPending = false;
  bool _focusExtrasLogged = false;
  CumulativeTrack? _track;

  /// 同库 part/extension 装配代码用的 setState 包装（setState 是
  /// @protected 成员，extension 不能直接调用）。
  void updateState(VoidCallback fn) => setState(fn);

  bool get _isFocus => widget.mode == TrailMapMode.focus;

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
      _focusZoom = FocusCamera.zoomForRoute(widget.route!);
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
    if (oldWidget.theme != widget.theme ||
        oldWidget.mode != widget.mode ||
        oldWidget.animationQuality != widget.animationQuality) {
      _resetMapRuntime();
    }
    if (oldWidget.animationQuality != widget.animationQuality) {
      if (widget.active && _highQuality && mapRuntimeSupported) {
        _pulse.repeat();
      } else {
        _pulse.stop();
      }
    }
    if (oldWidget.route != widget.route) {
      _track = _buildTrack(widget.route);
      if (widget.route != null) {
        _focusZoom = FocusCamera.zoomForRoute(widget.route!);
      }
    }
    final bool layersDirty =
        oldWidget.route != widget.route ||
        oldWidget.routes != widget.routes ||
        oldWidget.walkedMeters != widget.walkedMeters ||
        oldWidget.selectedRouteId != widget.selectedRouteId ||
        oldWidget.completedRouteIds != widget.completedRouteIds ||
        oldWidget.teammates != widget.teammates;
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
  }

  bool _nonceChanged<T>(T? oldValue, T? newValue, int Function(T) nonceOf) {
    if (oldValue == null || newValue == null) {
      return oldValue != newValue;
    }
    return nonceOf(oldValue) != nonceOf(newValue);
  }

  CumulativeTrack? _buildTrack(Route? route) {
    if (route == null || route.coordinates.isEmpty) return null;
    // L0：加密稀疏坐标（12 点 → 约 111 点），让路线有蜿蜒形态；
    // 里程仍按官方 distanceKm 归一化，里程碑与进度 1:1 对齐（几何形态与
    // 里程语义解耦）。插值后的点统一供底图线与已走/未走分段共用。
    final List<LatLngPoint> densified = densifyTrack(route.coordinates);
    return buildCumulativeTrack(densified, route.distanceKm);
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
    );
    final TrailPalette palette = _isFocus
        ? TrailPalette.forFocus(dark: spec.isDarkSurface)
        : TrailPalette.forSpec(spec);

    if (!widget.active) {
      return ColoredBox(color: tokens.bgElevated);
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
              minMaxZoomPreference: const MinMaxZoomPreference(2.0, 18.0),
              onMapCreated: (MapLibreMapController controller) {
                _controller = controller;
                _mapEverCreated = true;
              },
              onStyleLoadedCallback: _handleStyleLoaded,
              onCameraIdle: _handleCameraIdle,
              onCameraMove: _handleCameraMove,
              onMapClick: _handleMapClick,
            ),
            if (_isFocus)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: math.max(1, _mapSize.height * 0.38),
                child: FocusHorizonBand(dark: spec.isDarkSurface),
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
      return FocusCamera.positionFor(
        track: focusTrack,
        walkedMeters: widget.walkedMeters,
        zoom: _debugZoomOverride ?? _focusZoom,
        tiltOverride: _debugTiltOverride,
      );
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
    await _installLayers();
    await _syncLayers();
    _applyCameraRequests();
    if (_isFocus) {
      await _applyFocusCamera(jump: true);
    }
    await _refreshLabels();
    unawaited(_handleCameraIdle());
  }
}
