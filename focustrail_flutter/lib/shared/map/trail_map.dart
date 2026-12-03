import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart' hide Route;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/theme/text_styles.dart';
import '../../core/utils/geo.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/landmark.dart';
import '../../domain/models/milestone.dart';
import '../../domain/models/party.dart';
import '../../domain/models/route.dart';
import '../party/party_avatar.dart';
import 'focus_extras.dart';
import 'map_runtime.dart';
import 'map_session.dart';
import 'style_registry.dart';
import 'trail_layers.dart';
import 'viewport_route_filter.dart';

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
    required this.mapStyle,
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
    this.onChangeMapStyle,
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
  final MapStyle mapStyle;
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
  final ValueChanged<MapStyle>? onChangeMapStyle;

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

  List<_ProjectedMarker> _projected = const <_ProjectedMarker>[];
  MapViewBounds _bounds = MapViewBounds.fromGeoBounds(globalTrailBounds);
  String? _hint;
  Size _mapSize = const Size(390, 700);
  double _zoom = 3;
  double _focusZoom = 13.8;
  int _labelGeneration = 0;
  int _appliedFocusTargetNonce = 0;
  int _appliedFocusBoundsNonce = 0;
  bool _showLayerMenu = false;
  bool _followInFlight = false;
  bool _followPending = false;
  bool _focusExtrasLogged = false;
  CumulativeTrack? _track;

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
        _projected = const <_ProjectedMarker>[];
        _pulse.stop();
      }
    }
    if (oldWidget.mapStyle != widget.mapStyle ||
        oldWidget.theme != widget.theme ||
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
    return buildCumulativeTrack(route.coordinates, route.distanceKm);
  }

  @override
  void dispose() {
    _styleTimer?.cancel();
    _labelTimer?.cancel();
    _visibleTimer?.cancel();
    _hintTimer?.cancel();
    _followTimer?.cancel();
    _pulse.dispose();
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
    _projected = const <_ProjectedMarker>[];
    _startStyleTimer();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final bool focusSoft =
        _isFocus && focusUsesFlatBasemap(widget.animationQuality);
    final MapStyleSpec spec = MapStyleRegistry.resolve(
      mapStyle: widget.mapStyle,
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
      return Stack(
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: _OfflineTrailMapPainter(
                mode: widget.mode,
                routes: widget.routes,
                route: widget.route,
                walkedMeters: widget.walkedMeters,
                completedRouteIds: widget.completedRouteIds,
                selectedRouteId: widget.selectedRouteId,
                teammates: widget.teammates,
                palette: palette,
                background: palette.surface,
                grid: palette.labelBorder,
              ),
            ),
          ),
          Positioned(
            left: 10,
            bottom: 10,
            child: _Chip(label: '地图离线示意 · 轨迹与计时正常运行', tokens: tokens),
          ),
          _buildToolbar(tokens),
        ],
      );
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
                  : null,
              attributionButtonMargins: widget.mode == TrailMapMode.explore
                  ? math.Point<int>(12, widget.attributionBottomInset.round())
                  : null,
              minMaxZoomPreference: const MinMaxZoomPreference(2.0, 18.0),
              onMapCreated: (MapLibreMapController controller) {
                _controller = controller;
                _mapEverCreated = true;
              },
              onStyleLoadedCallback: _handleStyleLoaded,
              onCameraIdle: _handleCameraIdle,
              onCameraMove: (CameraPosition position) =>
                  _scheduleLabelRefresh(),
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
            if (_projected.isNotEmpty)
              Positioned.fill(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    for (final _ProjectedMarker marker in _projected)
                      _buildMarker(marker, palette, tokens),
                  ],
                ),
              ),
            if (_styleFailed)
              Positioned(
                left: 10,
                bottom: 10,
                child: _Chip(label: '地图离线模式 · 轨迹与计时正常运行', tokens: tokens),
              ),
            if (_hint != null)
              Positioned(
                left: 12,
                bottom: 12,
                child: _Chip(label: _hint!, tokens: tokens),
              ),
            _buildToolbar(tokens),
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
        zoom: _focusZoom,
      );
    }

    final ({GeoBounds bounds, double padding, double maxZoom}) fit =
        switch (widget.mode) {
          TrailMapMode.explore => (
            bounds: globalTrailBounds,
            padding: 28.0,
            maxZoom: 4.0,
          ),
          TrailMapMode.footprint => (
            bounds: globalTrailBounds,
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

  Future<void> _installLayers() async {
    final MapLibreMapController? controller = _controller;
    if (controller == null || _installing) return;
    _installing = true;
    final bool focusSoft =
        _isFocus && focusUsesFlatBasemap(widget.animationQuality);
    final bool detailedFocus = _isFocus && !focusSoft;
    final MapStyleSpec spec = MapStyleRegistry.resolve(
      mapStyle: widget.mapStyle,
      theme: widget.theme,
      focusMode: detailedFocus,
    );
    final TrailPalette palette = _isFocus
        ? TrailPalette.forFocus(dark: spec.isDarkSurface)
        : TrailPalette.forSpec(spec);
    final String primary = maplibreColor(palette.strokePrimary);
    final String casing = maplibreColor(palette.strokeCasing);
    final String muted = maplibreColor(palette.strokeMuted);
    final String surface = maplibreColor(palette.surface);
    final bool halo =
        detailedFocus && focusHaloEnabled(widget.animationQuality);

    try {
      for (final String source in <String>[
        TrailLayerIds.routesSource,
        TrailLayerIds.routeBaseSource,
        TrailLayerIds.remainingSource,
        TrailLayerIds.walkedSource,
        TrailLayerIds.milestonesSource,
      ]) {
        await controller.addGeoJsonSource(source, emptyFeatureCollection());
      }

      await controller.addLineLayer(
        TrailLayerIds.routesSource,
        TrailLayerIds.routeCasing,
        LineLayerProperties(
          lineColor: casing,
          lineOpacity: 0.85,
          lineWidth: <Object?>[
            'case',
            <Object?>['get', 'selected'],
            7.5,
            <Object?>['get', 'completed'],
            6.0,
            4.5,
          ],
          lineCap: 'round',
          lineJoin: 'round',
        ),
      );
      await controller.addLineLayer(
        TrailLayerIds.routesSource,
        TrailLayerIds.routeRemaining,
        LineLayerProperties(
          lineColor: muted,
          lineWidth: 2.2,
          lineDasharray: const <double>[5, 4],
          lineCap: 'round',
          lineJoin: 'round',
        ),
        filter: <Object?>[
          'all',
          <Object?>[
            '!=',
            <Object?>['get', 'selected'],
            true,
          ],
          <Object?>[
            '!=',
            <Object?>['get', 'completed'],
            true,
          ],
        ],
      );
      await controller.addLineLayer(
        TrailLayerIds.routesSource,
        TrailLayerIds.routeProgress,
        LineLayerProperties(
          lineColor: primary,
          lineWidth: <Object?>[
            'case',
            <Object?>['get', 'selected'],
            4.0,
            3.0,
          ],
          lineCap: 'round',
          lineJoin: 'round',
        ),
        filter: <Object?>[
          'any',
          <Object?>['get', 'selected'],
          <Object?>['get', 'completed'],
        ],
      );
      await controller.addLineLayer(
        TrailLayerIds.routeBaseSource,
        TrailLayerIds.baseLine,
        LineLayerProperties(
          lineColor: halo ? maplibreColor(focusHaloColor(palette)) : casing,
          lineWidth: halo ? FocusTrailMetrics.haloWidth : 7.0,
          lineOpacity: halo ? 1.0 : 0.75,
          lineBlur: halo ? FocusTrailMetrics.haloBlur : 0,
          lineCap: 'round',
          lineJoin: 'round',
        ),
      );
      await controller.addLineLayer(
        TrailLayerIds.remainingSource,
        TrailLayerIds.remainingLine,
        LineLayerProperties(
          lineColor: muted,
          lineWidth: _isFocus ? FocusTrailMetrics.remainingWidth : 3.0,
          lineDasharray: _isFocus
              ? FocusTrailMetrics.remainingDash
              : const <double>[5, 6],
          lineCap: 'round',
          lineJoin: 'round',
        ),
      );
      if (_isFocus) {
        await controller.addLineLayer(
          TrailLayerIds.walkedSource,
          TrailLayerIds.walkedCasing,
          LineLayerProperties(
            lineColor: casing,
            lineWidth: FocusTrailMetrics.walkedCasingWidth,
            lineOpacity: 0.9,
            lineCap: 'round',
            lineJoin: 'round',
          ),
        );
      }
      await controller.addLineLayer(
        TrailLayerIds.walkedSource,
        TrailLayerIds.walkedLine,
        LineLayerProperties(
          lineColor: primary,
          lineWidth: _isFocus ? FocusTrailMetrics.walkedWidth : 4.0,
          lineCap: 'round',
          lineJoin: 'round',
        ),
      );
      await controller.addCircleLayer(
        TrailLayerIds.milestonesSource,
        TrailLayerIds.milestoneDots,
        CircleLayerProperties(
          circleRadius: <Object?>[
            'case',
            <Object?>['get', 'reached'],
            5.0,
            4.2,
          ],
          circleColor: <Object?>[
            'case',
            <Object?>['get', 'reached'],
            primary,
            surface,
          ],
          circleStrokeColor: primary,
          circleStrokeWidth: 2.0,
        ),
        // 探索页：全球视角下途经点过密，放大后才显示小圆圈。
        minzoom: widget.mode == TrailMapMode.explore ? 6.0 : null,
      );
    } catch (error) {
      debugPrint('[trail-map] 图层安装失败: $error');
      if (mounted) setState(() => _styleFailed = true);
    } finally {
      _installing = false;
    }

    if (_isFocus) {
      final FocusExtrasResult extras = await installFocusExtras(
        controller,
        dark: spec.isDarkSurface,
        detailed: detailedFocus,
        belowLayerId: TrailLayerIds.routeCasing,
      );
      if (!extras.any && !_focusExtrasLogged) {
        debugPrint('[trail-map] 专注页 3D 增强不可用，仅保留轨迹与俯仰');
      }
      _focusExtrasLogged = true;
    }
  }

  Future<void> _syncLayers() async {
    final MapLibreMapController? controller = _controller;
    if (controller == null || !_styleLoaded) return;
    final bool multiRoute =
        widget.mode == TrailMapMode.explore ||
        widget.mode == TrailMapMode.footprint;
    try {
      if (multiRoute) {
        await controller.setGeoJsonSource(
          TrailLayerIds.routesSource,
          buildRoutesGeoJson(
            routes: widget.routes,
            completedRouteIds: widget.completedRouteIds,
            selectedRouteId: widget.selectedRouteId,
          ),
        );
        for (final String empty in <String>[
          TrailLayerIds.routeBaseSource,
          TrailLayerIds.remainingSource,
          TrailLayerIds.walkedSource,
        ]) {
          await controller.setGeoJsonSource(empty, emptyFeatureCollection());
        }
        await controller.setGeoJsonSource(
          TrailLayerIds.milestonesSource,
          buildExploreMilestonesGeoJson(routes: widget.routes),
        );
        return;
      }

      final Route? route = widget.route;
      final CumulativeTrack? track = _track;
      if (route == null || track == null) {
        for (final String empty in <String>[
          TrailLayerIds.routesSource,
          TrailLayerIds.routeBaseSource,
          TrailLayerIds.remainingSource,
          TrailLayerIds.walkedSource,
          TrailLayerIds.milestonesSource,
        ]) {
          await controller.setGeoJsonSource(empty, emptyFeatureCollection());
        }
        return;
      }

      final SplitTrack split = splitTrackAtMeters(track, widget.walkedMeters);
      await controller.setGeoJsonSource(
        TrailLayerIds.routesSource,
        emptyFeatureCollection(),
      );
      await controller.setGeoJsonSource(
        TrailLayerIds.routeBaseSource,
        buildRouteBaseGeoJson(route),
      );
      await controller.setGeoJsonSource(
        TrailLayerIds.remainingSource,
        buildSegmentGeoJson(split.remaining),
      );
      await controller.setGeoJsonSource(
        TrailLayerIds.walkedSource,
        buildSegmentGeoJson(split.walked),
      );
      await controller.setGeoJsonSource(
        TrailLayerIds.milestonesSource,
        buildMilestonesGeoJson(
          route: route,
          track: track,
          walkedMeters: widget.walkedMeters,
        ),
      );
    } catch (error) {
      debugPrint('[trail-map] 同步轨迹失败: $error');
    }
  }

  void _applyCameraRequests() {
    final MapLibreMapController? controller = _controller;
    if (controller == null || !_styleLoaded) return;
    final MapFocusTarget? target = widget.focusTarget;
    if (target != null && target.nonce != _appliedFocusTargetNonce) {
      _appliedFocusTargetNonce = target.nonce;
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(target.lat, target.lng), target.zoom),
        duration: const Duration(milliseconds: 750),
      );
    }
    final MapFocusBounds? bounds = widget.focusBounds;
    if (bounds != null && bounds.nonce != _appliedFocusBoundsNonce) {
      _appliedFocusBoundsNonce = bounds.nonce;
      final FitCamera fit = fitBoundsCamera(
        bounds: bounds.bounds,
        width: _mapSize.width,
        height: _mapSize.height,
        padding: 28,
        maxZoom: bounds.maxZoom,
      );
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: LatLng(fit.lat, fit.lng), zoom: fit.zoom),
        ),
        duration: const Duration(milliseconds: 750),
      );
    }
  }

  void _scheduleFollow() {
    if (!_isFocus || !widget.active) return;
    _followTimer?.cancel();
    _followTimer = Timer(const Duration(milliseconds: 60), () {
      if (!mounted) return;
      unawaited(_applyFocusCamera(jump: false));
    });
  }

  /// 专注相机跟随：`easeCamera(interpolation: linear)` 保证 60× 不抖动。
  ///
  /// - [jump] 为 true 时（样式加载完成）立即定位，不做补间；
  /// - 暂停或 `cameraFollowPaused` 时冻结相机，仅保留轨迹更新。
  Future<void> _applyFocusCamera({required bool jump}) async {
    final MapLibreMapController? controller = _controller;
    final CumulativeTrack? track = _track;
    if (controller == null || track == null || !_styleLoaded) return;
    if (!jump && widget.cameraFollowPaused) return;
    if (_followInFlight && !jump) {
      _followPending = true;
      return;
    }

    final CameraPosition camera = FocusCamera.positionFor(
      track: track,
      walkedMeters: widget.walkedMeters,
      zoom: _focusZoom,
    );
    _followInFlight = true;
    try {
      if (jump) {
        await controller.moveCamera(CameraUpdate.newCameraPosition(camera));
      } else {
        await controller.easeCamera(
          CameraUpdate.newCameraPosition(camera),
          duration: FocusCamera.followDuration,
          interpolation: CameraAnimationInterpolation.linear,
        );
      }
    } catch (error) {
      debugPrint('[trail-map] 专注相机跟随失败: $error');
    } finally {
      _followInFlight = false;
      if (_followPending) {
        _followPending = false;
        unawaited(_applyFocusCamera(jump: false));
      }
    }
  }

  Future<void> _handleCameraIdle() async {
    final MapLibreMapController? controller = _controller;
    if (controller == null) return;
    try {
      final LatLngBounds region = await controller.getVisibleRegion();
      _bounds = MapViewBounds(
        south: region.southwest.latitude,
        west: region.southwest.longitude,
        north: region.northeast.latitude,
        east: region.northeast.longitude,
      );
      final CameraPosition? camera = controller.cameraPosition;
      if (camera != null) {
        _zoom = camera.zoom;
        MapSession.instance.rememberCamera(_ownerId, camera);
      }
    } catch (error) {
      debugPrint('[trail-map] 读取视野失败: $error');
    }
    if (widget.mode == TrailMapMode.explore) {
      _scheduleVisibleRoutes();
    }
    await _refreshLabels();
  }

  void _scheduleVisibleRoutes() {
    _visibleTimer?.cancel();
    _visibleTimer = Timer(const Duration(milliseconds: 160), () {
      if (!mounted) return;
      final List<String> ids = visibleRouteIds(
        routes: widget.routes,
        bounds: _bounds,
      );
      widget.onVisibleRoutesChange?.call(ids);
    });
  }

  void _scheduleLabelRefresh() {
    _labelTimer?.cancel();
    _labelTimer = Timer(
      const Duration(milliseconds: 90),
      () => unawaited(_refreshLabels()),
    );
  }

  Future<void> _refreshLabels() async {
    final MapLibreMapController? controller = _controller;
    if (controller == null || !_styleLoaded) return;
    final List<TrailMarkerSpec> specs = <TrailMarkerSpec>[];
    switch (widget.mode) {
      case TrailMapMode.explore:
        // 地图优先：低缩放只保留聚合点，≥8 才出现地标与路线标签。
        if (_zoom >= 8) {
          final Set<String> visible = visibleRouteIds(
            routes: widget.routes,
            bounds: _bounds,
          ).toSet();
          specs.addAll(
            buildLandmarkMarkers(
              widget.landmarks
                  .where(
                    (TrailLandmark lm) =>
                        visible.contains(lm.routeId) &&
                        _bounds.containsLatLng(lm.lat, lm.lng),
                  )
                  .toList(growable: false),
            ),
          );
          specs.addAll(
            buildRouteLabelMarkers(
              routes: widget.routes,
              shortLabels: widget.shortPlaceLabels,
              selectedRouteId: widget.selectedRouteId,
            ),
          );
        }
        specs.addAll(
          _zoom < 5
              ? buildRouteEndpointMarkersLod(
                  routes: widget.routes,
                  completedRouteIds: widget.completedRouteIds,
                  selectedRouteId: widget.selectedRouteId,
                  zoom: _zoom,
                )
              : buildRouteEndpointMarkers(
                  routes: widget.routes,
                  completedRouteIds: widget.completedRouteIds,
                  selectedRouteId: widget.selectedRouteId,
                ),
        );
      case TrailMapMode.footprint:
        specs.addAll(
          buildRouteStartMarkers(
            routes: widget.routes,
            completedRouteIds: widget.completedRouteIds,
          ),
        );
        specs.addAll(
          buildRouteLabelMarkers(
            routes: widget.routes,
            shortLabels: widget.shortPlaceLabels,
            completedRouteIds: widget.completedRouteIds,
            completedOnly: true,
          ),
        );
      case TrailMapMode.preview:
      case TrailMapMode.focus:
      case TrailMapMode.replay:
        final Route? route = widget.route;
        final CumulativeTrack? track = _track;
        if (route != null && track != null) {
          specs.addAll(
            buildLandmarkMarkers(
              widget.landmarks
                  .where((TrailLandmark lm) => lm.routeId == route.id)
                  .toList(growable: false),
            ),
          );
          if (widget.teammates.isNotEmpty) {
            specs.addAll(
              buildTeammateMarkers(teammates: widget.teammates, track: track),
            );
          } else {
            specs.add(
              buildHikerMarker(getPositionAtMeters(track, widget.walkedMeters)),
            );
          }
        }
    }

    final List<TrailMarkerSpec> inView = specs
        .where(
          (TrailMarkerSpec spec) =>
              spec.kind == TrailMarkerKind.hiker ||
              _bounds.contains(spec.point),
        )
        .toList(growable: false);

    final int generation = ++_labelGeneration;
    try {
      final List<math.Point<num>> screenPoints = await controller
          .toScreenLocationBatch(
            inView.map(
              (TrailMarkerSpec spec) => LatLng(spec.point.lat, spec.point.lng),
            ),
          );
      if (!mounted ||
          generation != _labelGeneration ||
          _controller != controller) {
        return;
      }
      final List<_ProjectedMarker> projected = <_ProjectedMarker>[];
      for (int i = 0; i < inView.length && i < screenPoints.length; i += 1) {
        final math.Point<num> point = screenPoints[i];
        final double dx = point.x.toDouble();
        final double dy = point.y.toDouble();
        if (dx < -80 ||
            dy < -80 ||
            dx > _mapSize.width + 80 ||
            dy > _mapSize.height + 80) {
          continue;
        }
        projected.add(
          _ProjectedMarker(spec: inView[i], offset: Offset(dx, dy)),
        );
      }
      setState(() => _projected = _dedupeProjected(projected));
      widget.onSelectedRouteAnchor?.call(_selectedRouteAnchor(projected));
    } catch (error) {
      debugPrint('[trail-map] 标签投影失败: $error');
    }
  }

  /// 文本标签碰撞剔除：保留 zIndex 高者（选中 > 地标 > 普通标签）。
  List<_ProjectedMarker> _dedupeProjected(List<_ProjectedMarker> markers) {
    final List<_ProjectedMarker> sorted = List<_ProjectedMarker>.of(markers)
      ..sort(
        (_ProjectedMarker a, _ProjectedMarker b) =>
            b.spec.zIndex.compareTo(a.spec.zIndex),
      );
    final List<Rect> textRects = <Rect>[];
    final List<_ProjectedMarker> kept = <_ProjectedMarker>[];
    for (final _ProjectedMarker marker in sorted) {
      final TrailMarkerSpec spec = marker.spec;
      final bool isText =
          spec.kind == TrailMarkerKind.routeLabel ||
          spec.kind == TrailMarkerKind.landmark;
      if (!isText) {
        kept.add(marker);
        continue;
      }
      final double width = ((spec.label?.length ?? 2) * 11.0 + 26)
          .clamp(42.0, 190.0)
          .toDouble();
      final Rect rect = spec.kind == TrailMarkerKind.routeLabel
          ? Rect.fromLTWH(
              marker.offset.dx + 12,
              marker.offset.dy - 14,
              width,
              28,
            )
          : Rect.fromLTWH(
              marker.offset.dx - width / 2,
              marker.offset.dy - 28,
              width,
              28,
            );
      if (textRects.any((Rect other) => rect.inflate(4).overlaps(other))) {
        continue;
      }
      textRects.add(rect);
      kept.add(marker);
    }
    return kept;
  }

  Offset? _selectedRouteAnchor(List<_ProjectedMarker> markers) {
    final String? selectedId = widget.selectedRouteId;
    if (selectedId == null) return null;
    for (final _ProjectedMarker marker in markers) {
      if (marker.spec.kind == TrailMarkerKind.routePin &&
          marker.spec.routeId == selectedId) {
        return marker.offset;
      }
    }
    return null;
  }

  Future<void> _handleMapClick(
    math.Point<double> point,
    LatLng coordinates,
  ) async {
    final MapLibreMapController? controller = _controller;
    if (controller == null) return;
    try {
      final List<dynamic> routeFeatures = await controller
          .queryRenderedFeatures(point, TrailLayerIds.hitLayers, null);
      for (final dynamic feature in routeFeatures) {
        final String? routeId = _routeIdOf(feature);
        if (routeId != null) {
          widget.onSelectRoute?.call(routeId);
          return;
        }
      }
      final List<dynamic> milestoneFeatures = await controller
          .queryRenderedFeatures(point, <String>[
            TrailLayerIds.milestoneDots,
          ], null);
      if (milestoneFeatures.isNotEmpty) {
        final Map<Object?, Object?> properties = _propertiesOf(
          milestoneFeatures.first,
        );
        final Object? name = properties['name'];
        final Object? km = properties['km'];
        if (name is String) {
          final String label = km is num
              ? '$name (${km.toStringAsFixed(1)} km)'
              : name;
          _showHint(label);
          return;
        }
      }
      widget.onMapBackgroundTap?.call();
    } catch (error) {
      debugPrint('[trail-map] 点击查询失败: $error');
    }
  }

  Map<Object?, Object?> _propertiesOf(dynamic feature) {
    if (feature is Map) {
      final Object? properties = feature['properties'];
      if (properties is Map) return properties;
    }
    return <Object?, Object?>{};
  }

  String? _routeIdOf(dynamic feature) {
    final Object? routeId = _propertiesOf(feature)['routeId'];
    return routeId is String ? routeId : null;
  }

  void _showHint(String text) {
    _hintTimer?.cancel();
    setState(() => _hint = text);
    _hintTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _hint = null);
    });
  }

  Widget _buildMarker(
    _ProjectedMarker marker,
    TrailPalette palette,
    DesignTokens tokens,
  ) {
    final TrailMarkerSpec spec = marker.spec;
    final Offset offset = marker.offset;
    switch (spec.kind) {
      case TrailMarkerKind.routePin:
        final double size = spec.highlighted ? 30 : 22;
        return Positioned(
          left: offset.dx - size / 2,
          top: offset.dy - size / 2,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (spec.routeId != null) {
                widget.onSelectRoute?.call(spec.routeId!);
              }
            },
            child: _EndpointMarker(
              size: size,
              filled: spec.completed,
              palette: palette,
            ),
          ),
        );
      case TrailMarkerKind.routeLabel:
        return Positioned(
          left: offset.dx + 12,
          top: offset.dy,
          child: FractionalTranslation(
            translation: const Offset(0, -0.5),
            child: GestureDetector(
              onTap: () {
                if (spec.routeId != null) {
                  widget.onSelectRoute?.call(spec.routeId!);
                }
              },
              child: _LabelBadge(
                label: spec.label ?? '',
                palette: palette,
                highlighted: spec.highlighted,
              ),
            ),
          ),
        );
      case TrailMarkerKind.landmark:
        final Color accent =
            TrailPalette.landmarkAccents[spec.landmarkKind?.wire] ??
            palette.strokePrimary;
        return Positioned(
          left: offset.dx,
          top: offset.dy,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -1),
            child: _LabelBadge(
              label: spec.label ?? '',
              meta: spec.meta,
              glyph: spec.glyph,
              glyphColor: accent,
              palette: palette,
            ),
          ),
        );
      case TrailMarkerKind.cluster:
        return Positioned(
          left: offset.dx - 15,
          top: offset.dy - 15,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _controller?.animateCamera(
                CameraUpdate.newLatLngZoom(
                  LatLng(spec.point.lat, spec.point.lng),
                  (_zoom + 2).clamp(2.0, 18.0),
                ),
                duration: const Duration(milliseconds: 600),
              );
            },
            child: _ClusterMarker(label: spec.label ?? '', palette: palette),
          ),
        );
      case TrailMarkerKind.hiker:
        return Positioned(
          left: offset.dx - 14,
          top: offset.dy - 14,
          child: _HikerMarker(pulse: _pulse, palette: palette),
        );
      case TrailMarkerKind.teammate:
        return Positioned(
          left: offset.dx - 20,
          top: offset.dy - 20,
          child: _TeammateMarker(spec: spec, tokens: tokens),
        );
    }
  }

  Widget _buildToolbar(DesignTokens tokens) {
    final bool hasStyleSwitch = widget.onChangeMapStyle != null;
    final bool showGlobe =
        widget.mode == TrailMapMode.explore && widget.onResetGlobal != null;
    if (!hasStyleSwitch && !widget.showZoomControls && !showGlobe) {
      return const SizedBox.shrink();
    }
    final double? top = widget.controlsInsets.top > 0
        ? widget.controlsInsets.top
        : null;
    final double? bottom = widget.controlsInsets.bottom > 0
        ? widget.controlsInsets.bottom
        : null;

    // 探索页：两个 40px 圆钮（图层 / 全球），无 ± 缩放与文字。
    if (widget.compactControls) {
      final String styleLabel = MapStyleRegistry.optionFor(
        widget.mapStyle,
      ).label;
      return Positioned(
        right: widget.controlsInsets.right,
        top: top,
        bottom: bottom,
        child: _ControlsShell(
          hidden: widget.controlsHidden,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              if (hasStyleSwitch) ...<Widget>[
                _CircleToolbarButton(
                  tokens: tokens,
                  icon: LucideIcons.layers,
                  label: '地图样式：$styleLabel',
                  onTap: () => setState(() => _showLayerMenu = !_showLayerMenu),
                ),
                if (_showLayerMenu) ...<Widget>[
                  const SizedBox(height: 8),
                  _LayerMenu(
                    tokens: tokens,
                    mapStyle: widget.mapStyle,
                    onSelect: (MapStyle style) {
                      setState(() => _showLayerMenu = false);
                      widget.onChangeMapStyle?.call(style);
                    },
                  ),
                ],
              ],
              if (hasStyleSwitch && showGlobe) const SizedBox(height: 8),
              if (showGlobe)
                _CircleToolbarButton(
                  tokens: tokens,
                  icon: LucideIcons.globe,
                  label: '全球全览',
                  onTap: () {
                    widget.onResetGlobal?.call();
                    _animateGlobalOverview();
                  },
                ),
            ],
          ),
        ),
      );
    }

    final MapStyleOption current = MapStyleRegistry.optionFor(widget.mapStyle);
    return Positioned(
      right: widget.controlsInsets.right,
      top: top,
      bottom: bottom,
      child: _ControlsShell(
        hidden: widget.controlsHidden,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            if (widget.onChangeMapStyle != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  _ToolbarButton(
                    tokens: tokens,
                    onTap: () =>
                        setState(() => _showLayerMenu = !_showLayerMenu),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          LucideIcons.layers,
                          size: 14,
                          color: tokens.inkPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          current.label,
                          style: AppTextStyles.sans(
                            size: 11,
                            weight: FontWeight.w500,
                            color: tokens.inkPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_showLayerMenu) ...<Widget>[
                    const SizedBox(height: 6),
                    _LayerMenu(
                      tokens: tokens,
                      mapStyle: widget.mapStyle,
                      onSelect: (MapStyle style) {
                        setState(() => _showLayerMenu = false);
                        widget.onChangeMapStyle?.call(style);
                      },
                    ),
                  ],
                ],
              ),
            if (widget.showZoomControls) ...<Widget>[
              const SizedBox(height: 6),
              _ZoomControls(
                tokens: tokens,
                onZoomIn: () =>
                    _controller?.animateCamera(CameraUpdate.zoomIn()),
                onZoomOut: () =>
                    _controller?.animateCamera(CameraUpdate.zoomOut()),
                showGlobe: widget.mode == TrailMapMode.explore,
                onGlobe: () {
                  widget.onResetGlobal?.call();
                  _animateGlobalOverview();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _animateGlobalOverview() {
    final MapLibreMapController? controller = _controller;
    if (controller == null) return;
    final FitCamera fit = fitBoundsCamera(
      bounds: globalTrailBounds,
      width: _mapSize.width,
      height: _mapSize.height,
      padding: 28,
      maxZoom: 4,
    );
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(fit.lat, fit.lng), zoom: fit.zoom),
      ),
      duration: const Duration(milliseconds: 750),
    );
  }
}

class _ProjectedMarker {
  const _ProjectedMarker({required this.spec, required this.offset});

  final TrailMarkerSpec spec;
  final Offset offset;
}

/// 聚合簇（30px 白圆 + 数量），点击放大两级。
class _ClusterMarker extends StatelessWidget {
  const _ClusterMarker({required this.label, required this.palette});

  final String label;
  final TrailPalette palette;

  @override
  Widget build(BuildContext context) {
    final Color background = palette.isDarkSurface
        ? const Color(0xFF1C1C1E)
        : const Color(0xFFFFFFFF);
    final Color foreground = palette.isDarkSurface
        ? const Color(0xFFFFFFFF)
        : palette.strokePrimary;
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: palette.labelBorder),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.18),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: AppTextStyles.mono(
          size: 11,
          weight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

/// 控件让位壳：拖动地图时 220ms 淡出并禁止点击。
class _ControlsShell extends StatelessWidget {
  const _ControlsShell({required this.hidden, required this.child});

  final bool hidden;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: hidden,
      child: AnimatedOpacity(
        opacity: hidden ? 0 : 1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        child: child,
      ),
    );
  }
}

