import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart';

import 'globe_adaptive_quality.dart';
import 'globe_controller.dart';
import 'globe_gesture.dart';
import 'globe_labels.dart';
import 'globe_pixel_budget.dart';
import 'globe_scene_engine.dart';
import 'globe_skeleton.dart';
import 'globe_texture_tier.dart';

/// Web 呈现方式开关：默认 `dom`（2.5 起 `ScenePresentation.domCanvas`，
/// `<canvas>` 直通，省一次全帧拷贝）；`--dart-define=EXPLORE_GLOBE_PRESENTATION=flutter`
/// 回退到 `flutterCanvas`（与旧截图工具链一致）。
const String kExploreGlobePresentation = String.fromEnvironment(
  'EXPLORE_GLOBE_PRESENTATION',
  defaultValue: 'dom',
);

/// 按需渲染开关（1.6 / P14）：默认开；`--dart-define=EXPLORE_GLOBE_ON_DEMAND=false`
/// 回退到连续出帧（B6 行为）。
const bool kExploreGlobeOnDemand = bool.fromEnvironment(
  'EXPLORE_GLOBE_ON_DEMAND',
  defaultValue: true,
);

/// 2.4 core-first 渐进揭幕开关：默认开；`--dart-define=EXPLORE_GLOBE_PROGRESSIVE=false`
/// 回退到「全部层就绪后一次揭幕」（B6 行为）。
const bool kExploreGlobeProgressiveReveal = bool.fromEnvironment(
  'EXPLORE_GLOBE_PROGRESSIVE',
  defaultValue: true,
);

/// 2.4：首帧后其余层的管线预编译分片预算（`Scene.warmUp` 的 `sliceBudget`）。
const Duration kExploreGlobeDeferredSlice = Duration(milliseconds: 8);

/// 2.6：骨架态阶段文案（壳层按 l10n 提供；POC/无本地化上下文时可空）。
typedef GlobeLoadingLabelBuilder = String Function(GlobeLoadingPhase phase);

/// 由开关字符串解析呈现方式（纯函数，便于 L0 测试与 POC 复用）。
ScenePresentation globeScenePresentation([
  String mode = kExploreGlobePresentation,
]) => mode.trim().toLowerCase() == 'dom'
    ? ScenePresentation.domCanvas
    : ScenePresentation.flutterCanvas;

/// 3D 地球视图：把 [GlobeSceneEngine] 的 `Scene` 交给 `SceneView`，
/// 并负责加载/错误态、DPR 上限 2、warmUp 与生命周期。
///
/// 输入沿用 `GlobeController` / `GlobeLightingMode` / `GlobeTextureTier` /
/// `animate` / `opacity`。图层/光照/太阳变化原地更新材质与节点可见性，
/// 不重新加载场景（供 POC 状态切换与后续交互复用）。
///
/// B5：拖动/双指缩放走 [GlobeGestureTracker]，大洲/大洋标签用
/// [GlobeLabelLayer] 叠在 `SceneView` 之上，
/// 层级固定为「场景 → 标签 →（壳层）Pin 卡」。
class GlobeSceneEngineView extends StatefulWidget {
  const GlobeSceneEngineView({
    super.key,
    required this.controller,
    this.lightingMode = GlobeLightingMode.fusion,
    this.textureTier = GlobeTextureTier.medium,
    this.animate = true,
    this.interactive = false,
    this.opacity = 1.0,
    this.showLabels = true,
    this.labels = const <String, String>{},
    this.frozenTime,
    this.showClouds = true,
    this.showAurora = true,
    this.showRings = true,
    this.showSpace = true,
    this.showBloom = true,
    this.showVignette = true,
    this.showStars = true,
    this.showMeteors = true,
    this.showBorders = true,
    this.showDust = true,
    this.renderOnDemand = false,
    this.progressiveReveal = kExploreGlobeProgressiveReveal,
    this.useCloudMap = kExploreGlobeCloudMap,
    this.useSpaceMap = kExploreGlobeSpaceMap,
    this.onLoaded,
    this.onFirstFrame,
    this.onLayersReady,
    this.onFrame,
    this.onLoadStage,
    this.onError,
    this.loadingLabelBuilder,
    this.debugSpaceFirst = false,
    this.dprCap = kGlobeMaxDpr,
    this.pixelBudget = kExploreGlobePixelBudget,
    this.dynamicInteractionScale = kExploreGlobeInteractionScale,
    this.adaptiveQuality = kExploreGlobeAdaptiveQuality,
    this.onTierDowngrade,
    this.onPerformanceFallback,
    this.onQualityEvent,
  });

