import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'aurora_layer.dart';
import 'cinematic_tokens.dart';
import 'globe_controller.dart';
import 'globe_halo_painter.dart';
import 'globe_renderer.dart';
import 'ring_belt_painter.dart';
import 'space_background_painter.dart';

/// B1–B3 球体与空间层 POC 视图：同参对拍用，尚未接入探索页（B4 集成 ExploreMapShell）。
///
/// 绘制顺序（对应计划 §5.2）：
/// 深空 → 行星带远半 → 地球球面 → 大气外晕 → 极光 → 行星带近半 → 尘粒/轨道 → 暗角。
class GlobePocView extends StatefulWidget {
  const GlobePocView({
    super.key,
    this.autoRotate = false,
    this.frozenTime,
    this.camera,
    this.lightingMode = GlobeLightingMode.fusion,
    this.showDebug = false,
    this.showSpace = true,
    this.showClouds = true,
    this.showAurora = true,
    this.showRings = true,
  });

  final bool autoRotate;
  final double? frozenTime;
  final GlobeCamera? camera;
  final GlobeLightingMode lightingMode;
  final bool showDebug;
  final bool showSpace;
  final bool showClouds;
  final bool showAurora;
  final bool showRings;

  @override
  State<GlobePocView> createState() => _GlobePocViewState();
}

class _GlobePocViewState extends State<GlobePocView>
    with SingleTickerProviderStateMixin {
  late final GlobeController _controller;
  late final Ticker _ticker;
  GlobeRenderer? _renderer;
  StarfieldData? _starfield;
  Object? _error;
  Duration _elapsed = Duration.zero;
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _controller = GlobeController(
      camera: widget.camera,
      autoRotate: widget.autoRotate,
    );
    _ticker = createTicker(_onTick);
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait(<Future<Object>>[
        GlobeRenderer.load(),
        StarfieldData.load(),
      ]);
      if (!mounted) {
        (results[0] as GlobeRenderer).dispose();
        return;
      }
      setState(() {
        _renderer = results[0] as GlobeRenderer;
        _starfield = results[1] as StarfieldData;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    _elapsed = elapsed;
    _controller.tick(dt.clamp(0.0, 0.1));
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    _renderer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final frozen = widget.frozenTime;
    if (frozen == null && (widget.autoRotate && !reduceMotion)) {
      if (!_ticker.isActive) _ticker.start();
    } else if (_ticker.isActive) {
      _ticker.stop();
    }

    final renderer = _renderer;
    final starfield = _starfield;
    final timeSeconds = frozen ?? _elapsed.inMilliseconds / 1000.0;
    return ColoredBox(
      color: CinematicGlobeTokens.hexColor(CinematicGlobeTokens.moodSpaceBg),
      child: Stack(
        children: [
          if (starfield != null && widget.showSpace)
            Positioned.fill(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => CustomPaint(
                  painter: SpaceBackgroundPainter(
                    camera: _controller.camera,
                    starfield: starfield,
                    timeSeconds: timeSeconds,
                    reducedMotion: reduceMotion,
                  ),
                ),
              ),
            ),
          if (widget.showRings)
            Positioned.fill(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => CustomPaint(
                  painter: RingBeltPainter(
                    camera: _controller.camera,
                    timeSeconds: timeSeconds,
                    reducedMotion: reduceMotion,
                    half: RingHalf.far,
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => CustomPaint(
                painter: AuroraLayerPainter(
                  camera: _controller.camera,
                  timeSeconds: timeSeconds,
                  reducedMotion: reduceMotion,
                  visible: widget.showAurora,
                ),
              ),
            ),
          ),
          if (renderer != null)
            Positioned.fill(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _GlobePainter(
                    renderer: renderer,
                    camera: _controller.camera,
                    timeSeconds: timeSeconds,
                    lightingMode: widget.lightingMode,
                    cloudsEnabled: widget.showClouds,
                    auroraEnabled: widget.showAurora,
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => CustomPaint(
                painter: AtmosphereHaloPainter(
                  camera: _controller.camera,
                  timeSeconds: timeSeconds,
                ),
              ),
            ),
          ),
          if (widget.showRings)
            Positioned.fill(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => CustomPaint(
                  painter: RingBeltPainter(
                    camera: _controller.camera,
                    timeSeconds: timeSeconds,
                    reducedMotion: reduceMotion,
                    half: RingHalf.near,
                  ),
                ),
              ),
            ),
          if (widget.showRings)
            Positioned.fill(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => CustomPaint(
                  painter: OrbitDustPainter(
                    camera: _controller.camera,
                    timeSeconds: timeSeconds,
                    reducedMotion: reduceMotion,
                  ),
                ),
              ),
            ),
          Positioned.fill(
            // 暗角需要与地球一起淡出，放在最上层但不吃手势。
            child: IgnorePointer(
              child: CustomPaint(painter: VignettePainter()),
            ),
          ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: (details) =>
                  _controller.startDrag(details.focalPoint),
              onScaleUpdate: (details) {
                if (details.pointerCount >= 2) {
                  _controller.zoom(1.0 / details.scale);
                } else {
                  final size = context.size ?? Size.zero;
                  _controller.updateDrag(
                    details.focalPoint,
                    _controller.camera.screenRadius(size),
                  );
                }
              },
              onScaleEnd: (_) => _controller.endDrag(),
            ),
          ),
          if (_error != null)
            Center(child: Text('globe shader load failed: $_error')),
          if (renderer == null && _error == null)
            const Center(child: SizedBox(width: 24, height: 24)),
          if (widget.showDebug)
            Positioned(
              left: 12,
              top: 12,
              child: Text(
                'lat ${_controller.camera.lat.toStringAsFixed(1)} '
                'lon ${_controller.camera.lon.toStringAsFixed(1)} '
                'd ${_controller.camera.distance.toStringAsFixed(2)}',
                style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 11),
              ),
            ),
        ],
      ),
    );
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
  });

  final GlobeRenderer renderer;
  final GlobeCamera camera;
  final double timeSeconds;
  final GlobeLightingMode lightingMode;
  final bool cloudsEnabled;
  final bool auroraEnabled;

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
    );
    canvas.drawCircle(center, radius, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_GlobePainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.lightingMode != lightingMode ||
      oldDelegate.cloudsEnabled != cloudsEnabled ||
      oldDelegate.auroraEnabled != auroraEnabled;
}
