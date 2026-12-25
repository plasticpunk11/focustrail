import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart'
    show PointerScrollEvent, PointerSignalEvent;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/widgets.dart' hide Route;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/landmark.dart';
import '../../../domain/models/route.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/map/map_pin_card.dart';
import '../../../shared/map/map_pin_layout.dart';
import '../../../shared/map/style_registry.dart';
import '../../../shared/map/trail_map.dart';
import 'a7_probe.dart';
import 'cinematic_tokens.dart';
import 'globe_controller.dart';
import 'globe_dissolve.dart';
import 'globe_projection.dart';
import 'globe_renderer.dart';
import 'globe_scene.dart';
import 'globe_transition.dart';

/// A5 特性开关：关掉后探索页退回纯 2D 平面（`--dart-define=EXPLORE_CINEMATIC_V1=false`）。
const bool kExploreCinematicV1 = bool.fromEnvironment(
  'EXPLORE_CINEMATIC_V1',
  defaultValue: true,
);

/// 探索页地图外壳：**首屏 3D 地球 + 按需挂载的 2D 平面底层**。
///
/// 状态机（A7）：
/// - 首帧 [GlobeStage.globe]：地球立刻挂载，2D 不挂载（不抢首帧）；
/// - 缩放进入 `handoffZoom − 0.8` 或开始手势时预热/挂载 2D，并按当前球体
///   位姿 `jumpTo`（被地球盖住）；
/// - 越过 `handoffZoom` 且 2D 已就绪（样式 + 首帧）→ 同步相机后淡出地球；
///   未就绪则保持地球，就绪后自动完成（不淡出到空白/旧相机）；
/// - 缩回 `handoffZoom − 0.35` → 按地图中心反算球体距离，从 0 渐显空间层；
/// - 地球着色器/纹理失败 → 同尺度切 2D（或离线示意），不显示调试文字。
///
/// 防抖：进入 2D 后 550ms 内不回地球；回到地球后 750ms 内不再次进入 2D；
/// 桌面滚轮需在 320ms 窗口累计 70px（或越过 `handoff + 0.25` 兜底）。
class ExploreMapShell extends StatefulWidget {
  const ExploreMapShell({
    super.key,
    required this.theme,
    required this.routes,
    required this.landmarks,
    required this.shortPlaceLabels,
    required this.completedRouteIds,
    required this.selectedRouteId,
    required this.focusTarget,
    required this.focusBounds,
    required this.onSelectRoute,
    required this.onSelectPin,
    required this.onVisibleRoutesChange,
    required this.onSelectedRouteAnchor,
    required this.onMapBackgroundTap,
    required this.controlsHidden,
    required this.onResetGlobal,
    required this.controlsInsets,
    required this.attributionBottomInset,
    required this.active,
    this.debugStartFlat = false,
  });

  final AppThemeMode theme;
  final List<Route> routes;
  final List<TrailLandmark> landmarks;
  final Map<String, String> shortPlaceLabels;
  final Set<String> completedRouteIds;
  final String? selectedRouteId;
  final MapFocusTarget? focusTarget;
  final MapFocusBounds? focusBounds;
  final ValueChanged<String> onSelectRoute;

  /// Pin 卡点击：只选中、不飞行（与参考一致）。
  final ValueChanged<String> onSelectPin;
  final ValueChanged<List<String>> onVisibleRoutesChange;
  final ValueChanged<Offset?> onSelectedRouteAnchor;
  final VoidCallback onMapBackgroundTap;
  final bool controlsHidden;
  final VoidCallback onResetGlobal;
  final EdgeInsets controlsInsets;
  final double attributionBottomInset;
  final bool active;

  /// 仅测试/golden 使用：直接从 2D 平面态开始（不挂地球），
  /// 让 golden 覆盖 Storybook 平面/离线示意壳层。
  @visibleForTesting
  final bool debugStartFlat;

  @override
  State<ExploreMapShell> createState() => _ExploreMapShellState();
}

