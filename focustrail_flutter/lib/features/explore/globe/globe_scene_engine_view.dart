import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart';

import 'globe_controller.dart';
import 'globe_renderer.dart' show GlobeTextureTier;
import 'globe_scene_engine.dart';

/// 路线 C 的 3D 地球视图：把 [GlobeSceneEngine] 的 `Scene` 交给 `SceneView`，
/// 并负责加载/错误态、DPR 上限 2、warmUp 与生命周期。
///
/// 与现有 `GlobeScene` 保持同一套输入（`GlobeController` / `GlobeLightingMode` /
/// `GlobeTextureTier` / `animate` / `opacity`），便于 `ExploreMapShell` 通过
/// feature flag 切换引擎。图层/光照/太阳变化原地更新材质与节点可见性，
/// 不重新加载场景（供 B3+ POC 状态切换与后续交互复用）。
class GlobeSceneEngineView extends StatefulWidget {
  const GlobeSceneEngineView({
    super.key,
    required this.controller,
    this.lightingMode = GlobeLightingMode.fusion,
    this.textureTier = GlobeTextureTier.medium,
    this.animate = true,
    this.opacity = 1.0,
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
    this.onLoaded,
    this.onFirstFrame,
    this.onFrame,
    this.onError,
  });

  final GlobeController controller;
  final GlobeLightingMode lightingMode;
  final GlobeTextureTier textureTier;
  final bool animate;
  final double opacity;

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
  final VoidCallback? onLoaded;

  /// 首个 `onTick` 后触发（POC 首帧信号）。
  final VoidCallback? onFirstFrame;

  /// 每帧触发，参数为累计帧数（POC 状态切换后等待新帧）。
  final ValueChanged<int>? onFrame;
  final ValueChanged<Object>? onError;

  @override
  State<GlobeSceneEngineView> createState() => _GlobeSceneEngineViewState();
}

class _GlobeSceneEngineViewState extends State<GlobeSceneEngineView> {
  GlobeSceneEngine _engine = GlobeSceneEngine();
  GlobeTextureTier? _loadedTier;
  bool _ready = false;
  Object? _error;
  int _loadGeneration = 0;
  int _frameCount = 0;
  bool _firstFrameSignaled = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final int generation = ++_loadGeneration;
    final GlobeTextureTier tier = widget.textureTier;
    if (_loadedTier != null && _loadedTier != tier) {
      _engine.dispose();
      _engine = GlobeSceneEngine();
    }
    _loadedTier = tier;
    try {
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
      );
      if (!mounted || generation != _loadGeneration) return;
      _applyWidgetState();
      setState(() {
        _ready = true;
        _error = null;
      });
      widget.onLoaded?.call();
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _ready = false;
        _error = e;
      });
      widget.onError?.call(e);
    }
  }

  void _applyWidgetState() {
    if (!_engine.loaded) return;
    _engine
      ..setLightingMode(widget.lightingMode)
      ..setBloom(widget.showBloom)
      ..setVignette(widget.showVignette)
      ..setLayerVisibility(
        clouds: widget.showClouds,
        aurora: widget.showAurora,
        rings: widget.showRings,
        space: widget.showSpace,
        stars: widget.showStars,
        meteors: widget.showMeteors,
        borders: widget.showBorders,
        dust: widget.showDust,
      )
      ..setSunDirection(widget.controller.camera.sunDirection);
  }

  @override
  void didUpdateWidget(GlobeSceneEngineView oldWidget) {
    super.didUpdateWidget(oldWidget);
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
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return const SizedBox.expand();
    if (!_ready) {
      return const ColoredBox(color: Color(0xFF040811));
    }
    final double dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final double pixelRatio = math.min(dpr, 2.0);
    final bool ticking = widget.animate && widget.opacity > 0.001;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size viewport = constraints.biggest;
        if (viewport.width > 0 && viewport.height > 0) {
          _engine.setViewport(viewport, widget.controller.camera.fov);
        }
        final Widget sceneView = SceneView(
          _engine.scene,
          cameraBuilder: (Duration elapsed) =>
              _engine.cameraFor(widget.controller.camera),
          onTick: (Duration elapsed, double deltaSeconds) {
            final double dt = deltaSeconds.clamp(0.0, 0.1);
            widget.controller.tick(dt);
            _engine
              ..setSunDirection(widget.controller.camera.sunDirection)
              ..updateTime(widget.frozenTime ?? elapsed.inMicroseconds / 1e6);
            _frameCount++;
            if (!_firstFrameSignaled) {
              _firstFrameSignaled = true;
              widget.onFirstFrame?.call();
            }
            widget.onFrame?.call(_frameCount);
          },
          autoTick: ticking,
          pixelRatio: pixelRatio,
          warmUp: true,
          loadingBuilder: (BuildContext context, double progress) =>
              const ColoredBox(color: Color(0xFF040811)),
          errorBuilder:
              (BuildContext context, Object error, VoidCallback retry) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) widget.onError?.call(error);
                });
                return const SizedBox.expand();
              },
          webPresentation: ScenePresentation.flutterCanvas,
        );
        if (widget.opacity >= 0.999) return sceneView;
        return Opacity(
          opacity: widget.opacity.clamp(0.0, 1.0),
          child: sceneView,
        );
      },
    );
  }
}