  final GlobeController controller;
  final GlobeLightingMode lightingMode;
  final GlobeTextureTier textureTier;
  final bool animate;

  /// 是否接收拖动/双指缩放手势（地球态为 true，交接完成后由壳层关闭）。
  final bool interactive;
  final double opacity;

  /// 大洲/大洋标签（默认开；文案由壳层按当前语言传入）。
  final bool showLabels;
  final Map<String, String> labels;

  /// QA/对拍用：固定时间（秒）；null 时跟随 elapsed。
  final double? frozenTime;
  final bool showClouds;
  final bool showAurora;
  final bool showRings;
  final bool showSpace;
  final bool showBloom;
  final bool showVignette;
  final bool showStars;
  final bool showMeteors;
  final bool showBorders;
  final bool showDust;

  /// 按需渲染（1.6 / P14）：`SceneRenderMode.onDemand`，位姿变化时
  /// `requestFrame()` 唤醒，相机静止后 ticker 自动睡眠（0 fps）。
  /// POC/对拍入口保持默认 `false`（连续出帧，与 B6 基线可比）。
  final bool renderOnDemand;

  /// 2.4 core-first：true 时先建核心层（地球/云/双层大气/深空）揭幕，
  /// 其余层（极光/行星带/尘粒/星场/流星/国界）在首帧后分帧补齐。
  final bool progressiveReveal;

  /// 2.2：云层是否使用烘焙云图（默认 `kExploreGlobeCloudMap`）；
  /// false 时换回程序化 fbm 材质（POC `?cloudmap=0` 做同构建 A/B）。
  final bool useCloudMap;

  /// 2.1：深空是否使用烘焙静态色场（默认 `kExploreGlobeSpaceMap`）；
  /// false 时换回程序化 fbm 深空材质（POC `?spacemap=0` 做同构建 A/B）。
  final bool useSpaceMap;
  final VoidCallback? onLoaded;

  /// 首个 `onTick` 后触发（POC 首帧信号）。
  final VoidCallback? onFirstFrame;

  /// 2.4：延后层阶段结束（已挂进场景；失败也会触发，避免等待方悬挂）。
  final VoidCallback? onLayersReady;

  /// 每帧触发，参数为累计帧数（POC 状态切换后等待新帧）。
  final ValueChanged<int>? onFrame;

  /// 加载阶段耗时（毫秒），用于 POC 冷启动分段计时；产品不传。
  final void Function(String stage, int ms)? onLoadStage;
  final ValueChanged<Object>? onError;

  /// 2.6：骨架态阶段文案（产品壳层按 l10n 传入）；null 时骨架只显示进度。
  final GlobeLoadingLabelBuilder? loadingLabelBuilder;

  /// P05 诊断（仅 POC）：true 时把深空 `renderOrder` 覆写为 -1，复现「深空
  /// 先画」的旧顺序做同构建对照；产品不传。
  final bool debugSpaceFirst;

  /// 3.1：设备像素比上限（默认 [kGlobeMaxDpr]=2；环境探测判定软件渲染时
  /// 壳层传 [kGlobeReducedDprCap]=1）。
  final double dprCap;

  /// 3.1：物理像素预算（默认 [kExploreGlobePixelBudget]；≤0 关闭预算）。
  final double pixelBudget;

  /// 3.2：交互期动态分辨率（默认 [kExploreGlobeInteractionScale]）。
  final bool dynamicInteractionScale;

  /// 3.3：自适应质量（默认 [kExploreGlobeAdaptiveQuality]）。
  final bool adaptiveQuality;

  /// 3.3：自适应降到 `lowTier` 时回调——壳层落 low 档并重建引擎。
  final VoidCallback? onTierDowngrade;