/// 探索页 40px 圆形工具钮（图层 / 全球全览）。
class _CircleToolbarButton extends StatelessWidget {
  const _CircleToolbarButton({
    required this.tokens,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final DesignTokens tokens;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: tokens.bgSurface.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            border: Border.all(color: tokens.hairline),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, size: 16, color: tokens.inkPrimary),
        ),
      ),
    );
  }
}

/// 路线起终点大圆圈：实线描边外圈 + 内点，外圈带主题色光晕；
/// 已完成实心（内点用描边色），未探索空心（内点用底色）。
class _EndpointMarker extends StatelessWidget {
  const _EndpointMarker({
    required this.size,
    required this.filled,
    required this.palette,
  });

  final double size;
  final bool filled;
  final TrailPalette palette;

  @override
  Widget build(BuildContext context) {
    final Color ring = palette.strokePrimary;
    final Color core = filled
        ? ring
        : (palette.isDarkSurface
              ? const Color(0xFF18181B)
              : const Color(0xFFFFFFFF));
    final double coreSize = size * 0.38;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ring.withValues(alpha: 0.32),
            blurRadius: 10,
            spreadRadius: 3,
          ),
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.30),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Container(
        width: coreSize,
        height: coreSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: core,
          border: filled
              ? null
              : Border.all(color: ring.withValues(alpha: 0.7), width: 1.2),
        ),
      ),
    );
  }
}