class _ExploreMapShellState extends State<ExploreMapShell>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  /// 进入 2D 后 550ms 内不回地球（参考 `Map2DViewport` 的进入锁）。
  static const Duration _leaveFlatLock = Duration(milliseconds: 550);

  /// 回到地球后 750ms 内不再次进入 2D（参考 `exitLockRef` 冷却）。
  static const Duration _enterFlatCooldown = Duration(milliseconds: 750);

  /// 桌面滚轮退出累计阈值与窗口（参考 70px / 320ms）。
  static const double _wheelExitThreshold = 70;
  static const Duration _wheelWindow = Duration(milliseconds: 320);

  /// 2D 预热提前量：`zoom ≥ handoff − 0.8` 时挂载。
  static const double _prewarmLead = 0.8;

  late final GlobeController _globe;
  late final AnimationController _fade;
  final GlobeDissolveState _dissolve = GlobeDissolveState();

  GlobeTransitionModel? _model;
  GlobeStage _stage = GlobeStage.globe;
  GlobeLightingMode _lighting = GlobeLightingMode.fusion;
  GlobeTextureTier _tier = GlobeTextureTier.medium;

  bool _globeReady = false;
  bool _globeFailed = false;
  bool _paused = false;
  bool _autoRotate = true;
  bool _userInteracted = false;
  bool _reduceMotion = false;

  /// 2D 是否已挂载 / 是否已就绪（样式 + 首帧）。
  bool _mapMounted = false;
  bool _mapReady = false;

  /// 等待 2D 就绪后自动完成交接（用户已越过阈值）。
  bool _pendingFlat = false;

  MapJumpTarget? _jump;
  int _jumpSeq = 0;
  int _lastFocusNonce = 0;
  bool _cameraSeeded = false;

  Size _viewport = const Size(390, 700);
  MapCameraSnapshot _mapSnapshot = const MapCameraSnapshot(
    zoom: 3,
    lat: 26,
    lng: 74,
  );

  DateTime? _flatEnteredAt;
  DateTime? _globeEnteredAt;
  double _wheelAccum = 0;
  DateTime? _wheelWindowStart;
  bool _scaleActive = false;

  /// 2D 就绪超时兜底：9s 后仍未就绪则按当前球体位姿直接交接到 2D
  /// （`TrailMap` 自身会显示离线示意 chip），避免永远卡在地球。
  Timer? _readyFallback;

  // ---------------------------------------------------------------------------
  // A7 QA probe（`--dart-define=A7_PROBE=true` 才生效，见 a7_probe.dart）
  // ---------------------------------------------------------------------------

  /// 壳层初始化时刻：`loadedMs` 从此刻算到地球 `onLoaded`（即骨架屏时长）。
  final DateTime _bootedAt = DateTime.now();
  final List<Map<String, Object?>> _probeEvents = <Map<String, Object?>>[];
  Ticker? _probeTicker;
  DateTime? _probeLastFrameAt;
  DateTime? _probeLastPublishAt;
  double _probeFrameMs = 0;
  int _probeFrames = 0;
  double? _loadedMs;
  int _handoffCount = 0;

  /// 交接窗口的应用内逐帧时间线（每帧一条），权威于 rAF 轮询。
  bool _probeRecording = false;
  final List<Map<String, Object?>> _probeTimeline = <Map<String, Object?>>[];

  GlobeTransitionModel? get _liveModel =>
      _model?.copyWithLat(_globe.camera.lat);

  bool get _globeVisible => _fade.value > 0.001;
  bool get _globeOwnsGestures => _stage == GlobeStage.globe;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tier = GlobeRenderer.detectTier();
    _globe = GlobeController(
      autoRotate: _autoRotate,
      camera: const GlobeCamera(
        lat: CinematicGlobeTokens.cameraLat,
        lon: CinematicGlobeTokens.cameraLon,
        distance: CinematicGlobeTokens.cameraDistance,
      ),
    );
    _globe.addListener(_onGlobeChanged);
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: widget.debugStartFlat ? 0.0 : 1.0,
    );
    if (widget.debugStartFlat) {
      _stage = GlobeStage.flat;
      _mapMounted = true;
      _mapReady = true;
    }
    if (kA7ProbeEnabled) {
      _fade.addListener(_onProbeFadeTick);
      _fade.addStatusListener(_onProbeFadeStatus);
      _probeTicker = createTicker(_onProbeTick)..start();
      _publishProbe(event: 'init', force: true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce != _reduceMotion) {
      _reduceMotion = reduce;
      _autoRotate = !reduce;
      _globe.autoRotate = _autoRotate;
    }
    _fade.duration = reduce
        ? MotionTokens.viewOut
        : const Duration(milliseconds: 300);
  }

  @override
  void didUpdateWidget(ExploreMapShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 选中路线即暂停自动旋转（参考：有选中时 autoRotate=false）。
    if (widget.selectedRouteId != null && _autoRotate) {
      _autoRotate = false;
      _globe.autoRotate = false;
    }
    final int? targetNonce = widget.focusTarget?.nonce;
    if (targetNonce != null && targetNonce != _lastFocusNonce) {
      _lastFocusNonce = targetNonce;
      _beginDirectedFocus();
    }
    final int? boundsNonce = widget.focusBounds?.nonce;
    if (boundsNonce != null && boundsNonce != _lastFocusNonce) {
      _lastFocusNonce = boundsNonce;
      _beginDirectedFocus();
    }
    if (oldWidget.active != widget.active && !widget.active) {
      _globe.autoRotate = false;
    }
  }

  /// 定向请求（搜索/筛选飞往）：先完成 3D→2D 交接，再由 TrailMap 的
  /// `focusTarget/focusBounds` 在 2D 上 `animateCamera`（不在 3D 半途飞行）。
  void _beginDirectedFocus() {
    if (_stage != GlobeStage.globe) return;
    final GlobeTransitionModel? model = _liveModel;
    if (model == null) return;
    _mountMap(model, _globeZoom(model));
    _returnToFlat(force: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final bool paused = state != AppLifecycleState.resumed;
    if (paused != _paused) setState(() => _paused = paused);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _globe.removeListener(_onGlobeChanged);
    _readyFallback?.cancel();
    _probeTicker?.dispose();
    if (kA7ProbeEnabled) {
      _fade.removeListener(_onProbeFadeTick);
      _fade.removeStatusListener(_onProbeFadeStatus);
    }
    _fade.dispose();
    _globe.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // 尺度 / 位姿
  // ---------------------------------------------------------------------------

  double _globeZoom(GlobeTransitionModel model) =>
      model.zoomForDistance(_globe.camera.distance);

  // ---------------------------------------------------------------------------
  // A7 QA probe
  // ---------------------------------------------------------------------------

  static double _probeRound(double value) =>
      (value * 10000).roundToDouble() / 10000;

  /// 把当前状态机读数写到 `window.__a7`；`event` 非空时同时进事件环形缓冲。
  ///
  /// 频率：正常 ≤125Hz（8ms 节流），事件与阶段切换强制立即发布。
  void _publishProbe({String? event, bool force = false}) {
    if (!kA7ProbeEnabled || !mounted) return;
    final DateTime now = DateTime.now();
    final DateTime? last = _probeLastPublishAt;
    if (!force &&
        event == null &&
        last != null &&
        now.difference(last).inMilliseconds < 8) {
      return;
    }
    _probeLastPublishAt = now;
    final GlobeTransitionModel? model = _liveModel ?? _model;
    final GlobeCamera camera = _globe.camera;
    final double? zoom = model == null ? null : _globeZoom(model);
    if (_probeRecording) {
      _probeTimeline.add(<String, Object?>{
        't': now.millisecondsSinceEpoch,
        'stage': _stage.name,
        'fade': _probeRound(_fade.value),
        'zoom': zoom == null ? null : _probeRound(zoom),
        'mapZoom': _probeRound(_mapSnapshot.zoom),
        'dissolve': _probeRound(_dissolve.value),
      });
      if (_probeTimeline.length > 240) _probeTimeline.removeAt(0);
    }
    if (event != null) {
      _probeEvents.add(<String, Object?>{
        't': now.millisecondsSinceEpoch,
        'name': event,
        'stage': _stage.name,
        'zoom': zoom == null ? null : _probeRound(zoom),
        'mapZoom': _probeRound(_mapSnapshot.zoom),
        'lat': _probeRound(camera.lat),
        'fade': _probeRound(_fade.value),
        'dissolve': _probeRound(_dissolve.value),
      });
      if (_probeEvents.length > 40) _probeEvents.removeAt(0);
    }
    final Map<String, Object?> snapshot = <String, Object?>{
      't': now.millisecondsSinceEpoch,
      'stage': _stage.name,
      'zoom': zoom == null ? null : _probeRound(zoom),
      'mapZoom': _probeRound(_mapSnapshot.zoom),
      'distance': _probeRound(camera.distance),
      'lat': _probeRound(camera.lat),
      'lon': _probeRound(camera.lon),
      'handoffZoom': model == null ? null : _probeRound(model.handoffZoom),
      'handoffDistance': model == null
          ? null
          : _probeRound(model.handoffDistance),
      'globeEnterZoom': model == null
          ? null
          : _probeRound(model.globeEnterZoom),
      'fitZoom': model == null ? null : _probeRound(model.fitZoom),
      'clarityZoom': model == null ? null : _probeRound(model.clarityZoom),
      'dissolve': _probeRound(_dissolve.value),
      'fade': _probeRound(_fade.value),
      'loadedMs': _loadedMs,
      'frameMs': _probeFrameMs == 0 ? null : _probeRound(_probeFrameMs),
      'frames': _probeFrames,
      'mapReady': _mapReady,
      'mapMounted': _mapMounted,
      'pendingFlat': _pendingFlat,
      'globeReady': _globeReady,
      'globeFailed': _globeFailed,
      'handoffs': _handoffCount,
      'tier': _tier.name,
      'dayTextureWidth': GlobeRenderer.dayTextureWidthFor(_tier),
      'dpr': _probeRound(MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0),
      'viewport': <double>[
        _probeRound(_viewport.width),
        _probeRound(_viewport.height),
      ],
      'active': widget.active,
      'events': List<Map<String, Object?>>.of(_probeEvents),
    };
    if (event == 'fadeSettled') {
      snapshot['timeline'] = List<Map<String, Object?>>.of(_probeTimeline);
    }
    if (event != null) {
      a7ProbeEvent(snapshot, event);
    } else {
      a7ProbePublish(snapshot);
    }
  }

  /// 淡出结束时把应用内逐帧时间线一并发布（交接窗口的真实帧率/单调性）。
  void _onProbeFadeStatus(AnimationStatus status) {
    if (!kA7ProbeEnabled || !_probeRecording) return;
    if (status != AnimationStatus.dismissed &&
        status != AnimationStatus.completed) {
      return;
    }
    Timer(const Duration(milliseconds: 120), () {
      if (!mounted || !_probeRecording) return;
      _probeRecording = false;
      a7ProbeTimeline(_probeTimeline);
      _publishProbe(event: 'fadeSettled', force: true);
    });
  }

  void _onProbeTick(Duration _) {
    final DateTime now = DateTime.now();
    final DateTime? last = _probeLastFrameAt;
    _probeLastFrameAt = now;
    _probeFrames += 1;
    if (last != null) {
      final double ms = now.difference(last).inMicroseconds / 1000.0;
      if (ms > 0 && ms < 250) {
        _probeFrameMs = _probeFrameMs == 0
            ? ms
            : _probeFrameMs * 0.9 + ms * 0.1;
      }
    }
    _publishProbe();
  }

  void _onProbeFadeTick() => _publishProbe();

  void _probeStartRecording() {
    if (!kA7ProbeEnabled) return;
    _probeRecording = true;
    _probeTimeline.clear();
  }

  void _fadeTo(double target) {
    if (!mounted) return;
    if (target <= 0) {
      _fade.animateBack(0, duration: _fade.duration);
    } else {
      _fade.animateTo(1, duration: _fade.duration);
    }
  }

  /// 任何用户交互都暂停自动旋转，且交互后不自动恢复（与参考一致）。
  void _pauseAutoRotate() {
    if (!_autoRotate) return;
    _autoRotate = false;
    _globe.autoRotate = false;
  }

  void _onGlobeChanged() {
    if (!mounted) return;
    final GlobeTransitionModel? model = _liveModel;
    if (model == null) return;
    if (_stage != GlobeStage.globe) return;
    final double zoom = _globeZoom(model);
    // 预演带内也暂停自动旋转，避免交接中心漂移。
    if (zoom >= model.globeEnterZoom) _pauseAutoRotate();
    if (!_mapMounted && zoom >= model.handoffZoom - _prewarmLead) {
      _mountMap(model, zoom);
    }
    _publishProbe();
  }

  // ---------------------------------------------------------------------------
  // 2D 挂载与交接
  // ---------------------------------------------------------------------------

  /// 挂载 2D 平台视图并按当前球体位姿立即定位（被地球盖住，不闪屏）。
  void _mountMap(GlobeTransitionModel model, double zoom) {
    if (_mapMounted) return;
    final GlobeCamera camera = _globe.camera;
    setState(() {
      _mapMounted = true;
      _jumpSeq += 1;
      _jump = MapJumpTarget(
        lat: camera.lat,
        lng: camera.lon,
        zoom: zoom.clamp(model.globeEnterZoom, 18.0),
        nonce: _jumpSeq,
      );
    });
  }

  /// 2D 就绪（样式 + 首帧）：若用户已越过阈值，补做交接。
  void _handleMapReady() {
    _readyFallback?.cancel();
    _mapReady = true;
    _publishProbe(event: 'mapReady', force: true);
    if (!mounted || !_pendingFlat) return;
    _completeHandoff();
  }

  /// 真正完成交接：同步 2D 相机到球体当前位姿，再淡出地球。
  void _completeHandoff() {
    final GlobeTransitionModel? model = _liveModel;
    if (model == null || _stage != GlobeStage.globe) return;
    final GlobeCamera camera = _globe.camera;
    final double zoom = model
        .zoomForDistance(camera.distance)
        .clamp(model.flatEnterZoom, 18.0);
    setState(() {
      _stage = GlobeStage.flat;
      _pendingFlat = false;
      _flatEnteredAt = DateTime.now();
      _jumpSeq += 1;
      _jump = MapJumpTarget(
        lat: camera.lat,
        lng: camera.lon,
        zoom: zoom,
        nonce: _jumpSeq,
      );
    });
    // 2D 期冻结溶解状态（退出时从 0 渐显，不瞬现空间层）。
    _dissolve.reset(0);
    _probeStartRecording();
    _fadeTo(0);
    _handoffCount += 1;
    _publishProbe(event: 'handoff', force: true);
  }

  /// 3D → 2D 请求：带冷却与就绪门槛；未就绪时保持地球并等待。
  void _returnToFlat({bool force = false}) {
    if (_stage != GlobeStage.globe) return;
    final GlobeTransitionModel? model = _liveModel;
    if (model == null) return;
    final DateTime now = DateTime.now();
    final DateTime? entered = _globeEnteredAt;
    if (!force &&
        entered != null &&
        now.difference(entered) < _enterFlatCooldown) {
      return;
    }
    final double zoom = _globeZoom(model);
    if (!_mapMounted) _mountMap(model, zoom);
    if (!_mapReady) {
      _pendingFlat = true;
      _readyFallback?.cancel();
      _readyFallback = Timer(const Duration(seconds: 9), () {
        if (!mounted || !_pendingFlat) return;
        // i18n-ignore: 调试日志
        debugPrint('[explore-globe] 2D 未在 9s 内就绪，按当前位姿交接（离线示意）');
        _completeHandoff();
      });
      return;
    }
    _completeHandoff();
  }

  /// 越过阈值判定：达到 handoff 且（累计滚轮 70px 或滚过 0.25 zoom 兜底）。
  void _requestFlatIfNeeded({
    required double zoom,
    required GlobeTransitionModel model,
  }) {
    if (_stage != GlobeStage.globe) return;
    if (zoom < model.handoffZoom) return;
    if (zoom >= model.handoffZoom + 0.25 ||
        _wheelAccum >= _wheelExitThreshold) {
      _wheelAccum = 0;
      _returnToFlat();
    }
  }

  void _handleCameraChanged(MapCameraSnapshot snapshot) {
    _mapSnapshot = snapshot;
    _publishProbe();
    final GlobeTransitionModel? model = _liveModel;
    if (model == null || !_globeReady || !widget.active) return;
    if (_stage != GlobeStage.flat) return;
    final DateTime now = DateTime.now();
    final DateTime? flatEntered = _flatEnteredAt;
    if (flatEntered != null && now.difference(flatEntered) < _leaveFlatLock) {
      return;
    }
    if (snapshot.zoom <= model.globeEnterZoom) {
      _enterGlobe(snapshot, model);
    }
  }

  /// 2D → 3D：按地图中心/缩放反算球体位姿，空间层从 0 渐显。
  void _enterGlobe(MapCameraSnapshot snapshot, GlobeTransitionModel model) {
    // 从 2D 缩回地球同样是用户交互：暂停自动旋转且不自动恢复。
    _pauseAutoRotate();
    _dissolve.reset(0);
    _globe.setPose(
      lat: snapshot.lat,
      lon: snapshot.lng,
      distance: model.distanceForZoom(snapshot.zoom),
    );
    setState(() {
      _stage = GlobeStage.globe;
      _globeEnteredAt = DateTime.now();
    });
    _probeStartRecording();
    _fadeTo(1);
    _publishProbe(event: 'enterGlobe', force: true);
  }

  // ---------------------------------------------------------------------------
  // 手势
  // ---------------------------------------------------------------------------

  void _handleGlobePointerDown() {
    if (!_globeOwnsGestures) return;
    _pauseAutoRotate();
    _scaleActive = true;
    final GlobeTransitionModel? model = _liveModel;
    if (model != null) _mountMap(model, _globeZoom(model));
  }

  void _handleGlobePointerUp() {
    if (!_scaleActive) return;
    _scaleActive = false;
    final GlobeTransitionModel? model = _liveModel;
    if (model == null || _stage != GlobeStage.globe) return;
    if (_globeZoom(model) >= model.handoffZoom) _returnToFlat();
  }

  void _onGlobeScroll(PointerScrollEvent event) {
    if (!_globeOwnsGestures) return;
    final double dy = event.scrollDelta.dy;
    if (dy == 0) return;
    _pauseAutoRotate();
    _globe.zoom(math.exp(dy * 0.0007));
    final GlobeTransitionModel? model = _liveModel;
    if (model == null) return;
    final double zoom = _globeZoom(model);
    if (!_mapMounted && zoom >= model.handoffZoom - _prewarmLead) {
      _mountMap(model, zoom);
    }
    // 滚轮累计（仅统计放大方向），320ms 窗口外重置。
    final DateTime now = DateTime.now();
    final DateTime? start = _wheelWindowStart;
    if (start == null || now.difference(start) > _wheelWindow) {
      _wheelWindowStart = now;
      _wheelAccum = 0;
    }
    if (dy < 0) _wheelAccum += -dy;
    _requestFlatIfNeeded(zoom: zoom, model: model);
  }

  void _resetGlobeCamera() {
    final GlobeTransitionModel? model = _liveModel;
    _globe.setPose(
      lat: CinematicGlobeTokens.cameraLat,
      lon: CinematicGlobeTokens.cameraLon,
      distance: model?.initialDistance ?? CinematicGlobeTokens.cameraDistance,
    );
    _dissolve.reset(1);
    _autoRotate = !_reduceMotion;
    _globe.autoRotate = _autoRotate;
    _userInteracted = false;
  }

  void _handleResetGlobal() {
    if (_stage == GlobeStage.globe) {
      _resetGlobeCamera();
    } else {
      widget.onResetGlobal();
    }
  }

  Map<String, String> _labelTexts(AppLocalizations l10n) => <String, String>{
    'asia': l10n.exploreGlobeLabelAsia,
    'europe': l10n.exploreGlobeLabelEurope,
    'africa': l10n.exploreGlobeLabelAfrica,
    'northAmerica': l10n.exploreGlobeLabelNorthAmerica,
    'southAmerica': l10n.exploreGlobeLabelSouthAmerica,
    'oceania': l10n.exploreGlobeLabelOceania,
    'antarctica': l10n.exploreGlobeLabelAntarctica,
    'pacific': l10n.exploreGlobeLabelPacific,
    'atlantic': l10n.exploreGlobeLabelAtlantic,
    'indian': l10n.exploreGlobeLabelIndian,
  };

  // ---------------------------------------------------------------------------
  // build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MapStyleSpec spec = MapStyleRegistry.resolve(theme: widget.theme);
    final TrailPalette palette = TrailPalette.forSpec(spec);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size next = Size(
          math.max(1, constraints.maxWidth),
          math.max(1, constraints.maxHeight),
        );
        if (next != _viewport) {
          _viewport = next;
          _cameraSeeded = false;
        }
        final double dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
        final GlobeTransitionModel model = GlobeTransitionModel(
          viewportHeight: next.height,
          viewportWidth: next.width,
          lat: _globe.camera.lat,
          devicePixelRatio: dpr,
          dayTextureWidth: GlobeRenderer.dayTextureWidthFor(_tier),
        );
        _model = model;
        if (!_cameraSeeded) {
          _cameraSeeded = true;
          // 首屏距离：保留 3.68，窄屏被整球适配拉远（frame 后再设，避免 build 内改状态）。
          final double initial = model.initialDistance;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _userInteracted || _stage != GlobeStage.globe) {
              return;
            }
            if ((_globe.camera.distance - initial).abs() > 0.01) {
              _globe.setPose(distance: initial);
            }
          });
        }
        // `disableAnimations`：不启 ticker，溶解直接映射目标值。
        if (_reduceMotion) {
          _dissolve.reset(model.spaceKeepFor(_globeZoom(model)));
        }
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: _mapMounted
                  ? TrailMap(
                      mode: TrailMapMode.explore,
                      theme: widget.theme,
                      routes: widget.routes,
                      landmarks: widget.landmarks,
                      shortPlaceLabels: widget.shortPlaceLabels,
                      pinLabels: widget.shortPlaceLabels,
                      pinMinZoom: model.handoffZoom,
                      onSelectPin: widget.onSelectPin,
                      completedRouteIds: widget.completedRouteIds,
                      selectedRouteId: widget.selectedRouteId,
                      focusTarget: widget.focusTarget,
                      focusBounds: widget.focusBounds,
                      onSelectRoute: widget.onSelectRoute,
                      onVisibleRoutesChange: widget.onVisibleRoutesChange,
                      onSelectedRouteAnchor: widget.onSelectedRouteAnchor,
                      onMapBackgroundTap: widget.onMapBackgroundTap,
                      compactControls: true,
                      showZoomControls: false,
                      controlsHidden: widget.controlsHidden,
                      onResetGlobal: _handleResetGlobal,
                      controlsInsets: widget.controlsInsets,
                      attributionBottomInset: widget.attributionBottomInset,
                      active: widget.active,
                      minZoom: 0.0,
                      onCameraChanged: _handleCameraChanged,
                      jumpTarget: _jump,
                      mapGesturesEnabled: !_globeOwnsGestures,
                      onMapReady: _handleMapReady,
                    )
                  : ColoredBox(color: palette.basemap),
            ),
            if (!_globeFailed)
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !_globeOwnsGestures || !_globeVisible,
                  child: AnimatedBuilder(
                    animation: _fade,
                    builder: (BuildContext context, Widget? child) {
                      final double opacity = _fade.value;
                      return Listener(
                        onPointerDown: (_) => _handleGlobePointerDown(),
                        onPointerUp: (_) => _handleGlobePointerUp(),
                        onPointerCancel: (_) => _scaleActive = false,
                        onPointerSignal: (PointerSignalEvent event) {
                          if (event is PointerScrollEvent) {
                            _onGlobeScroll(event);
                          }
                        },
                        child: GlobeScene(
                          controller: _globe,
                          lightingMode: _lighting,
                          transition: model,
                          dissolve: _dissolve,
                          textureTier: _tier,
                          animate:
                              widget.active &&
                              !_paused &&
                              _globeReady &&
                              opacity > 0.001 &&
                              _stage == GlobeStage.globe,
                          interactive: _globeOwnsGestures,
                          opacity: opacity,
                          labels: _labelTexts(l10n),
                          onLoaded: _handleGlobeLoaded,
                          onError: _handleGlobeError,
                        ),
                      );
                    },
                  ),
                ),
              ),
            if (_globeVisible)
              Positioned(
                left: 16,
                top: 60,
                child: IgnorePointer(
                  ignoring: !_globeOwnsGestures,
                  child: Opacity(
                    opacity: (_fade.value * 1.4 - 0.4).clamp(0.0, 1.0),
                    child: _LightingToggle(
                      tokens: tokens,
                      value: _lighting,
                      onChanged: (GlobeLightingMode mode) {
                        setState(() => _lighting = mode);
                      },
                    ),
                  ),
                ),
              ),
            // 骨架态（shader/纹理未就绪）不挂 Pin，否则卡片会悬在深空里。
            if (_globeVisible && _globeReady)
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !_globeOwnsGestures || _fade.value < 0.5,
                  child: _GlobePinLayer(
                    controller: _globe,
                    routes: widget.routes,
                    pinLabels: widget.shortPlaceLabels,
                    selectedRouteId: widget.selectedRouteId,
                    l10n: l10n,
                    onTap: (String routeId) {
                      _pauseAutoRotate();
                      widget.onSelectPin(routeId);
                    },
                  ),
                ),
              ),
            if (_globeVisible && _globeOwnsGestures)
              Positioned(
                right: widget.controlsInsets.right,
                bottom: widget.controlsInsets.bottom > 0
                    ? widget.controlsInsets.bottom
                    : 96,
                child: Opacity(
                  opacity: (_fade.value * 1.4 - 0.4).clamp(0.0, 1.0),
                  child: _GlobeResetButton(
                    tokens: tokens,
                    label: l10n.exploreGlobeBackToGlobal,
                    onTap: _resetGlobeCamera,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _handleGlobeLoaded() {
    if (!mounted) return;
    _loadedMs ??= DateTime.now().difference(_bootedAt).inMicroseconds / 1000.0;
    // 必须 setState：Pin 层与 GlobeScene.animate 都门控在 _globeReady 上，
    // 只改字段会让首屏一直停在「有球无 Pin、不旋转」直到下一次重建。
    setState(() => _globeReady = true);
    _publishProbe(event: 'globeLoaded', force: true);
    final GlobeTransitionModel? model = _liveModel;
    if (model == null || _stage != GlobeStage.flat) return;
    if (_mapSnapshot.zoom <= model.globeEnterZoom) {
      // 预热完成时用户已缩到全球：直接进入地球态（含整球尺度）。
      _enterGlobe(_mapSnapshot, model);
    }
  }

  /// 地球失败：不显示调试文字，同尺度切 2D；2D 不可用时由 TrailMap 走离线示意。
  void _handleGlobeError(Object error) {
    if (!mounted) return;
    // i18n-ignore: 调试日志
    debugPrint('[explore-globe] 地球加载失败，退化 2D: $error');
    final GlobeTransitionModel? model = _liveModel;
    final GlobeCamera camera = _globe.camera;
    final double zoom = model == null
        ? 3.0
        : model.zoomForDistance(camera.distance).clamp(0.0, 18.0);
    setState(() {
      _globeFailed = true;
      _globeReady = false;
      _stage = GlobeStage.flat;
      _mapMounted = true;
      _pendingFlat = false;
      _jumpSeq += 1;
      _jump = MapJumpTarget(
        lat: camera.lat,
        lng: camera.lon,
        zoom: zoom,
        nonce: _jumpSeq,
      );
    });
    _fadeTo(0);
    _publishProbe(event: 'globeError', force: true);
  }
}

/// 昼夜三态切换（日间 / 融合 / 夜间），默认融合；3D 深空浮层保持深色 token。
class _LightingToggle extends StatelessWidget {
  const _LightingToggle({
    required this.tokens,
    required this.value,
    required this.onChanged,
  });

  final DesignTokens tokens;
  final GlobeLightingMode value;
  final ValueChanged<GlobeLightingMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(GlobeLightingMode, String)> items =
        <(GlobeLightingMode, String)>[
          (GlobeLightingMode.day, l10n.exploreGlobeLightingDay),
          (GlobeLightingMode.fusion, l10n.exploreGlobeLightingFusion),
          (GlobeLightingMode.night, l10n.exploreGlobeLightingNight),
        ];
    return Semantics(
      label: l10n.exploreGlobeLightingLabel,
      container: true,
      child: Container(
        height: 32,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: tokens.bgSurface.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tokens.hairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final (GlobeLightingMode mode, String label) in items)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(mode),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: mode == value
                        ? tokens.inkPrimary.withValues(alpha: 0.10)
                        : const Color(0x00000000),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    label,
                    style: AppTextStyles.sans(
                      size: 11,
                      weight: mode == value ? FontWeight.w600 : FontWeight.w500,
                      color: mode == value
                          ? tokens.inkPrimary
                          : tokens.inkMuted,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GlobeResetButton extends StatelessWidget {
  const _GlobeResetButton({
    required this.tokens,
    required this.label,
    required this.onTap,
  });

  final DesignTokens tokens;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        key: const Key('explore-globe-reset'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: tokens.bgSurface.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            border: Border.all(color: tokens.hairline),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.12),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(LucideIcons.globe, size: 17, color: tokens.inkPrimary),
        ),
      ),
    );
  }
}

/// 3D 地球上的 Polaroid Pin 层（与 2D 共用版式、短名与聚类规则）。
///
/// - 投影：`GlobeProjection.project(latLonToVec3(中点))`；
/// - 可见性：全球态即显示（参考项目同款），靠 [clusterMapPins] 的 8 张上限控密度；
/// - 淡出：`smoothstep(facing, 0.16, 0.36)` + `occludedByEarth` 剔除；
/// - 聚类：屏幕空间 68px 贪心，上限 [kMapPin3DMaxVisible]（含选中）；
/// - 未选中卡片在有选中项时透明度 0.26（参考值）。
class _GlobePinLayer extends StatelessWidget {
  const _GlobePinLayer({
    required this.controller,
    required this.routes,
    required this.pinLabels,
    required this.selectedRouteId,
    required this.l10n,
    required this.onTap,
  });

  final GlobeController controller;
  final List<Route> routes;
  final Map<String, String> pinLabels;
  final String? selectedRouteId;
  final AppLocalizations l10n;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = Size(
          math.max(1, constraints.maxWidth),
          math.max(1, constraints.maxHeight),
        );
        return AnimatedBuilder(
          animation: controller,
          builder: (BuildContext context, Widget? child) {
            final GlobeCamera camera = controller.camera;
            final GlobeProjection projection = GlobeProjection(
              camera: camera,
              size: size,
            );
            final Map<String, Route> byId = <String, Route>{};
            final List<MapPinItem> items = <MapPinItem>[];
            for (final Route route in routes) {
              if (route.coordinates.isEmpty) continue;
              final LatLngPoint mid =
                  route.coordinates[route.coordinates.length ~/ 2];
              final Vec3 point = GlobeCamera.latLonToVec3(mid.lat, mid.lng);
              final bool selected = route.id == selectedRouteId;
              final Offset? offset = projection.project(point);
              if (offset == null) continue;
              // 顶部 92px 是昼夜切换/搜索等控件带，非选中卡不叠上去。
              if (!selected && offset.dy < 92) continue;
              byId[route.id] = route;
              items.add(
                MapPinItem(
                  routeId: route.id,
                  position: offset,
                  selected: selected,
                  hasCover: route.coverImage.isNotEmpty,
                  facing: projection.facing(point),
                  occluded: projection.occludedByEarth(point),
                ),
              );
            }
            final List<MapPinCluster> clusters = clusterMapPins(
              items,
              viewport: size,
              maxVisible: kMapPin3DMaxVisible,
              // 3D 卡片更高（叠卡 + 数量徽标），68px 会让卡片互相压住。
              radius: 92,
            );
            final bool hasSelection = selectedRouteId != null;
            return Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                // 低优先级先画，选中项最后画（置顶）。
                for (final MapPinCluster cluster in clusters.reversed)
                  _buildCluster(cluster, byId, hasSelection, size),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildCluster(
    MapPinCluster cluster,
    Map<String, Route> byId,
    bool hasSelection,
    Size size,
  ) {
    final MapPinItem lead = cluster.lead;
    final Route? route = byId[lead.routeId];
    if (route == null) return const SizedBox.shrink();
    final bool selected = cluster.hasSelected;
    final String name = pinLabelFor(
      placeLabel: pinLabels[route.id],
      routeName: route.name,
    );
    final double opacity =
        lead.horizonOpacity *
        mapPinDimOpacity(
          selected: selected,
          hasSelection: hasSelection,
          threeD: true,
        );
    // 卡片最宽 104（半宽 52）：贴边时推进视口，避免被裁掉一半。
    final double maxX = math.max(54.0, size.width - 54.0);
    return Positioned(
      left: cluster.position.dx.clamp(54.0, maxX),
      top: cluster.position.dy - (selected ? 10 : 7),
      child: FractionalTranslation(
        translation: const Offset(-0.5, -1),
        child: Transform.scale(
          scale: selected ? 1.08 : 1.0,
          alignment: Alignment.bottomCenter,
          child: RepaintBoundary(
            child: MapPinCard(
              label: name,
              // 簇卡的「N 条」由右上徽标承担，行内 meta 留空，避免同一张卡出现两次。
              meta: cluster.count > 1
                  ? ''
                  : l10n.mapPinDistance(formatPinKm(route.distanceKm)),
              countLabel: l10n.mapPinCount(cluster.count),
              count: cluster.count,
              selected: selected,
              opacity: opacity,
              imageAsset: route.coverImage,
              semanticsLabel: l10n.mapPinSemantics(name, cluster.count),
              onTap: () => onTap(lead.routeId),
            ),
          ),
        ),
      ),
    );
  }
}
