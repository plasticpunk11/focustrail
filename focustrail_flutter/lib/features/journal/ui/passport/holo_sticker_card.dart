import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'passport_tilt.dart';

/// 预烘焙成就贴纸的模切 + Holo 效果。
///
/// 不做运行时抠图；白边已烘焙在 PNG 里，这里补动态投影、固定错落倾角、
/// 指针/手机倾斜 3D 视差、虹彩、斜向高光、聚光与星芒闪烁。
/// 倾斜优先级与源项目一致：指针/触摸 > 加速度计倾斜 > 静止。
class HoloStickerCard extends StatefulWidget {
  const HoloStickerCard({
    super.key,
    required this.assetPath,
    required this.claimed,
    required this.claimable,
    this.size = 58,
    this.semanticLabel,
    this.tiltDeg = 0,
    this.maxTilt = 15,
    this.interactive = true,
    this.justClaimed = false,
    this.showSparkles = true,
    this.tiltWhenLocked = false,
    this.onTap,
  });

  final String assetPath;
  final bool claimed;
  final bool claimable;
  final double size;
  final String? semanticLabel;

  /// 贴纸的固定错落倾角（度，平面旋转）。
  final double tiltDeg;

  /// 指针/传感器倾斜的最大角度（度）。
  final double maxTilt;

  /// false 时只渲染静态贴纸（缩略图）。
  final bool interactive;

  /// 刚领取：800ms 放大弹跳。
  final bool justClaimed;

  /// 可领取或倾斜时显示星芒。
  final bool showSparkles;

  /// 锁定态是否仍响应指针/传感器 3D 倾斜（详情轮播用）。
  final bool tiltWhenLocked;

  final VoidCallback? onTap;

  @override
  State<HoloStickerCard> createState() => _HoloStickerCardState();
}

