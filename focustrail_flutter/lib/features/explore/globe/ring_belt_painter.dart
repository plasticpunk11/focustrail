import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';
import 'globe_projection.dart';
import 'globe_timeline.dart';

/// 行星带在球体前/后的拆分绘制（B2）：远半在球体之前画，近半在球体之后画。
enum RingHalf { far, near }

/// 行星尘环带 + Cassini 缝 + 地球本影（对应参考 shaders.ts:1168-1278）。
class RingBeltPainter extends CustomPainter {
  RingBeltPainter({
    required this.camera,
    required this.timeSeconds,
    required this.reducedMotion,
    required this.half,
    this.opacity = 1.0,
    this.visible = true,
  });

  final GlobeCamera camera;
  final double timeSeconds;
  final bool reducedMotion;
  final RingHalf half;
  final double opacity;
  final bool visible;

  static const double _inner = 1.24;
  static const double _outer = 1.62;
  static const int _radialSteps = 52;
  static const int _angularSteps = 144;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.ring_cpu_far');
    try {
      if (!visible || opacity <= 0.01) return;
      final projection = GlobeProjection(camera: camera, size: size);
      final double t = reducedMotion ? 0.0 : timeSeconds;
      final Vec3 sun = camera.sunDirection;
      final Color innerColor = CinematicGlobeTokens.hexColor(
        CinematicGlobeTokens.moodRingInnerColor,
      );
      final Color outerColor = CinematicGlobeTokens.hexColor(
        CinematicGlobeTokens.moodRingOuterColor,
      );
      final Color accent = CinematicGlobeTokens.hexColor(
        CinematicGlobeTokens.moodRingAccentColor,
      );
      final Color twilight = CinematicGlobeTokens.hexColor(
        CinematicGlobeTokens.moodTwilightWarm,
      );
      // A3 止血：参考 shaders.ts:1250 的 alpha = opticalDepth * azimuthBreath *
      // (uOpacity * 0.48)，旧值 0.07 让整条环偏暗约 6.9 倍（ringHorizon 比参考暗 0.03–0.05）。
      final double baseAlpha =
          CinematicGlobeTokens.moodRingOpacity * 0.48 * opacity;

      final List<Offset> positions = <Offset>[];
      final List<Color> colors = <Color>[];
      final List<bool> usable = <bool>[];
      final List<int> indices = <int>[];
      const int row = _angularSteps + 1;

      for (var ir = 0; ir <= _radialSteps; ir++) {
        final double rT = ir / _radialSteps;
        final double radius = _inner + (_outer - _inner) * rT;
        final double innerFade = smoothstep(0.0, 0.22, rT);
        final double outerFade = smoothstep(1.0, 0.72, rT);
        final double ribbonA =
            math.exp(-math.pow((rT - 0.30) / 0.085, 2)) * 0.42;
        final double ribbonB =
            math.exp(-math.pow((rT - 0.54) / 0.068, 2)) * 0.78;
        final double ribbonC =
            math.exp(-math.pow((rT - 0.76) / 0.052, 2)) * 0.34;
        final double gossamer =
            smoothstep(0.08, 0.45, rT) *
            (1 - smoothstep(0.55, 0.96, rT)) *
            0.14;
        final double fineGrain =
            0.86 +
            0.10 * math.sin(rT * 72.0) +
            0.04 * math.cos(rT * 138.0 + 0.9);
        final double baseDepth =
            (ribbonA + ribbonB + ribbonC + gossamer) *
            fineGrain *
            innerFade *
            outerFade;

        for (var ia = 0; ia <= _angularSteps; ia++) {
          final double theta = ia / _angularSteps * math.pi * 2;
          final Vec3 local = Vec3(
            math.cos(theta) * radius,
            0,
            math.sin(theta) * radius,
          );
          final Vec3 world = Vec3.applyEulerXyz(local, 0.26, 0.14, -0.34);
          final Offset? screen = projection.project(world);
          if (screen == null) {
            positions.add(Offset.zero);
            colors.add(const Color(0x00000000));
            usable.add(false);
            continue;
          }
          final double azimuthBreath =
              0.48 + 0.52 * math.pow(0.5 + 0.5 * math.sin(theta + 0.65), 0.85);
          final ({double shadow, double refract}) sh =
              GlobeProjection.earthShadow(world, sun);
          final double effShadow = 0.22 + 0.78 * sh.shadow;
          final double sparklePhase =
              ((theta / (math.pi * 2) - t * 0.016) % 1.0).abs();
          final double glintWave =
              math.exp(-((sparklePhase - 0.5).abs()) * 52.0) * 0.22;

          Color col = Color.lerp(
            innerColor,
            outerColor,
            smoothstep(0.18, 0.84, rT),
          )!;
          col = Color.lerp(
            col,
            accent,
            (glintWave + ribbonB * 0.16).clamp(0.0, 1.0),
          )!;
          col = Color.lerp(col, twilight, (sh.refract * 0.28).clamp(0.0, 1.0))!;
          final double alpha =
              (baseDepth * azimuthBreath * baseAlpha * effShadow).clamp(
                0.0,
                0.26,
              ) *
              opacity;
          positions.add(screen);
          colors.add(col.withValues(alpha: alpha.clamp(0.0, 1.0)));
          usable.add(true);
        }
      }

      for (var ir = 0; ir < _radialSteps; ir++) {
        for (var ia = 0; ia < _angularSteps; ia++) {
          final int a = ir * row + ia;
          final int b = a + 1;
          final int c = a + row;
          final int d = c + 1;
          if (!usable[a] || !usable[b] || !usable[c] || !usable[d]) continue;
          // 以单元中心相对球心的深度决定远/近半：world·forward < 0 为远半
          final double rT0 = ir / _radialSteps;
          final double ang = (ia + 0.5) / _angularSteps * math.pi * 2;
          final Vec3 world = _ringWorld(rT0 + 0.5 / _radialSteps, ang);
          final bool isFar = world.dot(projection.forward) < 0;
          if ((half == RingHalf.far) != isFar) continue;
          // A3：按单元中心的 occludedByEarth 剔除会在球缘切出锯齿/断口，
          // 改由「环平面远半先画、地球后画」+ 近半逐像素 shader 遮挡负责。
          indices
            ..add(a)
            ..add(c)
            ..add(b)
            ..add(b)
            ..add(c)
            ..add(d);
        }
      }
      if (indices.isEmpty) return;
      final ui.Vertices vertices = ui.Vertices(
        ui.VertexMode.triangles,
        positions,
        colors: colors,
        indices: indices,
      );
      canvas.drawVertices(vertices, BlendMode.srcOver, Paint());
      vertices.dispose();
    } finally {
      globeTimelineFinish();
    }
  }

  static Vec3 _ringWorld(double rT, double angle) {
    final double radius = _inner + (_outer - _inner) * rT;
    final Vec3 local = Vec3(
      math.cos(angle) * radius,
      0,
      math.sin(angle) * radius,
    );
    return Vec3.applyEulerXyz(local, 0.26, 0.14, -0.34);
  }

  @override
  bool shouldRepaint(RingBeltPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.reducedMotion != reducedMotion ||
      oldDelegate.half != half ||
      oldDelegate.opacity != opacity ||
      oldDelegate.visible != visible;
}