  /// 3.4：最低档仍持续低帧率时回调——壳层退化 2D。
  final VoidCallback? onPerformanceFallback;

  /// 3.3：质量档变化事件（诊断/探针）。
  final ValueChanged<GlobeQualityEvent>? onQualityEvent;

  @override
  State<GlobeSceneEngineView> createState() => _GlobeSceneEngineViewState();
}

class _GlobeSceneEngineViewState extends State<GlobeSceneEngineView> {
  GlobeSceneEngine _engine = GlobeSceneEngine();
  final GlobeGestureTracker _gesture = GlobeGestureTracker();
  final SceneViewController _sceneController = SceneViewController();
  GlobeTextureTier? _loadedTier;
  bool _ready = false;
  Object? _error;
  int _loadGeneration = 0;
  int _frameCount = 0;
  bool _firstFrameSignaled = false;
  bool _presented = false;
  bool _deferredStarted = false;
  bool _layersReady = false;
  double _lastSunLat = double.nan;
  double _lastSunAngle = double.nan;

  /// 3.2/3.3：交互期动态分辨率与自适应质量的单调时钟（墙钟）。
  final Stopwatch _clock = Stopwatch()..start();
  late final GlobeInteractionScale _interactionScale = GlobeInteractionScale(
    onChanged: _handleInteractionScaleChanged,
  );
  late GlobeAdaptiveQuality _quality;

  /// 2.6：骨架态加载阶段与 `SceneView.onWarmUpProgress` 的确定进度。
  GlobeLoadingPhase _loadingPhase = GlobeLoadingPhase.preparing;
  double? _warmUpProgress;

  @override
  void initState() {
    super.initState();
    widget.controller.pose.addListener(_onPoseChanged);
    widget.controller.interaction.addListener(_onGlobeInteraction);
    _load();
  }

  /// 位姿变化（拖动/惯性/自转/缩放）→ 按需渲染下请求出帧。
  void _onPoseChanged() {
    if (widget.renderOnDemand) _sceneController.requestFrame();
  }

  /// 3.2：交互输入（拖动/缩放/滚轮）→ 交互期临时降内部渲染比例。
  void _onGlobeInteraction() {
    if (!widget.dynamicInteractionScale) return;
    _interactionScale.noteInteraction();
  }

  void _handleInteractionScaleChanged() {
    if (mounted) setState(() {});
  }

  /// 3.3：每个引擎/纹理档一套自适应控制器（low 档时 `maxStage` 收到
  /// `reducedLayers`，因为纹理档已无法再降）。
  GlobeAdaptiveQuality _createQuality() {
    return GlobeAdaptiveQuality(
      maxStage: widget.textureTier == GlobeTextureTier.low
          ? GlobeQualityStage.reducedLayers
          : GlobeQualityStage.lowTier,
      onEvent: _handleQualityEvent,
    );
  }