class _HoloStickerCardState extends State<HoloStickerCard>
    with TickerProviderStateMixin {
  Offset _pointer = Offset.zero;
  bool _pointerActive = false;
  late final PassportTiltSensor _sensor;
  bool _sensorRetained = false;
  late final AnimationController _breath;
  late final AnimationController _claim;
  late final AnimationController _twinkle;

  bool get _locked => !widget.claimed && !widget.claimable;

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void initState() {
    super.initState();
    _sensor = PassportTiltSensor.instance;
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _claim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _twinkle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _sensor.tilt.addListener(_onTiltChanged);
    if (widget.justClaimed) _claim.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
    _syncSensor();
  }

  @override
  void didUpdateWidget(covariant HoloStickerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.justClaimed && !oldWidget.justClaimed) {
      _claim.forward(from: 0);
    }
    if (oldWidget.interactive != widget.interactive ||
        oldWidget.claimed != widget.claimed ||
        oldWidget.claimable != widget.claimable ||
        oldWidget.tiltWhenLocked != widget.tiltWhenLocked) {
      _syncSensor();
    }
    _syncMotion();
  }

  @override
  void dispose() {
    _sensor.tilt.removeListener(_onTiltChanged);
    _releaseSensor();
    _breath.dispose();
    _claim.dispose();
    _twinkle.dispose();
    super.dispose();
  }

  bool get _tiltEnabled => !_locked || widget.tiltWhenLocked;

  bool get _shouldListen =>
      widget.interactive && _tiltEnabled && !_reduceMotion;

  void _syncSensor() {
    if (_shouldListen && !_sensorRetained) {
      _sensor.retain();
      _sensorRetained = true;
    } else if (!_shouldListen && _sensorRetained) {
      _releaseSensor();
    }
    _syncTwinkle();
  }

  void _releaseSensor() {
    if (!_sensorRetained) return;
    _sensor.release();
    _sensorRetained = false;
  }

  void _onTiltChanged() {
    _syncTwinkle();
  }

  bool get _tiltActive {
    if (!_tiltEnabled || !widget.interactive || _reduceMotion) return false;
    return _pointerActive || _sensor.tilt.value.active;
  }

  void _syncTwinkle() {
    final bool shouldTwinkle =
        !_reduceMotion && (widget.claimable || _tiltActive);
    if (shouldTwinkle) {
      if (!_twinkle.isAnimating) _twinkle.repeat();
    } else if (_twinkle.isAnimating || _twinkle.value != 0) {
      _twinkle.stop();
      _twinkle.value = 0;
    }
  }

  void _syncMotion() {
    if (_reduceMotion || !widget.claimable) {
      _breath.stop();
      _breath.value = 0;
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
    if (_reduceMotion && _pointerActive) {
      _pointer = Offset.zero;
      _pointerActive = false;
    }
    _syncTwinkle();
  }

  void _updatePointer(Offset local, Size size) {
    if (!widget.interactive || _reduceMotion) return;
    setState(() {
      _pointer = Offset(
        (local.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
        (local.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
      );
      _pointerActive = true;
    });
    _syncTwinkle();
  }

  void _clearPointer() {
    if (!_pointerActive) return;
    setState(() {
      _pointer = Offset.zero;
      _pointerActive = false;
    });
    _syncTwinkle();
  }

  PassportTilt _resolveTilt(bool reduceMotion) {
    if (!_tiltEnabled || !widget.interactive || reduceMotion) {
      return PassportTilt.zero;
    }
    if (_pointerActive) {
      return PassportTilt(x: _pointer.dx, y: _pointer.dy, active: true);
    }
    final PassportTilt gyro = _sensor.tilt.value;
    return gyro.active ? gyro : PassportTilt.zero;
  }

  Widget _buildTilted({
    required bool reduceMotion,
    required PassportTilt tilt,
  }) {
    final double maxTiltRad = widget.maxTilt * math.pi / 180;
    final double rotX = tilt.active ? -tilt.y * maxTiltRad : 0;
    final double rotY = tilt.active ? tilt.x * maxTiltRad : 0;
    final bool pointerActive = _pointerActive && !reduceMotion;
    final double baseScale = _locked
        ? (pointerActive ? 1.02 : 1)
        : (pointerActive ? 1.06 : 1);
    final double breath = widget.claimable && !reduceMotion
        ? math.sin(_breath.value * math.pi) * 0.018
        : 0;
    final double pop = reduceMotion
        ? 0
        : math.sin(_claim.value * math.pi) * 0.09;
    final double scale = baseScale + breath + pop;

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.00147)
        ..rotateX(rotX)
        ..rotateY(rotY)
        ..scaleByDouble(scale, scale, 1, 1),
      child: _StickerArt(
        assetPath: widget.assetPath,
        locked: _locked,
        claimable: widget.claimable,
        tilt: tilt,
        reduceMotion: reduceMotion,
        showSparkles: widget.showSparkles,
        twinkle: _twinkle.value,
        size: widget.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = _reduceMotion;
    Widget card = SizedBox(
      width: widget.size,
      height: widget.size,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Size size = constraints.biggest;
          final Widget animated = AnimatedBuilder(
            animation: Listenable.merge(<Listenable>[
              _breath,
              _claim,
              _twinkle,
              _sensor.tilt,
            ]),
            builder: (BuildContext context, Widget? child) {
              final PassportTilt tilt = _resolveTilt(reduceMotion);
              return Transform.rotate(
                angle: widget.tiltDeg * math.pi / 180,
                child: _buildTilted(reduceMotion: reduceMotion, tilt: tilt),
              );
            },
          );
          if (!widget.interactive) return animated;
          return MouseRegion(
            cursor: widget.onTap == null
                ? MouseCursor.defer
                : SystemMouseCursors.click,
            onHover: (PointerHoverEvent event) =>
                _updatePointer(event.localPosition, size),
            onExit: (_) => _clearPointer(),
            child: Listener(
              onPointerDown: (PointerDownEvent event) =>
                  _updatePointer(event.localPosition, size),
              onPointerMove: (PointerMoveEvent event) =>
                  _updatePointer(event.localPosition, size),
              onPointerUp: (_) => _clearPointer(),
              onPointerCancel: (_) => _clearPointer(),
              child: animated,
            ),
          );
        },
      ),
    );

    final VoidCallback? onTap = widget.interactive ? widget.onTap : null;
    if (onTap != null) {
      card = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: card,
      );
    }
    return Semantics(
      image: onTap == null,
      button: onTap != null,
      label: widget.semanticLabel,
      child: card,
    );
  }
}

