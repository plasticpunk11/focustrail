import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../../shared/map/style_registry.dart';
import 'atmosphere_layer.dart';
import 'aurora_layer.dart';
import 'border_layer.dart';
import 'cinematic_tokens.dart';
import 'cloud_layer.dart';
import 'globe_bloom.dart';
import 'globe_controller.dart';
import 'globe_dissolve.dart';
import 'globe_halo_painter.dart';
import 'globe_labels.dart';
import 'globe_renderer.dart';
import 'globe_transition.dart';
import 'ring_belt_painter.dart';
import 'ring_layer.dart';
import 'space_background_painter.dart';
import 'space_layer.dart';

/// 地球场景（深空 → 远环 → 地球 → 国界 → 云 → 大气 → 极光 → 近环/尘粒 → 标签 → Bloom → 暗角）。
///
/// 由 POC（`?globePoc=1`）与探索页 `ExploreMapShell` 共用；相机由外部
/// [controller] 持有，便于交接状态机直接改位姿。
class GlobeScene extends StatefulWidget {
  const GlobeScene({
    super.key,
    required this.controller,
    this.lightingMode = GlobeLightingMode.fusion,
    this.frozenTime,
    this.animate = true,
    this.interactive = false,
    this.showSpace = true,
    this.showBorders = true,
    this.showLabels = true,
    this.showClouds = true,
    this.showAurora = true,
    this.showRings = true,
    this.showBloom = true,
    this.cloudOpacity = 0.90,
    this.textureTier,
    this.renderer,
    this.dissolve,
    this.transition,
    this.opacity = 1.0,
    this.labels = const <String, String>{},
    this.onLoaded,
    this.onError,
  });

  final GlobeController controller;
  final GlobeLightingMode lightingMode;
  final double? frozenTime;

  /// 是否推进动画时钟（静置 / 页面不可见时由调用方关掉，保持 0 fps）。
  final bool animate;

  /// 是否自行处理拖动 / 双指缩放（POC 与地球态为 true）。
  final bool interactive;

  final bool showSpace;
  final bool showBorders;
  final bool showLabels;
  final bool showClouds;
  final bool showAurora;
  final bool showRings;
  final bool showBloom;
  final double cloudOpacity;
  final GlobeTextureTier? textureTier;

  /// A6 预热：外部（探索页）已加载的渲染器，命中后跳过重复解码；
  /// 所有权不转移——由外部在自身 dispose 时释放，本场景不 dispose 它。
  final GlobeRenderer? renderer;

  /// 预演溶解状态（null = 完整深空）：驱动空间装饰/晨昏线/国界/标签/bloom
  /// 逐层退出，并由 [Opacity] 与着色器 uniform 统一衰减。
  final GlobeDissolveState? dissolve;

  /// 尺度模型：有 [dissolve] 时每帧按当前相机距离推进溶解目标值。
  final GlobeTransitionModel? transition;

  /// 整层不透明度（交接淡入淡出）。
  final double opacity;

  /// 标签 id → 文案；空表示不画文字。
  final Map<String, String> labels;
  final VoidCallback? onLoaded;
  final ValueChanged<Object>? onError;

  @override
  State<GlobeScene> createState() => _GlobeSceneState();
}