class _LabelBadge extends StatelessWidget {
  const _LabelBadge({
    required this.label,
    required this.palette,
    this.meta,
    this.glyph,
    this.glyphColor,
    this.highlighted = false,
  });

  final String label;
  final String? meta;
  final String? glyph;
  final Color? glyphColor;
  final TrailPalette palette;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final Color background = highlighted
        ? palette.strokePrimary
        : palette.labelSurface;
    final Color textColor = highlighted
        ? (palette.isDarkSurface
              ? const Color(0xFF0A0A0B)
              : const Color(0xFFFFFFFF))
        : palette.labelText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlighted ? palette.strokePrimary : palette.labelBorder,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.26),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (glyph != null) ...<Widget>[
            Text(
              glyph!,
              style: AppTextStyles.sans(
                size: 9,
                height: 1.2,
                color: highlighted ? textColor : glyphColor,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            maxLines: 1,
            style: AppTextStyles.sans(
              size: 10,
              weight: FontWeight.w600,
              height: 1.2,
              color: textColor,
            ),
          ),
          if (meta != null) ...<Widget>[
            const SizedBox(width: 4),
            Text(
              meta!,
              style: AppTextStyles.mono(
                size: 9,
                height: 1.2,
                color: textColor.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HikerMarker extends StatelessWidget {
  const _HikerMarker({required this.pulse, required this.palette});

  final Animation<double> pulse;
  final TrailPalette palette;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: AnimatedBuilder(
        animation: pulse,
        builder: (BuildContext context, Widget? child) {
          final double t = pulse.value;
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Transform.scale(
                scale: 1 + t * 0.85,
                child: Opacity(
                  opacity: (1 - t) * 0.72,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: palette.strokePrimary,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
              child!,
            ],
          );
        },
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: palette.strokePrimary,
            border: Border.all(
              color: palette.isDarkSurface
                  ? const Color(0xFF0A0A0B)
                  : const Color(0xFFFFFFFF),
              width: 2.5,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.45),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeammateMarker extends StatelessWidget {
  const _TeammateMarker({required this.spec, required this.tokens});

  final TrailMarkerSpec spec;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final bool isSelf = spec.isSelf;
    final String statusKey = spec.statusKey ?? 'focusing';
    final bool resting = statusKey == 'resting';
    final bool offline = statusKey == 'offline';
    final bool arrived = statusKey == 'arrived';
    final bool joined = statusKey == 'joined';

    String name = spec.label ?? '';
    if (resting) name = '$name · 休息';
    if (offline) name = '$name · 离线';
    if (joined) name = '$name · 刚加入';

    Widget avatar = PartyAvatar(
      avatarId: spec.avatarId ?? (isSelf ? 'dark' : 'soft'),
      size: 34,
      semanticsLabel: name,
    );
    if (resting) {
      avatar = Opacity(opacity: 0.62, child: avatar);
    } else if (offline) {
      avatar = Opacity(
        opacity: 0.5,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.2126, 0.7152, 0.0722, 0, 0, //
            0.2126, 0.7152, 0.0722, 0, 0, //
            0.2126, 0.7152, 0.0722, 0, 0, //
            0, 0, 0, 1, 0, //
          ]),
          child: avatar,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(1.6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelf ? tokens.ctaBg : tokens.bgSurface,
                border: Border.all(
                  color: resting ? tokens.inkMuted : tokens.inkPrimary,
                  width: 1.6,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF000000).withValues(alpha: 0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: avatar,
            ),
            if (arrived)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: tokens.ctaBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: tokens.bgSurface, width: 1.5),
                  ),
                  child: Icon(LucideIcons.check, size: 8, color: tokens.ctaInk),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
          decoration: BoxDecoration(
            color: isSelf
                ? tokens.ctaBg
                : tokens.bgSurface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: isSelf ? tokens.ctaBg : tokens.hairline),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.12),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            name,
            style: AppTextStyles.sans(
              size: 9.5,
              weight: FontWeight.w600,
              color: isSelf ? tokens.ctaInk : tokens.inkPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.tokens});

  final String label;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: tokens.hairline),
      ),
      child: Text(
        label,
        style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.tokens,
    required this.onTap,
    required this.child,
  });

  final DesignTokens tokens;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: tokens.bgSurface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.hairline),
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _LayerMenu extends StatelessWidget {
  const _LayerMenu({
    required this.tokens,
    required this.mapStyle,
    required this.onSelect,
  });

  final DesignTokens tokens;
  final MapStyle mapStyle;
  final ValueChanged<MapStyle> onSelect;

  @override
  Widget build(BuildContext context) {
    final MapStyle activeStyle = MapStyleRegistry.optionFor(mapStyle).style;
    return Container(
      width: 190,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final MapStyleOption option in MapStyleRegistry.layerOptions)
            GestureDetector(
              onTap: () => onSelect(option.style),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: option.style == activeStyle
                      ? tokens.ctaBg
                      : const Color(0x00000000),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      option.label,
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        height: 1.2,
                        color: option.style == activeStyle
                            ? tokens.ctaInk
                            : tokens.inkPrimary,
                      ),
                    ),
                    Text(
                      _description(option),
                      style: AppTextStyles.sans(
                        size: 10,
                        height: 1.2,
                        color: option.style == activeStyle
                            ? tokens.ctaInk.withValues(alpha: 0.75)
                            : tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _description(MapStyleOption option) => option.description;
}

class _ZoomControls extends StatelessWidget {
  const _ZoomControls({
    required this.tokens,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.showGlobe,
    required this.onGlobe,
  });

  final DesignTokens tokens;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final bool showGlobe;
  final VoidCallback onGlobe;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, String label, VoidCallback onTap) => Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 16, color: tokens.inkPrimary),
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          button(LucideIcons.plus, '放大地图', onZoomIn),
          Container(height: 1, color: tokens.hairline),
          button(LucideIcons.minus, '缩小地图', onZoomOut),
          if (showGlobe) ...<Widget>[
            Container(height: 1, color: tokens.hairline),
            button(LucideIcons.globe, '全球全览', onGlobe),
          ],
        ],
      ),
    );
  }
}