class _StickerArt extends StatelessWidget {
  const _StickerArt({
    required this.assetPath,
    required this.locked,
    required this.claimable,
    required this.tilt,
    required this.reduceMotion,
    required this.showSparkles,
    required this.twinkle,
    required this.size,
  });

  final String assetPath;
  final bool locked;
  final bool claimable;
  final PassportTilt tilt;
  final bool reduceMotion;
  final bool showSparkles;
  final double twinkle;
  final double size;

  static const List<double> _lockedMatrix = <double>[
    0.2126, 0.7152, 0.0722, 0, 12, //
    0.2126, 0.7152, 0.0722, 0, 8, //
    0.2126, 0.7152, 0.0722, 0, 4, //
    0, 0, 0, 1, 0,
  ];
  static const List<double> _claimableShadow = <double>[
    0, 0, 0, 0, 200, //
    0, 0, 0, 0, 62, //
    0, 0, 0, 0, 55, //
    0, 0, 0, 0.24, 0,
  ];
  static const List<double> _claimedShadow = <double>[
    0, 0, 0, 0, 28, //
    0, 0, 0, 0, 34, //
    0, 0, 0, 0, 30, //
    0, 0, 0, 0.18, 0,
  ];

  @override
  Widget build(BuildContext context) {
    final Widget image = Image.asset(
      assetPath,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFFE7E5DF)),
    );
    if (locked) {
      // 用亮度矩阵而不是 BlendMode.saturation：后者会把透明像素的 alpha
      // 抬到 1，锁定贴纸背后会出现一块实心灰矩形。
      return Opacity(
        opacity: size >= 150 ? 0.56 : 0.46,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix(_lockedMatrix),
          child: image,
        ),
      );
    }
    final bool active = tilt.active;
    final Offset shadowOffset = active
        ? Offset(-tilt.x * 9, 8 - tilt.y * 7)
        : const Offset(0, 6);
    final double foilOpacity = active ? 0.95 : (claimable ? 0.72 : 0.34);
    final double glossOpacity = active ? 0.9 : (claimable ? 0.45 : 0.22);
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: <Widget>[
        Transform.translate(
          offset: shadowOffset,
          child: IgnorePointer(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: ColorFiltered(
                colorFilter: ColorFilter.matrix(
                  claimable ? _claimableShadow : _claimedShadow,
                ),
                child: image,
              ),
            ),
          ),
        ),
        image,
        _MaskedOverlay(
          image: image,
          opacity: foilOpacity,
          gradient: _foilGradient(tilt),
        ),
        _MaskedOverlay(
          image: image,
          opacity: glossOpacity,
          gradient: _glossGradient(tilt),
        ),
        if (active)
          _MaskedOverlay(
            image: image,
            opacity: 0.95,
            gradient: _spotlightGradient(tilt),
          ),
        if (showSparkles)
          _SparkleLayer(
            tilt: tilt,
            claimable: claimable,
            reduceMotion: reduceMotion,
            twinkle: twinkle,
          ),
      ],
    );
  }

  LinearGradient _foilGradient(PassportTilt tilt) {
    final double sx = tilt.active ? tilt.x * 0.35 : 0;
    final double sy = tilt.active ? tilt.y * 0.35 : 0;
    return LinearGradient(
      begin: Alignment(-0.9 + sx, -0.9 + sy),
      end: Alignment(0.9 + sx, 0.9 + sy),
      colors: const <Color>[
        Color(0x00FFE094),
        Color(0x8FFFE094),
        Color(0x809AF0E0),
        Color(0x7AFFBAD6),
        Color(0x70BEDAFF),
        Color(0x00BEDAFF),
      ],
      stops: const <double>[0.10, 0.28, 0.46, 0.62, 0.76, 0.90],
    );
  }

  LinearGradient _glossGradient(PassportTilt tilt) {
    final double angleDeg = tilt.active ? 115 + tilt.x * 26 - tilt.y * 14 : 118;
    final double rad = angleDeg * math.pi / 180;
    final double dx = math.cos(rad);
    final double dy = math.sin(rad);
    return LinearGradient(
      begin: Alignment(-dx, -dy),
      end: Alignment(dx, dy),
      colors: const <Color>[
        Color(0x00FFFFFF),
        Color(0x75FFFFFF),
        Color(0xA8FFFFFF),
        Color(0x2EFFFFFF),
        Color(0x00FFFFFF),
      ],
      stops: const <double>[0.34, 0.46, 0.50, 0.54, 0.66],
    );
  }

  RadialGradient _spotlightGradient(PassportTilt tilt) {
    return RadialGradient(
      center: Alignment(tilt.x * 0.84, tilt.y * 0.84),
      radius: 0.62,
      colors: const <Color>[
        Color(0xBFFFFFFF),
        Color(0x38FFFFFF),
        Color(0x00FFFFFF),
      ],
      stops: const <double>[0.0, 0.48, 1.0],
    );
  }
}