class _GlobeSceneState extends State<GlobeScene>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  GlobeRenderer? _renderer;
  CloudRenderer? _cloudRenderer;
  SpaceRenderer? _spaceRenderer;
  VignetteRenderer? _vignetteRenderer;
  StarSprites? _starSprites;
  AtmosphereRenderer? _atmosphereRenderer;
  AuroraRenderer? _auroraRenderer;
  RingRenderer? _ringRenderer;
  BorderGeometry? _borders;
  StarfieldData? _starfield;
  bool _ownsRenderer = true;
  Duration _elapsed = Duration.zero;
  Duration _lastTick = Duration.zero;
  double _lastScale = 1.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    unawaited(_load());
  }

  Future<void> _load() async {
    final GlobeRenderer? provided = widget.renderer;
    final bool ownsRenderer = provided == null;
    _ownsRenderer = ownsRenderer;
    GlobeRenderer? globe = provided;
    CloudRenderer? cloud;
    try {
      globe ??= await GlobeRenderer.load(tier: widget.textureTier);
      final results = await Future.wait<Object>(<Future<Object>>[
        CloudRenderer.load(
          nightMap: globe.images['night']!,
          dataMap: globe.images['data']!,
        ),
        AtmosphereRenderer.load(),
        StarfieldData.load(),
        AuroraRenderer.load(),
        RingRenderer.load(),
        StarSprites.load(),
        SpaceRenderer.load(),
        VignetteRenderer.load(),
        BorderGeometry.load(),
      ]);
      if (!mounted) {
        if (ownsRenderer) globe.dispose();
        for (final Object item in results) {
          if (item is CloudRenderer) item.dispose();
          if (item is AtmosphereRenderer) item.dispose();
          if (item is AuroraRenderer) item.dispose();
          if (item is RingRenderer) item.dispose();
          if (item is StarSprites) item.dispose();
          if (item is SpaceRenderer) item.dispose();
          if (item is VignetteRenderer) item.dispose();
        }
        return;
      }
      cloud = results[0] as CloudRenderer;
      setState(() {
        _renderer = globe;
        _cloudRenderer = cloud;
        _atmosphereRenderer = results[1] as AtmosphereRenderer;
        _starfield = results[2] as StarfieldData;
        _auroraRenderer = results[3] as AuroraRenderer;
        _ringRenderer = results[4] as RingRenderer;
        _starSprites = results[5] as StarSprites;
        _spaceRenderer = results[6] as SpaceRenderer;
        _vignetteRenderer = results[7] as VignetteRenderer;
        _borders = results[8] as BorderGeometry;
      });
      widget.onLoaded?.call();
    } catch (e) {
      if (ownsRenderer) globe?.dispose();
      cloud?.dispose();
      // 产品路径不显示调试错误文字：只记录日志并交给壳层做失败回退。
      debugPrint('[explore-globe] scene load failed: $e');
      widget.onError?.call(e);
    }
  }

  void _onTick(Duration elapsed) {
    final double dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    _elapsed = elapsed;
    widget.controller.tick(dt.clamp(0.0, 0.1));
    final GlobeTransitionModel? transition = widget.transition;
    final GlobeDissolveState? dissolve = widget.dissolve;
    if (transition != null && dissolve != null) {
      // 目标值由当前 zoom 决定，状态值逐帧时间平滑（2D 期不推进，
      // 退出时从 0 渐显 —— 星空/空间层不会瞬间弹出）。
      final double zoom = transition.zoomForDistance(_cameraDistance());
      dissolve.advance(
        target: transition.spaceKeepFor(zoom),
        dt: dt.clamp(0.0, 0.1),
      );
    }
    // 各层 painter 依赖 build 里的 timeSeconds：必须重建才会重绘。
    if (mounted) setState(() {});
  }

  double _cameraDistance() => widget.controller.camera.distance;

  @override
  void didUpdateWidget(GlobeScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  bool get _shouldTick {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return widget.animate &&
        widget.frozenTime == null &&
        !reduceMotion &&
        widget.opacity > 0.001;
  }

  void _syncTicker() {
    if (_shouldTick) {
      if (!_ticker.isActive) _ticker.start();
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    if (_ownsRenderer) _renderer?.dispose();
    _cloudRenderer?.dispose();
    _atmosphereRenderer?.dispose();
    _auroraRenderer?.dispose();
    _ringRenderer?.dispose();
    _starSprites?.dispose();
    _spaceRenderer?.dispose();
    _vignetteRenderer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _syncTicker();
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final double timeSeconds =
        widget.frozenTime ?? _elapsed.inMilliseconds / 1000.0;
    final renderer = _renderer;
    final cloudRenderer = _cloudRenderer;
    final atmosphereRenderer = _atmosphereRenderer;
    final auroraRenderer = _auroraRenderer;
    final ringRenderer = _ringRenderer;
    final starfield = _starfield;
    final spaceRenderer = _spaceRenderer;
    final starSprites = _starSprites;
    final vignetteRenderer = _vignetteRenderer;
    final borders = _borders;
    final GlobeDissolveState? dissolve = widget.dissolve;
    final double spaceKeep = dissolve?.spaceBackdropKeep ?? 1.0;
    final double orbitKeep = dissolve?.orbitKeep ?? 1.0;
    final double auroraKeep = dissolve?.auroraKeep ?? 1.0;
    final double cloudKeep = dissolve?.cloudKeep ?? 1.0;
    final double atmosphereKeep = dissolve?.atmosphereKeep ?? 1.0;
    final double globeKeep = dissolve?.globeKeep ?? 1.0;
    final double borderKeep = dissolve?.borderKeep ?? 1.0;
    final double bloomKeep = dissolve?.bloomKeep ?? 1.0;
    // 场景未加载完成（着色器/纹理仍在解码或不可用）时不画装饰层：
    // 避免「只有极光/行星带漂浮、没有地球」的破碎占位。
    final bool sceneReady = renderer != null;
    // 深空底色 → Storybook 海色：交接瞬间与 2D 底图连续，不出现黑底硬切。
    final Color background = Color.lerp(
      CinematicGlobeTokens.hexColor(CinematicGlobeTokens.moodSpaceBg),
      StorybookMapPalette.ocean,
      1.0 - globeKeep,
    )!;

    final Widget scene = ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? child) => ColoredBox(
        color: background,
        child: Stack(
          children: <Widget>[
            if (widget.showSpace && sceneReady)
              Positioned.fill(
                child: Opacity(
                  opacity: spaceKeep,
                  child: SpaceBackdrop(
                    controller: widget.controller,
                    lightingMode: widget.lightingMode,
                    timeSeconds: timeSeconds,
                    reducedMotion: reduceMotion,
                    sky: spaceRenderer,
                    starfield: starfield,
                    sprites: starSprites,
                  ),
                ),
              ),
            if (widget.showRings && sceneReady)
              Positioned.fill(
                child: Opacity(
                  opacity: orbitKeep,
                  child: CustomPaint(
                    painter: ringRenderer != null
                        ? RingShellPainter(
                            renderer: ringRenderer,
                            camera: widget.controller.camera,
                            timeSeconds: timeSeconds,
                            half: RingHalf.far,
                            lightingMode: widget.lightingMode,
                          )
                        : RingBeltPainter(
                            camera: widget.controller.camera,
                            timeSeconds: timeSeconds,
                            reducedMotion: reduceMotion,
                            half: RingHalf.far,
                          ),
                  ),
                ),
              ),
            if (renderer != null)
              Positioned.fill(
                child: CustomPaint(
                  painter: _GlobePainter(
                    renderer: renderer,
                    camera: widget.controller.camera,
                    timeSeconds: timeSeconds,
                    lightingMode: widget.lightingMode,
                    cloudsEnabled: widget.showClouds,
                    auroraEnabled: widget.showAurora,
                    spaceKeep: globeKeep,
                  ),
                ),
              ),
            if (widget.showBorders && borders != null && sceneReady)
              Positioned.fill(
                child: Opacity(
                  opacity: borderKeep,
                  child: CustomPaint(
                    painter: BorderShellPainter(
                      geometry: borders,
                      camera: widget.controller.camera,
                    ),
                  ),
                ),
              ),
            if (cloudRenderer != null && widget.showClouds && sceneReady)
              Positioned.fill(
                child: CustomPaint(
                  painter: CloudShellPainter(
                    renderer: cloudRenderer,
                    camera: widget.controller.camera,
                    timeSeconds: timeSeconds,
                    auroraEnabled: widget.showAurora,
                    opacity: widget.cloudOpacity * cloudKeep,
                    lightingMode: widget.lightingMode,
                  ),
                ),
              ),
            if (atmosphereRenderer != null && sceneReady)
              Positioned.fill(
                child: Opacity(
                  opacity: atmosphereKeep,
                  child: CustomPaint(
                    painter: AtmosphereShellPainter(
                      renderer: atmosphereRenderer,
                      camera: widget.controller.camera,
                      lightingMode: widget.lightingMode,
                    ),
                  ),
                ),
              ),
            if (widget.showAurora && sceneReady)
              Positioned.fill(
                child: Opacity(
                  opacity: auroraKeep,
                  child: CustomPaint(
                    painter: auroraRenderer != null
                        ? AuroraShellPainter(
                            renderer: auroraRenderer,
                            camera: widget.controller.camera,
                            timeSeconds: timeSeconds,
                            lightingMode: widget.lightingMode,
                            reducedMotion: reduceMotion,
                          )
                        : AuroraLayerPainter(
                            camera: widget.controller.camera,
                            timeSeconds: timeSeconds,
                            reducedMotion: reduceMotion,
                            visible: widget.showAurora,
                          ),
                  ),
                ),
              ),
            if (widget.showRings && sceneReady)
              Positioned.fill(
                child: Opacity(
                  opacity: orbitKeep,
                  child: CustomPaint(
                    painter: ringRenderer != null
                        ? RingShellPainter(
                            renderer: ringRenderer,
                            camera: widget.controller.camera,
                            timeSeconds: timeSeconds,
                            half: RingHalf.near,
                            lightingMode: widget.lightingMode,
                          )
                        : RingBeltPainter(
                            camera: widget.controller.camera,
                            timeSeconds: timeSeconds,
                            reducedMotion: reduceMotion,
                            half: RingHalf.near,
                          ),
                  ),
                ),
              ),
            if (widget.showRings && sceneReady)
              Positioned.fill(
                child: Opacity(
                  opacity: orbitKeep,
                  child: CustomPaint(
                    painter: OrbitDustPainter(
                      camera: widget.controller.camera,
                      timeSeconds: timeSeconds,
                      reducedMotion: reduceMotion,
                    ),
                  ),
                ),
              ),
            if (widget.showLabels && widget.labels.isNotEmpty && sceneReady)
              Positioned.fill(
                child: Opacity(
                  opacity: borderKeep,
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: GlobeLabelsPainter(
                        camera: widget.controller.camera,
                        labels: widget.labels,
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.showBloom && renderer != null && cloudRenderer != null)
              Positioned.fill(
                child: Opacity(
                  opacity: bloomKeep,
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: GlobeBloomPainter(
                        globe: renderer,
                        cloud: cloudRenderer,
                        aurora: auroraRenderer,
                        camera: widget.controller.camera,
                        timeSeconds: timeSeconds,
                        auroraEnabled: widget.showAurora,
                        lightingMode: widget.lightingMode,
                        reducedMotion: reduceMotion,
                        sigma: switch (widget.textureTier) {
                          GlobeTextureTier.low => 10.0,
                          GlobeTextureTier.medium => 16.0,
                          GlobeTextureTier.high => 24.0,
                          null => kIsWeb ? 16.0 : 24.0,
                        },
                      ),
                    ),
                  ),
                ),
              ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: vignetteRenderer != null
                      ? VignetteOverlayPainter(
                          renderer: vignetteRenderer,
                          opacity: bloomKeep,
                        )
                      : VignettePainter(opacity: bloomKeep),
                ),
              ),
            ),
            if (!sceneReady)
              const Positioned.fill(
                child: IgnorePointer(child: _GlobeSkeleton()),
              ),
            if (widget.interactive)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onScaleStart: (details) =>
                      widget.controller.startDrag(details.focalPoint),
                  onScaleUpdate: (details) {
                    if (details.pointerCount >= 2) {
                      // `details.scale` 是相对手势起点的累计值：按增量应用，
                      // 否则连续 update 会把缩放重复放大到过冲。
                      final double delta = _lastScale / details.scale;
                      _lastScale = details.scale;
                      widget.controller.zoom(delta);
                    } else {
                      final Size size = context.size ?? Size.zero;
                      widget.controller.updateDrag(
                        details.focalPoint,
                        widget.controller.camera.screenRadius(size),
                      );
                    }
                  },
                  onScaleEnd: (_) => widget.controller.endDrag(),
                ),
              ),
          ],
        ),
      ),
    );

    if (widget.opacity >= 0.999) return scene;
    return Opacity(opacity: widget.opacity.clamp(0.0, 1.0), child: scene);
  }
}