/// 无平台视图时的离线示意（测试 / 桌面 / 样式加载失败）。
class _OfflineTrailMapPainter extends CustomPainter {
  const _OfflineTrailMapPainter({
    required this.mode,
    required this.routes,
    required this.route,
    required this.walkedMeters,
    required this.completedRouteIds,
    required this.selectedRouteId,
    required this.palette,
    required this.background,
    required this.grid,
    this.teammates = const <TrailTeammate>[],
  });

  final TrailMapMode mode;
  final List<Route> routes;
  final Route? route;
  final double walkedMeters;
  final Set<String> completedRouteIds;
  final String? selectedRouteId;
  final TrailPalette palette;
  final Color background;
  final Color grid;
  final List<TrailTeammate> teammates;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final Paint gridPaint = Paint()
      ..color = grid.withValues(alpha: 0.5)
      ..strokeWidth = 0.6;
    for (double x = 0; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final bool multiRoute =
        mode == TrailMapMode.explore || mode == TrailMapMode.footprint;
    final List<LatLngPoint> points = <LatLngPoint>[
      if (multiRoute)
        for (final Route item in routes) ...item.coordinates
      else
        ...?route?.coordinates,
    ];
    if (points.isEmpty) return;

    final MapViewBounds bounds = MapViewBounds.fromPoints(points).inflate(0.08);
    final double spanLat = math.max(0.0001, bounds.latSpan);
    final double spanLng = math.max(0.0001, bounds.lngSpan);
    const double padding = 18;
    final double usableWidth = math.max(1, size.width - padding * 2);
    final double usableHeight = math.max(1, size.height - padding * 2);
    Offset project(LatLngPoint point) => Offset(
      padding + (point.lng - bounds.west) / spanLng * usableWidth,
      padding + (bounds.north - point.lat) / spanLat * usableHeight,
    );

    final Paint casingPaint = Paint()
      ..color = palette.strokeCasing
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 5;
    final Paint mutedPaint = Paint()
      ..color = palette.strokeMuted
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.2;
    final Paint primaryPaint = Paint()
      ..color = palette.strokePrimary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3;

    if (multiRoute) {
      for (final Route item in routes) {
        if (item.coordinates.length < 2) continue;
        final bool completed = completedRouteIds.contains(item.id);
        final bool selected = selectedRouteId == item.id;
        final Path path = _pathOf(item.coordinates.map(project));
        canvas.drawPath(path, casingPaint);
        canvas.drawPath(
          path,
          selected || completed
              ? (Paint()
                  ..color = palette.strokePrimary
                  ..style = PaintingStyle.stroke
                  ..strokeCap = StrokeCap.round
                  ..strokeWidth = selected ? 3.4 : 2.8)
              : mutedPaint,
        );
        _drawStartPin(
          canvas,
          project(item.coordinates.first),
          completed: completed,
          selected: selected,
        );
      }
      return;
    }

    final Route? single = route;
    if (single == null || single.coordinates.length < 2) return;
    final CumulativeTrack track = buildCumulativeTrack(
      single.coordinates,
      single.distanceKm,
    );
    final SplitTrack split = splitTrackAtMeters(track, walkedMeters);

    canvas.drawPath(_pathOf(single.coordinates.map(project)), casingPaint);
    if (split.remaining.length >= 2) {
      _drawDashedPath(
        canvas,
        _pathOf(
          split.remaining.map(
            (List<double> pair) =>
                project(LatLngPoint(lat: pair[0], lng: pair[1], ele: 0)),
          ),
        ),
        mutedPaint,
      );
    }
    if (split.walked.length >= 2) {
      canvas.drawPath(
        _pathOf(
          split.walked.map(
            (List<double> pair) =>
                project(LatLngPoint(lat: pair[0], lng: pair[1], ele: 0)),
          ),
        ),
        primaryPaint,
      );
    }
    for (final Milestone milestone in single.milestones) {
      final TrackPosition position = getPositionAtMeters(
        track,
        milestone.km * 1000,
      );
      final bool reached = walkedMeters >= milestone.km * 1000 - 1;
      final Offset offset = project(
        LatLngPoint(lat: position.lat, lng: position.lng, ele: position.ele),
      );
      canvas.drawCircle(
        offset,
        4.2,
        Paint()..color = reached ? palette.strokePrimary : palette.surface,
      );
      canvas.drawCircle(
        offset,
        4.2,
        Paint()
          ..color = palette.strokePrimary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
    final TrackPosition hiker = getPositionAtMeters(track, walkedMeters);
    if (teammates.isEmpty) {
      _drawHiker(
        canvas,
        project(LatLngPoint(lat: hiker.lat, lng: hiker.lng, ele: 0)),
      );
    } else {
      for (final TrailTeammate mate in teammates) {
        final TrackPosition pos = getPositionAtMeters(
          track,
          mate.runWalkedMeters,
        );
        _drawTeammate(
          canvas,
          project(LatLngPoint(lat: pos.lat, lng: pos.lng, ele: 0)),
          mate,
        );
      }
    }
  }

  void _drawTeammate(Canvas canvas, Offset offset, TrailTeammate mate) {
    final bool self = mate.isSelf;
    final bool resting = mate.status == TeammateStatus.resting;
    final bool offline = mate.status == TeammateStatus.offline;
    final double radius = self ? 6.5 : 5.5;
    final double opacity = offline ? 0.4 : (resting ? 0.6 : 1.0);
    final Color fill = self
        ? palette.strokePrimary
        : (offline ? palette.strokeMuted : palette.surface);
    canvas.drawCircle(
      offset,
      radius,
      Paint()..color = fill.withValues(alpha: opacity),
    );
    canvas.drawCircle(
      offset,
      radius,
      Paint()
        ..color = palette.strokePrimary.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    if (resting) {
      canvas.drawCircle(
        offset,
        radius + 2.4,
        Paint()
          ..color = palette.strokeMuted.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
  }

  Path _pathOf(Iterable<Offset> offsets) {
    final Path path = Path();
    bool first = true;
    for (final Offset offset in offsets) {
      if (first) {
        path.moveTo(offset.dx, offset.dy);
        first = false;
      } else {
        path.lineTo(offset.dx, offset.dy);
      }
    }
    return path;
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    final Paint dashed = Paint()
      ..color = paint.color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.6;
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = math.min(distance + 8, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), dashed);
        distance = end + 6;
      }
    }
  }

  void _drawStartPin(
    Canvas canvas,
    Offset offset, {
    required bool completed,
    required bool selected,
  }) {
    final double radius = selected ? 8 : 6.5;
    final bool filled = completed || selected;
    canvas.drawCircle(
      offset,
      radius,
      Paint()..color = filled ? palette.strokePrimary : palette.surface,
    );
    canvas.drawCircle(
      offset,
      radius,
      Paint()
        ..color = palette.strokePrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }

  void _drawHiker(Canvas canvas, Offset offset) {
    canvas.drawCircle(
      offset,
      7,
      Paint()
        ..color = palette.strokePrimary.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawCircle(offset, 4, Paint()..color = palette.strokePrimary);
  }

  @override
  bool shouldRepaint(_OfflineTrailMapPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.routes != routes ||
      oldDelegate.route != route ||
      oldDelegate.walkedMeters != walkedMeters ||
      oldDelegate.selectedRouteId != selectedRouteId ||
      oldDelegate.completedRouteIds != completedRouteIds ||
      oldDelegate.teammates != teammates ||
      oldDelegate.background != background;
}