class _MaskedOverlay extends StatelessWidget {
  const _MaskedOverlay({
    required this.image,
    required this.gradient,
    required this.opacity,
  });

  final Widget image;
  final Gradient gradient;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (Rect bounds) => gradient.createShader(bounds),
          child: image,
        ),
      ),
    );
  }
}

class _SparkleLayer extends StatelessWidget {
  const _SparkleLayer({
    required this.tilt,
    required this.claimable,
    required this.reduceMotion,
    required this.twinkle,
  });

  final PassportTilt tilt;
  final bool claimable;
  final bool reduceMotion;
  final double twinkle;

  @override
  Widget build(BuildContext context) {
    final bool animated = !reduceMotion && (claimable || tilt.active);
    final Offset parallax = tilt.active
        ? Offset(tilt.x * 5, tilt.y * 5)
        : Offset.zero;
    final double pulseA = animated
        ? 0.5 - 0.5 * math.cos(twinkle * 2 * math.pi)
        : 0;
    final double phaseB = (twinkle + 0.35) % 1.0;
    final double pulseB = animated
        ? 0.5 - 0.5 * math.cos(phaseB * 2 * math.pi)
        : 0;
    final double opacityA = animated ? 0.18 + 0.77 * pulseA : 0.45;
    final double opacityB = animated ? 0.18 + 0.77 * pulseB : 0.35;
    final double scaleA = animated ? 0.75 + 0.4 * pulseA : 1;
    final double scaleB = animated ? 0.75 + 0.4 * pulseB : 1;
    final double angleA = animated ? pulseA * 12 * math.pi / 180 : 0;
    final double angleB = animated ? pulseB * 12 * math.pi / 180 : 0;
    return Transform.translate(
      offset: parallax,
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double w = constraints.maxWidth;
            final double h = constraints.maxHeight;
            return Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  top: h * 0.06,
                  right: w * 0.08,
                  width: w * 0.14,
                  height: h * 0.14,
                  child: _Twinkle(
                    opacity: opacityA,
                    scale: scaleA,
                    angle: angleA,
                    fill: const Color(0xFFFFF7D6),
                    stroke: const Color(0xFFE5B94B),
                  ),
                ),
                Positioned(
                  bottom: h * 0.10,
                  left: w * 0.07,
                  width: w * 0.11,
                  height: h * 0.11,
                  child: _Twinkle(
                    opacity: opacityB,
                    scale: scaleB,
                    angle: angleB,
                    fill: const Color(0xFFFFFFFF),
                    stroke: const Color(0xFF98C4B4),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Twinkle extends StatelessWidget {
  const _Twinkle({
    required this.opacity,
    required this.scale,
    required this.angle,
    required this.fill,
    required this.stroke,
  });

  final double opacity;
  final double scale;
  final double angle;
  final Color fill;
  final Color stroke;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Transform.rotate(
        angle: angle,
        child: Transform.scale(
          scale: scale,
          child: CustomPaint(
            painter: _SparklePainter(fill: fill, stroke: stroke),
          ),
        ),
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter({required this.fill, required this.stroke});

  final Color fill;
  final Color stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final double u = size.shortestSide / 24;
    canvas.save();
    canvas.scale(u);
    final Path path = Path()
      ..moveTo(12, 2)
      ..quadraticBezierTo(12, 12, 22, 12)
      ..quadraticBezierTo(12, 12, 12, 22)
      ..quadraticBezierTo(12, 12, 2, 12)
      ..quadraticBezierTo(12, 12, 12, 2)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = stroke,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.stroke != stroke;
}