/// 720 颗开普勒尘粒 + 3 条发丝轨道弧（对应参考 shaders.ts:1281-1516）。
class OrbitDustPainter extends CustomPainter {
  OrbitDustPainter({
    required this.camera,
    required this.timeSeconds,
    required this.reducedMotion,
    this.opacity = 1.0,
    this.visible = true,
  });

  final GlobeCamera camera;
  final double timeSeconds;
  final bool reducedMotion;
  final double opacity;
  final bool visible;

  static const int _count = 720;

  static List<_Dust>? _dustCache;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.orbit_dust');
    try {
      if (!visible || opacity <= 0.03) return;
      final projection = GlobeProjection(camera: camera, size: size);
      final double t = reducedMotion ? 0.0 : timeSeconds;
      final Vec3 sun = camera.sunDirection;
      _paintGuides(canvas, projection, t);
      _paintDust(canvas, projection, t, sun);
    } finally {
      globeTimelineFinish();
    }
  }

  void _paintDust(
    Canvas canvas,
    GlobeProjection projection,
    double t,
    Vec3 sun,
  ) {
    final List<_Dust> dust = _dustCache ??= _buildDust();
    final Color dustColor = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodRingDustColor,
    );
    final Color accent = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodRingAccentColor,
    );
    final List<List<double>> buckets = List<List<double>>.generate(
      3,
      (_) => <double>[],
    );
    final List<double> alphaSum = <double>[0, 0, 0];
    final List<int> alphaCount = <int>[0, 0, 0];

    for (final _Dust d in dust) {
      final double omega = 0.032 / math.pow(math.max(d.radius, 0.5), 1.5);
      final double theta = d.angle + t * omega;
      final Vec3 local = Vec3(
        math.cos(theta) * d.radius,
        d.height,
        math.sin(theta) * d.radius,
      );
      final Vec3 world = Vec3.applyEulerXyz(local, 0.26, 0.14, -0.34);
      if (projection.occludedByEarth(world)) continue;
      final Offset? p = projection.project(world);
      if (p == null) continue;
      if (p.dx < -6 ||
          p.dy < -6 ||
          p.dx > projection.size.width + 6 ||
          p.dy > projection.size.height + 6) {
        continue;
      }
      final double depth =
          projection.camera.distance - world.dot(projection.forward);
      if (depth <= 0.2) continue;
      final ({double shadow, double refract}) sh = GlobeProjection.earthShadow(
        world,
        sun,
      );
      final double effShadow = 0.22 + 0.78 * sh.shadow;
      final double twinkle =
          0.48 +
          0.52 * (0.5 + 0.5 * math.sin(t * (0.8 + d.tint * 0.9) + d.phase));
      final double alpha = twinkle * effShadow * 0.26 * opacity;
      if (alpha < 0.008) continue;
      final double sizePx = d.size * (4.6 / depth) * 1.2;
      final int bucket = sizePx < 1.4 ? 0 : (sizePx < 2.6 ? 1 : 2);
      buckets[bucket]
        ..add(p.dx)
        ..add(p.dy);
      alphaSum[bucket] += alpha;
      alphaCount[bucket] += 1;
    }
    for (var i = 0; i < 3; i++) {
      final List<double> raw = buckets[i];
      if (raw.isEmpty) continue;
      final double avgAlpha = alphaSum[i] / alphaCount[i];
      final Color col = Color.lerp(dustColor, accent, 0.25 * i)!;
      final Paint paint = Paint()
        ..strokeWidth = 0.9 + i * 0.8
        ..strokeCap = StrokeCap.round
        ..color = col.withValues(alpha: avgAlpha.clamp(0.0, 1.0));
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.fromList(raw),
        paint,
      );
    }
  }

  void _paintGuides(Canvas canvas, GlobeProjection projection, double t) {
    final Color guide = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodRingGuideColor,
    );
    final Color accent = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodRingAccentColor,
    );
    const List<List<double>> rings = <List<double>>[
      // radius, width, dash, extraTiltX, extraTiltY, extraTiltZ, opacityScale
      <double>[1.23, 0.0030, 0, 0, 0, 0, 1.0],
      <double>[1.66, 0.0026, 40, 0, 0, 0, 0.78],
      <double>[1.80, 0.0022, 0, 0.14, -0.3, 0.16, 0.42],
    ];
    for (final List<double> cfg in rings) {
      final double radius = cfg[0];
      final double width = cfg[1];
      final int dash = cfg[2].toInt();
      final double ox = cfg[3], oy = cfg[4], oz = cfg[5];
      final double op =
          CinematicGlobeTokens.moodRingGuideOpacity * cfg[6] * opacity * 0.35;
      const int steps = 200;
      Offset? prev;
      bool prevVisible = false;
      for (var i = 0; i <= steps; i++) {
        final double theta = i / steps * math.pi * 2;
        final Vec3 local = Vec3(
          math.cos(theta) * radius,
          0,
          math.sin(theta) * radius,
        );
        Vec3 world = Vec3.applyEulerXyz(local, 0.26, 0.14, -0.34);
        if (ox != 0 || oy != 0 || oz != 0) {
          world = Vec3.applyEulerXyz(world, ox, oy, oz);
        }
        final Offset? p = projection.project(world);
        final bool here = p != null && !projection.occludedByEarth(world);
        if (dash > 0) {
          final double phase = (i / steps) * dash;
          final double frac = phase - phase.floor();
          if (frac < 0.18 || frac > 0.92) {
            prev = p;
            prevVisible = false;
            continue;
          }
        }
        if (p != null && prev != null && here && prevVisible) {
          final double scale = projection.scaleAt(world);
          final double glint = math.exp(
            -((((i / steps - t * 0.022) % 1.0).abs() - 0.5).abs()) * 75.0,
          );
          canvas.drawLine(
            prev,
            p,
            Paint()
              ..strokeWidth = math.max(0.6, width * scale)
              ..strokeCap = StrokeCap.round
              ..color = Color.lerp(
                guide,
                accent,
                glint * 0.65,
              )!.withValues(alpha: (op * (0.6 + glint * 1.4)).clamp(0.0, 1.0)),
          );
        }
        prev = p;
        prevVisible = here;
      }
    }
  }

  static List<_Dust> _buildDust() {
    var s = 419931;
    double rand() {
      s = (s * 16807) % 2147483647;
      return (s - 1) / 2147483646;
    }

    final List<_Dust> out = <_Dust>[];
    for (var i = 0; i < _count; i++) {
      double t = rand();
      if (t > 0.59 && t < 0.67) {
        t = t < 0.63 ? 0.54 - rand() * 0.18 : 0.70 + rand() * 0.16;
      }
      final double r = 1.24 + t * (1.66 - 1.24);
      final double ang = rand() * math.pi * 2;
      final double h =
          (rand() - 0.5) * (0.012 + t * 0.022) * (rand() > 0.25 ? 0.6 : 1.0);
      final double size = 0.72 + math.pow(rand(), 4.2) * 1.85;
      final double phase = rand() * math.pi * 2;
      final double tint = rand();
      out.add(_Dust(r, ang, h, size, phase, tint));
    }
    return out;
  }

  @override
  bool shouldRepaint(OrbitDustPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.reducedMotion != reducedMotion ||
      oldDelegate.opacity != opacity ||
      oldDelegate.visible != visible;
}

class _Dust {
  const _Dust(
    this.radius,
    this.angle,
    this.height,
    this.size,
    this.phase,
    this.tint,
  );
  final double radius;
  final double angle;
  final double height;
  final double size;
  final double phase;
  final double tint;
}