  Future<void> _load() async {
    final int generation = ++_loadGeneration;
    final GlobeTextureTier tier = widget.textureTier;
    if (_loadedTier != null && _loadedTier != tier) {
      _engine.dispose();
      _engine = GlobeSceneEngine();
    }
    _loadedTier = tier;
    _quality = _createQuality();
    _firstFrameSignaled = false;
    _presented = false;
    _deferredStarted = false;
    _layersReady = false;
    _loadingPhase = GlobeLoadingPhase.preparing;
    _warmUpProgress = null;
    try {
      if (widget.progressiveReveal) {
        // 2.4 core-first：只加载核心层，`SceneView.warmUp` 只需编译核心管线
        // 就能揭幕；其余层在首帧后由 [_startDeferredLoad] 补齐。
        await _engine.loadCore(
          tier: tier,
          lightingMode: widget.lightingMode,
          showClouds: widget.showClouds,
          showAurora: widget.showAurora,
          showRings: widget.showRings,
          showSpace: widget.showSpace,
          showBloom: widget.showBloom,
          showStars: widget.showStars,
          showMeteors: widget.showMeteors,
          showBorders: widget.showBorders,
          showDust: widget.showDust,
          camera: widget.controller.camera,
          useCloudMap: widget.useCloudMap,
          useSpaceMap: widget.useSpaceMap,
          onLoadStage: _handleLoadStage,
        );
      } else {
        await _engine.load(
          tier: tier,
          lightingMode: widget.lightingMode,
          showClouds: widget.showClouds,
          showAurora: widget.showAurora,
          showRings: widget.showRings,
          showSpace: widget.showSpace,
          showBloom: widget.showBloom,
          showStars: widget.showStars,
          showMeteors: widget.showMeteors,
          showBorders: widget.showBorders,
          showDust: widget.showDust,
          camera: widget.controller.camera,
          useCloudMap: widget.useCloudMap,
          useSpaceMap: widget.useSpaceMap,
          onLoadStage: _handleLoadStage,
        );
      }
      if (!mounted || generation != _loadGeneration) return;
      _applyWidgetState();
      setState(() {
        _ready = true;
        _error = null;
      });
      widget.onLoaded?.call();
      if (!widget.progressiveReveal) {
        // 全量路径：加载完成即全层就绪。
        _layersReady = true;
        widget.onLayersReady?.call();
      }
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _ready = false;
        _error = e;
      });
      widget.onError?.call(e);
    }
  }

  /// 2.4：首帧之后在下一帧开始时补齐延后层（不占揭幕前的等待）。
  void _scheduleDeferredLoad() {
    if (!widget.progressiveReveal || _deferredStarted || _layersReady) return;
    _deferredStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startDeferredLoad();
    });
  }

  Future<void> _startDeferredLoad() async {
    final int generation = _loadGeneration;
    try {
      await _engine.loadDeferred(
        sliceBudget: kExploreGlobeDeferredSlice,
        onLoadStage: _handleLoadStage,
      );
      if (!mounted || generation != _loadGeneration) return;
      if (_engine.deferredLoaded) _applyWidgetState();
    } catch (e) {
      if (generation == _loadGeneration) {
        developer.log('deferred layers failed: $e', name: 'globe-deferred');
      }
    }
    if (!mounted || generation != _loadGeneration) return;
    _layersReady = true;
    widget.onLayersReady?.call();
  }

  /// 2.6：转发阶段打点给调用方（POC 冷启动分段），只在未揭幕时刷新骨架。
  void _handleLoadStage(String stage, int ms) {
    widget.onLoadStage?.call(stage, ms);
  }

  /// 2.6：`SceneView.warmUp` 的管线编译进度 -> 骨架确定进度条。
  /// 阶段切换立即刷新，同阶段内进度变化 >1% 才 setState，避免每完成一条
  /// 管线就重建一帧。
  void _handleWarmUpProgress(double fraction, bool done) {
    if (!mounted || _presented) return;
    final double? prev = _warmUpProgress;
    final bool phaseChanged =
        _loadingPhase != GlobeLoadingPhase.compilingPipelines;
    if (!phaseChanged &&
        prev != null &&
        (fraction - prev).abs() < 0.01 &&
        !done) {
      return;
    }
    setState(() {
      _loadingPhase = GlobeLoadingPhase.compilingPipelines;
      _warmUpProgress = fraction;
    });
  }

  String? _loadingLabel() {
    final GlobeLoadingLabelBuilder? builder = widget.loadingLabelBuilder;
    if (builder == null) return null;
    return builder(_loadingPhase);
  }

  void _applyWidgetState() {
    if (!_engine.loaded) return;
    _engine
      ..setLightingMode(widget.lightingMode)
      ..setBloom(widget.showBloom)
      ..setVignette(widget.showVignette);
    _applyQualityToEngine();
    if (widget.debugSpaceFirst) _engine.setSpaceRenderOrder(-1);
    _syncSun(widget.controller.camera);
  }

  /// 3.3：把当前质量档落到引擎——抗锯齿（第一档）与非核心层可见性（第三档）。
  ///
  /// 图层可见性始终以 widget 声明为基线，再用质量档叠乘，避免降级/恢复
  /// 与壳层的 show* 开关互相覆盖。renderScale（第二档）在 build 的
  /// pixelRatio 上体现，纹理档（第四档）由壳层重建引擎。
  void _applyQualityToEngine() {
    if (!_engine.loaded) return;
    final bool reduceLayers =
        _quality.stage.index >= GlobeQualityStage.reducedLayers.index;
    _engine.setAntiAliasing(_quality.stage == GlobeQualityStage.full);
    _engine.setLayerVisibility(
      clouds: widget.showClouds,
      aurora: widget.showAurora && !reduceLayers,
      rings: widget.showRings && !reduceLayers,
      space: widget.showSpace,
      stars: widget.showStars && !reduceLayers,
      meteors: widget.showMeteors && !reduceLayers,
      borders: widget.showBorders && !reduceLayers,
      dust: widget.showDust && !reduceLayers,
    );
  }

  /// 3.3：质量档对应的 renderScale 乘数。
  double get _qualityRenderScale =>
      _quality.stage.index >= GlobeQualityStage.scaled.index
      ? kGlobeAdaptiveRenderScale
      : 1.0;

  /// 3.3：质量档变化（降级/恢复/极低帧率兜底）。
  void _handleQualityEvent(GlobeQualityEvent event) {
    if (!mounted) return;
    developer.log(
      'quality ${event.kind.name}: ${event.from.name} -> ${event.to.name} '
      '(${event.frameMs.toStringAsFixed(1)} ms)',
      name: 'globe-quality',
    );
    widget.onQualityEvent?.call(event);
    if (event.kind == GlobeQualityEventKind.fallback) {
      widget.onPerformanceFallback?.call();
      return;
    }
    if (event.kind == GlobeQualityEventKind.degrade &&
        event.to == GlobeQualityStage.lowTier) {
      // 最后档：交壳层把纹理档落到 low 并重建引擎（新引擎从 full 重新观察）。
      widget.onTierDowngrade?.call();
      return;
    }
    if (_ready) {
      _applyQualityToEngine();
      if (widget.renderOnDemand) _sceneController.requestFrame();
    }
  }

  /// 1.5：太阳只在 `sunLat/sunAngle` 变化时写入（原先每帧都构造
  /// `sunDirection` 并逐材质比对）；比对缓存值，避免每帧 `Vec3` 分配。
  void _syncSun(GlobeCamera camera) {
    if (camera.sunLat == _lastSunLat && camera.sunAngle == _lastSunAngle) {
      return;
    }
    _lastSunLat = camera.sunLat;
    _lastSunAngle = camera.sunAngle;
    _engine.setSunDirection(camera.sunDirection);
  }

  @override
  void didUpdateWidget(GlobeSceneEngineView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.pose.removeListener(_onPoseChanged);
      oldWidget.controller.interaction.removeListener(_onGlobeInteraction);
      widget.controller.pose.addListener(_onPoseChanged);
      widget.controller.interaction.addListener(_onGlobeInteraction);
    }
    if (oldWidget.textureTier != widget.textureTier) {
      _ready = false;
      _load();
      return;
    }
    final bool layersChanged =
        oldWidget.showClouds != widget.showClouds ||
        oldWidget.showAurora != widget.showAurora ||
        oldWidget.showRings != widget.showRings ||
        oldWidget.showSpace != widget.showSpace ||
        oldWidget.showBloom != widget.showBloom ||
        oldWidget.showVignette != widget.showVignette ||
        oldWidget.showStars != widget.showStars ||
        oldWidget.showMeteors != widget.showMeteors ||
        oldWidget.showBorders != widget.showBorders ||
        oldWidget.showDust != widget.showDust ||
        oldWidget.lightingMode != widget.lightingMode;
    if (layersChanged && _ready) {
      _applyWidgetState();
    }
  }

  @override
  void dispose() {
    _loadGeneration++;
    widget.controller.pose.removeListener(_onPoseChanged);
    widget.controller.interaction.removeListener(_onGlobeInteraction);
    _interactionScale.dispose();
    _gesture.reset();
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return const SizedBox.expand();
    if (!_ready) {
      return ColoredBox(
        color: const Color(0xFF040811),
        child: GlobeSkeleton(label: _loadingLabel()),
      );
    }
    final double dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final bool ticking = widget.animate && widget.opacity > 0.001;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size viewport = constraints.biggest;
        if (viewport.width > 0 && viewport.height > 0) {
          _engine.setViewport(viewport, widget.controller.camera.fov);
        }
        // 3.1 像素预算 × 3.2 交互期比例 × 3.3 自适应降采样比例。
        final double pixelRatio = globeRenderPixelRatio(
          logicalSize: viewport,
          devicePixelRatio: dpr,
          dprCap: widget.dprCap,
          pixelBudget: widget.pixelBudget,
          qualityScale: _qualityRenderScale,
          interactionScale: _interactionScale.currentScale,
        );
        final Widget sceneView = SceneView(
          _engine.scene,
          controller: _sceneController,
          renderMode: widget.renderOnDemand
              ? SceneRenderMode.onDemand
              : SceneRenderMode.continuous,
          // 2 帧 settle：位姿监听器的 requestFrame 发生在 onTick 内，本帧末尾
          // 才递减 settle 计数；2 帧保证「姿态还在动就一直出帧」。
          settleFrames: 2,
          cameraBuilder: (Duration elapsed) =>
              _engine.cameraFor(widget.controller.camera),
          onTick: (Duration elapsed, double deltaSeconds) {
            final double dt = deltaSeconds.clamp(0.0, 0.1);
            widget.controller.tick(dt);
            _syncSun(widget.controller.camera);
            _engine.updateTime(
              widget.frozenTime ?? elapsed.inMicroseconds / 1e6,
            );
            _frameCount++;
            if (!_firstFrameSignaled) {
              _firstFrameSignaled = true;
              if (mounted) setState(() => _presented = true);
              widget.onFirstFrame?.call();
              _scheduleDeferredLoad();
            }
            // 3.3：延后层分片编译期间的慢帧属一次性开销（§12.5 deferred ≈2s），
            // 全层就绪后才开始观察，避免启动瞬间误降级。
            if (widget.adaptiveQuality && _presented && _layersReady) {
              _quality.recordFrame(dt * 1000.0, _clock.elapsed);
            }
            widget.onFrame?.call(_frameCount);
          },
          autoTick: ticking,
          pixelRatio: pixelRatio,
          warmUp: true,
          onWarmUpProgress: (progress) =>
              _handleWarmUpProgress(progress.fraction, progress.done),
          loadingBuilder: (BuildContext context, double progress) =>
              const ColoredBox(color: Color(0xFF040811)),
          errorBuilder:
              (BuildContext context, Object error, VoidCallback retry) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) widget.onError?.call(error);
                });
                return const SizedBox.expand();
              },
          webPresentation: globeScenePresentation(),
        );
        final List<Widget> layers = <Widget>[sceneView];
        if (widget.showLabels && widget.labels.isNotEmpty) {
          layers.add(
            GlobeLabelLayer(
              controller: widget.controller,
              labels: widget.labels,
            ),
          );
        }
        if (widget.interactive) {
          layers.add(
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: (ScaleStartDetails details) => _gesture.start(
                widget.controller,
                details.focalPoint,
                pointerCount: details.pointerCount,
              ),
              onScaleUpdate: (ScaleUpdateDetails details) => _gesture.update(
                widget.controller,
                focalPoint: details.focalPoint,
                pointerCount: details.pointerCount,
                scale: details.scale,
                radiusPx: widget.controller.camera.screenRadius(viewport),
              ),
              onScaleEnd: (ScaleEndDetails _) =>
                  _gesture.end(widget.controller),
            ),
          );
        }
        if (!_presented) {
          // 管线还没出首帧：盖骨架，避免「黑屏 + 浮空 Pin/标签」。
          layers.add(
            ColoredBox(
              color: const Color(0xFF040811),
              child: GlobeSkeleton(
                progress: _warmUpProgress,
                label: _loadingLabel(),
              ),
            ),
          );
        }
        final Widget content = layers.length > 1
            ? Stack(fit: StackFit.expand, children: layers)
            : sceneView;
        if (widget.opacity >= 0.999) return content;
        return Opacity(opacity: widget.opacity.clamp(0.0, 1.0), child: content);
      },
    );
  }
}
