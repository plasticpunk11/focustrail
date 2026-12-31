import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/gestures.dart'
    show PointerScrollEvent, PointerSignalEvent;
import 'package:flutter/scheduler.dart' show SchedulerPhase, Ticker;
import 'package:flutter/widgets.dart' hide Route;
import 'package:kubai_icons/kubai_icons.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion_tokens.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/landmark.dart';
import '../../../domain/models/roam_place.dart';
import '../../../domain/models/route.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/map/map_pin_card.dart';
import '../../../shared/map/map_pin_layout.dart';
import '../../../shared/map/style_registry.dart';
import '../../../shared/map/trail_map.dart';
import 'a7_probe.dart';
import 'cinematic_tokens.dart';
import 'globe_adaptive_quality.dart';
import 'globe_controller.dart';
import 'globe_dissolve.dart';
import 'globe_env_probe.dart';
import 'globe_env_profile.dart';
import 'globe_labels.dart';
import 'globe_pixel_budget.dart';
import 'globe_projection.dart';
import 'globe_scene_engine_view.dart';
import 'globe_skeleton.dart' show GlobeLoadingPhase, GlobeSkeleton;
import 'globe_texture_tier.dart';
import 'globe_transition.dart';
import 'globe_webview.dart';

part 'explore_map_shell_widgets.dart';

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
/// - 地球管线/纹理失败 → 同尺度切 2D（或离线示意），不显示调试文字。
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
    this.roamPlaces = const <RoamPlace>[],
    this.roamPlaceLabels = const <String, String>{},
    this.selectedRoamPlaceId,
    this.onSelectRoamPlace,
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

  /// 漫游地点（仅 2D 平面高亮；3D 地球高亮为 M2b）。
  final List<RoamPlace> roamPlaces;
  final Map<String, String> roamPlaceLabels;
  final String? selectedRoamPlaceId;
  final ValueChanged<String>? onSelectRoamPlace;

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
  GlobeTextureTier _tier = GlobeTextureTier.medium;

  /// 3.4：环境探测结果与降级档位（软件渲染 → DPR 上限 1 + low 纹理档；
  /// 无 WebGL2 → 直接 2D）。
  GlobeEnvFallback _envFallback = GlobeEnvFallback.full;
  double _dprCap = kGlobeMaxDpr;
  bool _envForce2D = false;

  /// 3.3/3.5：纹理档的钉住覆盖（环境降级或自适应降级后本次会话不回升）。
  GlobeTextureTier? _tierOverride;
  GlobeQualityStage _qualityStage = GlobeQualityStage.full;

  /// 3.5：视口/DPR 变化后的纹理档重算防抖。
  Timer? _tierRecheck;
  Size? _tierSeenViewport;
  double _tierSeenDpr = 0;

  bool _globeReady = false;

  /// 开发期 Flutter Web 预览：用 iframe 嵌入参考地球（默认开启，仅 debug web）。
  /// iframe 超时/报错时置 false，回退 Flutter 原生地球。
  bool _useWebView = kExploreGlobeWebViewEnabled;
  int _webResetSeq = 0;
  int _webRestoreSeq = 0;
  GlobeWebViewReset? _webReset;
  GlobeWebViewRestore? _webRestore;

  bool get _webViewActive => _useWebView && kExploreGlobeWebViewEnabled;

  /// 首帧是否真的出图（`flutter_scene` 走 `onFirstFrame`）。未呈现前
  /// 不挂 Pin/标签，否则卡片会浮在黑屏上。
  bool _globePresented = false;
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

  /// 3D 场景的 ticker 门控（后台/不可见/未就绪/已淡出 → 0 fps）。
  bool _shouldTick(double opacity) => globeShouldTick(
    active: widget.active,
    paused: _paused,
    ready: _globeReady,
    opacity: opacity,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resolveEnvironment();
    _tier = _tierOverride ?? GlobeTextureTiers.detectTier();
    _globe = GlobeController(
      autoRotate: _autoRotate,
      camera: const GlobeCamera(
        lat: CinematicGlobeTokens.cameraLat,
        lon: CinematicGlobeTokens.cameraLon,
        distance: CinematicGlobeTokens.cameraDistance,
      ),
    );
    _globe.addListener(_onGlobeChanged);
    // 1.2：位姿走独立 `pose` 通知——拖动/惯性/自转只重算几何与交接判定，
    // 不再驱动 `ChangeNotifier` 语义监听者。
    _globe.pose.addListener(_onGlobeChanged);
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: widget.debugStartFlat || _envForce2D ? 0.0 : 1.0,
    );
    if (widget.debugStartFlat || _envForce2D) {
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

  /// 3.4：启动时一次环境探测（`EXPLORE_GLOBE_ENV_PROBE=false` 可关）。
  /// 无 WebGL2 直接 2D（复用既有退化形态）；软件渲染压 DPR 上限到 1 并
  /// 钉住 low 纹理档；不新增视觉分支。
  void _resolveEnvironment() {
    // WebView 预览直接承载参考地球，不套用原生引擎的软件渲染/无 WebGL2 退化。
    if (_webViewActive) return;
    if (!kExploreGlobeEnvProbe) return;
    final GlobeEnvironmentProfile profile = probeGlobeEnvironment();
    _envFallback = resolveGlobeEnvFallback(profile);
    switch (_envFallback) {
      case GlobeEnvFallback.full:
        break;
      case GlobeEnvFallback.reduced:
        _dprCap = kGlobeReducedDprCap;
        _tierOverride = GlobeTextureTier.low;
        break;
      case GlobeEnvFallback.flat2D:
        _envForce2D = true;
        break;
    }
    if (_envFallback != GlobeEnvFallback.full) {
      // i18n-ignore: 调试日志
      debugPrint('[explore-globe] 环境探测: $profile → ${_envFallback.name}');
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
    // 选中路线/漫游地点即暂停自动旋转（参考：有选中时 autoRotate=false）。
    if ((widget.selectedRouteId != null ||
            widget.selectedRoamPlaceId != null) &&
        _autoRotate) {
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
    _globe.pose.removeListener(_onGlobeChanged);
    _tierRecheck?.cancel();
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
      'globePresented': _globePresented,
      'globeFailed': _globeFailed,
      'handoffs': _handoffCount,
      'tier': _tier.name,
      'tierOverride': _tierOverride?.name,
      'envFallback': _envFallback.name,
      'qualityStage': _qualityStage.name,
      'dprCap': _probeRound(_dprCap),
      'dayTextureWidth': GlobeTextureTiers.dayTextureWidthFor(_tier),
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
    if (_webViewActive &&
        mounted &&
        WidgetsBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      setState(() {});
    }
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
      if (_webViewActive) {
        _webRestoreSeq += 1;
        _webRestore = GlobeWebViewRestore(
          lat: snapshot.lat,
          lon: snapshot.lng,
          zoomMl: snapshot.zoom,
          token: _webRestoreSeq,
        );
      }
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
    if (_webViewActive && mounted) {
      final GlobeTransitionModel target =
          (model ??
                  const GlobeTransitionModel(
                    viewportHeight: 700,
                    lat: CinematicGlobeTokens.cameraLat,
                  ))
              .copyWithLat(CinematicGlobeTokens.cameraLat);
      _webResetSeq += 1;
      _webReset = GlobeWebViewReset(
        lat: CinematicGlobeTokens.cameraLat,
        lon: CinematicGlobeTokens.cameraLon,
        zoomMl: target.zoomForDistance(
          model?.initialDistance ?? CinematicGlobeTokens.cameraDistance,
        ),
        token: _webResetSeq,
      );
      setState(() {});
    }
  }

  void _handleResetGlobal() {
    if (_stage == GlobeStage.globe) {
      _resetGlobeCamera();
    } else {
      widget.onResetGlobal();
    }
  }

  Map<String, String> _labelTexts(AppLocalizations l10n) {
    // 1.2：文案 Map 只在语言实例变化时重建（原先每次壳层 build 都是新
    // Map，令标签 painter 的 `shouldRepaint` 恒真）。
    final Map<String, String>? cached = _labelsCache;
    if (cached != null && identical(_labelsCacheL10n, l10n)) return cached;
    final Map<String, String> next = <String, String>{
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
    _labelsCache = next;
    _labelsCacheL10n = l10n;
    return next;
  }

  Map<String, String>? _labelsCache;
  AppLocalizations? _labelsCacheL10n;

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
        // 3.5：视口/DPR 变化后（防抖）重算纹理档——不能只信 initState 的 detectTier。
        _trackViewportForTier(next, dpr);
        final GlobeTransitionModel model = GlobeTransitionModel(
          viewportHeight: next.height,
          viewportWidth: next.width,
          lat: _globe.camera.lat,
          devicePixelRatio: dpr,
          dayTextureWidth: GlobeTextureTiers.dayTextureWidthFor(_tier),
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
                      roamPlaces: widget.roamPlaces,
                      roamPlaceLabels: widget.roamPlaceLabels,
                      selectedRoamPlaceId: widget.selectedRoamPlaceId,
                      onSelectRoamPlace: widget.onSelectRoamPlace,
                    )
                  : ColoredBox(color: palette.basemap),
            ),
            if (!_globeFailed && !widget.debugStartFlat && !_envForce2D)
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !_globeOwnsGestures || !_globeVisible,
                  child: AnimatedBuilder(
                    animation: _fade,
                    builder: (BuildContext context, Widget? child) {
                      final double opacity = _fade.value;
                      if (_webViewActive) {
                        return _buildWebViewGlobe(l10n: l10n, opacity: opacity);
                      }
                      return Listener(
                        onPointerDown: (_) => _handleGlobePointerDown(),
                        onPointerUp: (_) => _handleGlobePointerUp(),
                        onPointerCancel: (_) => _scaleActive = false,
                        onPointerSignal: (PointerSignalEvent event) {
                          if (event is PointerScrollEvent) {
                            _onGlobeScroll(event);
                          }
                        },
                        child: GlobeSceneEngineView(
                          controller: _globe,
                          lightingMode: GlobeLightingMode.fusion,
                          textureTier: _tier,
                          dprCap: _dprCap,
                          animate: _shouldTick(opacity),
                          interactive: _globeOwnsGestures,
                          opacity: opacity,
                          // 1.6：减少动效时冻结时间（云/极光/星闪停在同一相位）。
                          frozenTime: _reduceMotion ? 0.0 : null,
                          renderOnDemand: kExploreGlobeOnDemand,
                          labels: _labelTexts(l10n),
                          onLoaded: _handleGlobeLoaded,
                          onFirstFrame: _handleGlobeFirstFrame,
                          onError: _handleGlobeError,
                          onTierDowngrade: _handleQualityTierDowngrade,
                          onPerformanceFallback: _handlePerformanceFallback,
                          onQualityEvent: _handleQualityEvent,
                          loadingLabelBuilder: (GlobeLoadingPhase phase) =>
                              switch (phase) {
                                GlobeLoadingPhase.preparing =>
                                  l10n.exploreGlobeLoadingPreparing,
                                GlobeLoadingPhase.compilingPipelines =>
                                  l10n.exploreGlobeLoadingCompiling,
                              },
                        ),
                      );
                    },
                  ),
                ),
              ),
            // 骨架态（shader/纹理未就绪）不挂 Pin，否则卡片会悬在深空里。
            if (_globeVisible && _globeReady && _globePresented)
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
            if (_globeVisible && _globeOwnsGestures && _globePresented)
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

  /// 开发期 Web 预览：参考地球 iframe + Flutter 标签/骨架覆盖层。
  ///
  /// iframe 自己处理拖拽/缩放/自动旋转，相机位姿经 postMessage 回传给
  /// `_globe`，标签/Pin/2D 交接沿用既有状态机；iframe 不可用时回退原生地球。
  Widget _buildWebViewGlobe({
    required AppLocalizations l10n,
    required double opacity,
  }) {
    final bool visible = opacity > 0.001;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        GlobeWebView(
          opacity: opacity,
          visible: visible,
          paused: !widget.active || _paused || !visible,
          interactive: _globeOwnsGestures && opacity > 0.5,
          autoRotate: _autoRotate,
          reset: _webReset,
          restorePose: _webRestore,
          onReady: _handleWebViewReady,
          onPose: _handleWebViewPose,
          onPreload2D: _handleWebViewPreload2D,
          onEnter2D: _handleWebViewEnter2D,
          onUserInteract: _pauseAutoRotate,
          onFallback: _handleWebViewFallback,
        ),
        if (_globePresented && visible)
          GlobeLabelLayer(
            controller: _globe,
            labels: _labelTexts(l10n),
            opacity: opacity,
          ),
        if (!_globePresented && visible)
          Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: ColoredBox(
              color: const Color(0xFF040811),
              child: GlobeSkeleton(label: l10n.exploreGlobeLoadingPreparing),
            ),
          ),
      ],
    );
  }

  void _handleWebViewReady() {
    if (!mounted || !_webViewActive) return;
    _loadedMs ??= DateTime.now().difference(_bootedAt).inMicroseconds / 1000.0;
    final GlobeTransitionModel? model = _model;
    final GlobeCamera camera = _globe.camera;
    setState(() {
      _globeReady = true;
      _globePresented = true;
      if (model != null) {
        _webRestoreSeq += 1;
        _webRestore = GlobeWebViewRestore(
          lat: camera.lat,
          lon: camera.lon,
          zoomMl: model.zoomForDistance(camera.distance),
          token: _webRestoreSeq,
        );
      }
    });
    _publishProbe(event: 'globeLoaded', force: true);
    _publishProbe(event: 'globeFirstFrame', force: true);
    if (model == null || _stage != GlobeStage.flat) return;
    if (_mapSnapshot.zoom <= model.globeEnterZoom) {
      _enterGlobe(_mapSnapshot, model);
    }
  }

  void _handleWebViewPose(GlobeWebViewPose pose) {
    if (!mounted || !_webViewActive) return;
    final GlobeTransitionModel? base = _model;
    if (base == null) return;
    final GlobeTransitionModel model = base.copyWithLat(pose.lat);
    _globe.setPose(
      lat: pose.lat,
      lon: pose.lon,
      distance: model.distanceForZoom(pose.zoomMl),
    );
  }

  void _handleWebViewPreload2D(GlobeWebViewPose pose) {
    if (!mounted || !_webViewActive || _stage != GlobeStage.globe) return;
    final GlobeTransitionModel? base = _model;
    if (base == null) return;
    final GlobeTransitionModel model = base.copyWithLat(pose.lat);
    _globe.setPose(
      lat: pose.lat,
      lon: pose.lon,
      distance: model.distanceForZoom(pose.zoomMl),
    );
    _mountMap(model, pose.zoomMl);
  }

  void _handleWebViewEnter2D(GlobeWebViewPose pose) {
    if (!mounted || !_webViewActive || _stage != GlobeStage.globe) return;
    final GlobeTransitionModel? base = _model;
    if (base == null) return;
    final GlobeTransitionModel model = base.copyWithLat(pose.lat);
    _globe.setPose(
      lat: pose.lat,
      lon: pose.lon,
      distance: model.distanceForZoom(pose.zoomMl),
    );
    _mountMap(model, pose.zoomMl);
    _returnToFlat(force: true);
  }

  void _handleWebViewFallback() {
    if (!mounted || !_useWebView) return;
    // i18n-ignore: 调试日志
    debugPrint('[explore-globe] WebView 预览不可用，回退原生地球');
    setState(() {
      _useWebView = false;
      _globeReady = false;
      _globePresented = false;
      _webReset = null;
      _webRestore = null;
    });
  }

  void _handleGlobeLoaded() {
    if (!mounted) return;
    _loadedMs ??= DateTime.now().difference(_bootedAt).inMicroseconds / 1000.0;
    // 必须 setState：Pin 层与场景 animate 都门控在 _globeReady 上，
    // 只改字段会让首屏一直停在「有球无 Pin、不旋转」直到下一次重建。
    setState(() {
      _globeReady = true;
    });
    _publishProbe(event: 'globeLoaded', force: true);
    final GlobeTransitionModel? model = _liveModel;
    if (model == null || _stage != GlobeStage.flat) return;
    if (_mapSnapshot.zoom <= model.globeEnterZoom) {
      // 预热完成时用户已缩到全球：直接进入地球态（含整球尺度）。
      _enterGlobe(_mapSnapshot, model);
    }
  }

  /// `flutter_scene` 首帧真的画出来了：此时才允许 Pin/标签/复位按钮出现。
  void _handleGlobeFirstFrame() {
    if (!mounted || _globePresented) return;
    setState(() => _globePresented = true);
    _publishProbe(event: 'globeFirstFrame', force: true);
  }

  /// 地球失败：不显示调试文字，同尺度切 2D；2D 不可用时由 TrailMap 走离线示意。
  void _handleGlobeError(Object error) {
    if (!mounted) return;
    // i18n-ignore: 调试日志
    debugPrint('[explore-globe] 地球加载失败，退化 2D: $error');
    _degradeToFlat();
    _publishProbe(event: 'globeError', force: true);
  }

  /// 3.4：退化 2D 的统一形态（加载失败与极低帧率兜底共用）。
  void _degradeToFlat() {
    final GlobeTransitionModel? model = _liveModel;
    final GlobeCamera camera = _globe.camera;
    final double zoom = model == null
        ? 3.0
        : model.zoomForDistance(camera.distance).clamp(0.0, 18.0);
    setState(() {
      _globeFailed = true;
      _globeReady = false;
      _globePresented = false;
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
  }

  /// 3.5（P15）：视口/DPR 变化后（防抖）重算纹理档。
  ///
  /// 首次观测只记录基线（避免启动时与 `detectTier` 比出一次无意义重建）；
  /// 变化后等 [GlobeTextureTiers.tierRecheckDelay] 再重算，停下才换一次。
  /// 换档会重建引擎（同进程 `scene3d` 管线缓存复用），骨架重新盖住并等
  /// 新引擎首帧后恢复 Pin/标签。
  void _trackViewportForTier(Size size, double dpr) {
    if (_webViewActive) return;
    final Size? seen = _tierSeenViewport;
    if (seen == null) {
      _tierSeenViewport = size;
      _tierSeenDpr = dpr;
      return;
    }
    if (size == seen && dpr == _tierSeenDpr) return;
    _tierSeenViewport = size;
    _tierSeenDpr = dpr;
    _tierRecheck?.cancel();
    _tierRecheck = Timer(GlobeTextureTiers.tierRecheckDelay, () {
      if (!mounted) return;
      final GlobeTextureTier? nextTier = GlobeTextureTiers.nextTierForViewport(
        current: _tier,
        logicalSize: size,
        devicePixelRatio: dpr,
        platform: defaultTargetPlatform,
        isWeb: kIsWeb,
        override: _tierOverride,
      );
      if (nextTier == null) return;
      setState(() {
        _tier = nextTier;
        _globePresented = false;
        _qualityStage = GlobeQualityStage.full;
      });
    });
  }

  /// 3.3：自适应质量最后档——纹理档落 low 并钉住（本次会话不再回升）。
  void _handleQualityTierDowngrade() {
    if (_tier == GlobeTextureTier.low) return;
    // i18n-ignore: 调试日志
    debugPrint('[explore-globe] 自适应降级：纹理档 → low');
    setState(() {
      _tierOverride = GlobeTextureTier.low;
      _tier = GlobeTextureTier.low;
      _globePresented = false;
      _qualityStage = GlobeQualityStage.full;
    });
  }

  void _handleQualityEvent(GlobeQualityEvent event) {
    _qualityStage = event.to;
    _publishProbe(event: 'globeQuality', force: true);
  }

  /// 3.4：最低档仍持续低帧率——退回 2D（复用失败退化形态）。
  void _handlePerformanceFallback() {
    if (!mounted || _globeFailed) return;
    // i18n-ignore: 调试日志
    debugPrint('[explore-globe] 持续低帧率，退化 2D');
    _degradeToFlat();
    _publishProbe(event: 'globeFallback', force: true);
  }
}