class _GlobePainter extends CustomPainter {
  _GlobePainter({
    required this.renderer,
    required this.camera,
    required this.timeSeconds,
    required this.lightingMode,
    required this.cloudsEnabled,
    required this.auroraEnabled,
    this.spaceKeep = 1.0,
  });

  final GlobeRenderer renderer;
  final GlobeCamera camera;
  final double timeSeconds;
  final GlobeLightingMode lightingMode;
  final bool cloudsEnabled;
  final bool auroraEnabled;
  final double spaceKeep;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final radius = camera.screenRadius(size);
    final shader = renderer.buildShader(
      size: size,
      center: center,
      camera: camera,
      timeSeconds: timeSeconds,
      cloudsEnabled: cloudsEnabled,
      auroraEnabled: auroraEnabled,
      lightingMode: lightingMode,
      spaceKeep: spaceKeep,
    );
    canvas.drawCircle(center, radius, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_GlobePainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.lightingMode != lightingMode ||
      oldDelegate.cloudsEnabled != cloudsEnabled ||
      oldDelegate.auroraEnabled != auroraEnabled ||
      oldDelegate.spaceKeep != spaceKeep;
}

/// 加载占位：深空底上的一圈极淡的星云光，明确「地球正在出现」而不是黑屏。
///
/// 不画任何文字/进度条（不显示调试信息），也不与 2D 闪屏混淆。
class _GlobeSkeleton extends StatelessWidget {
  const _GlobeSkeleton();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _GlobeSkeletonPainter());
  }
}

class _GlobeSkeletonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double radius = math.min(size.width, size.height) * 0.3;
    final Paint glow = Paint()
      ..shader = ui.Gradient.radial(
        center,
        radius,
        <Color>[
          const Color(0x3358A6C8),
          const Color(0x1458A6C8),
          const Color(0x00040811),
        ],
        <double>[0, 0.65, 1],
      );
    canvas.drawCircle(center, radius, glow);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x1FA8CBE0),
    );
  }

  @override
  bool shouldRepaint(_GlobeSkeletonPainter oldDelegate) => false;
}
