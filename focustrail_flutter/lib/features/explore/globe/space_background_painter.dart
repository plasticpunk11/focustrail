import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';
import 'globe_projection.dart';

/// 4200 星场数据（B3）：`assets/globe/starfield.json` 与参考 shaders.ts:1650-1799
/// 同种子 88123，含 44% 银道面聚集与 65 颗带 Airy 四芒的 hero 星。
class StarfieldData {
  const StarfieldData(this.stars, this.heroCount);

  final List<StarPoint> stars;
  final int heroCount;

  static StarfieldData? _cache;

  static Future<StarfieldData> load() async {
    final cached = _cache;
    if (cached != null) return cached;
    final String raw = await rootBundle.loadString(
      'assets/globe/starfield.json',
    );
    final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
    final List<dynamic> list = json['stars'] as List<dynamic>;
    final List<StarPoint> stars = <StarPoint>[];
    var hero = 0;
    for (final dynamic item in list) {
      final List<dynamic> v = item as List<dynamic>;
      final point = StarPoint(
        dir: Vec3(
          (v[0] as num).toDouble(),
          (v[1] as num).toDouble(),
          (v[2] as num).toDouble(),
        ),
        size: (v[3] as num).toDouble(),
        colorIndex: (v[4] as num).toInt(),
        phase: (v[5] as num).toDouble(),
        hero: (v[6] as num).toInt() == 1,
      );
      if (point.hero) hero++;
      stars.add(point);
    }
    final data = StarfieldData(stars, hero);
    _cache = data;
    return data;
  }
}

class StarPoint {
  const StarPoint({
    required this.dir,
    required this.size,
    required this.colorIndex,
    required this.phase,
    required this.hero,
  });

  final Vec3 dir;
  final double size;
  final int colorIndex;
  final double phase;
  final bool hero;
}

/// 深空层：银河星云、4200 星场、4 条流星、太阳角辉。
///
/// 全部在屏幕空间按相机透视投影绘制，随地球朝向同步移动；不修改参考色值。
class SpaceBackgroundPainter extends CustomPainter {
  SpaceBackgroundPainter({
    required this.camera,
    required this.starfield,
    required this.timeSeconds,
    required this.reducedMotion,
    this.opacity = 1.0,
  });

  final GlobeCamera camera;
  final StarfieldData starfield;
  final double timeSeconds;
  final bool reducedMotion;
  final double opacity;

  static const List<Color> _starColors = <Color>[
    Color(0xFFA8CBFF),
    Color(0xFFEDF4FF),
    Color(0xFFFFF5E4),
    Color(0xFFFFD3A1),
    Color(0xFFFFB58E),
  ];

  static const List<List<double>> _meteors = <List<double>>[
    // startX, startY, startZ, dirX, dirY, dirZ, period, offset, speed
    <double>[-18, 12, -26, 0.86, -0.45, 0.14, 11.5, 1.5, 19],
    <double>[16, 14, -29, -0.82, -0.51, 0.18, 15.0, 6.2, 22],
    <double>[-12, -6, -24, 0.91, 0.31, -0.10, 18.5, 10.4, 17],
    <double>[20, 4, -27, -0.88, -0.34, 0.22, 21.0, 3.9, 24],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final projection = GlobeProjection(camera: camera, size: size);
    canvas.drawColor(
      CinematicGlobeTokens.hexColor(
        CinematicGlobeTokens.moodSpaceBg,
      ).withValues(alpha: opacity),
      BlendMode.srcOver,
    );
    _paintNebula(canvas, size, projection);
    _paintSun(canvas, size, projection);
    _paintStars(canvas, size, projection);
    _paintMeteors(canvas, size, projection);
  }

  void _paintNebula(Canvas canvas, Size size, GlobeProjection projection) {
    final Vec3 galN = const Vec3(0.38, 0.80, -0.46).normalized();
    final Vec3 galU = Vec3.cross(const Vec3(1, 0, 0), galN).normalized();
    final Vec3 galV = Vec3.cross(galN, galU).normalized();
    final Color tintA = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodNebulaTintA,
    );
    final Color tintB = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodNebulaTintB,
    );
    final Color milky = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodMilkyWayTint,
    );
    final Color core = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodMilkyWayCore,
    );
    final Color bg = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodSpaceBg,
    );
    final double vh = size.height;

    // 两条低亮星云带（对应参考 band1 / band2 方向）
    _softBlob(
      canvas,
      projection,
      const Vec3(0.55, 0.30, -0.78).normalized() * 68,
      tintA,
      0.15 * opacity,
      radiusPx: vh * 0.62,
    );
    _softBlob(
      canvas,
      projection,
      const Vec3(-0.62, -0.22, -0.70).normalized() * 68,
      tintB,
      0.12 * opacity,
      radiusPx: vh * 0.60,
    );

    // 银河斜带：沿银道面撒两类软斑 + 暖核 + 暗裂
    final math.Random rnd = math.Random(77123);
    for (var i = 0; i < 150; i++) {
      final double ang = rnd.nextDouble() * math.pi * 2;
      final double spread =
          (rnd.nextDouble() + rnd.nextDouble() + rnd.nextDouble() - 1.5) * 0.30;
      final Vec3 dir =
          (galU * math.cos(ang) + galV * math.sin(ang) + galN * spread)
              .normalized();
      final double radius = vh * (0.035 + rnd.nextDouble() * 0.11);
      final bool isCore = i % 11 == 0;
      final Color col = isCore ? core : (i.isEven ? milky : tintA);
      final double a =
          (isCore ? 0.050 : 0.030 + rnd.nextDouble() * 0.050) * opacity;
      _softBlob(canvas, projection, dir * 68, col, a, radiusPx: radius);
    }
    // 暗裂：用背景色软斑压暗带心，形成 Great Rift
    for (var i = 0; i < 26; i++) {
      final double ang = rnd.nextDouble() * math.pi * 2;
      final Vec3 dir = (galU * math.cos(ang) + galV * math.sin(ang))
          .normalized();
      _softBlob(
        canvas,
        projection,
        dir * 68,
        bg,
        0.14 * opacity,
        radiusPx: vh * (0.03 + rnd.nextDouble() * 0.05),
        blend: BlendMode.srcOver,
      );
    }
  }

  void _softBlob(
    Canvas canvas,
    GlobeProjection projection,
    Vec3 world,
    Color color,
    double alpha, {
    required double radiusPx,
    BlendMode blend = BlendMode.plus,
  }) {
    if (alpha <= 0.001) return;
    final Offset? p = projection.project(world);
    if (p == null) return;
    final double pad = radiusPx * 1.2;
    final Rect rect = Rect.fromCircle(center: p, radius: pad);
    if (!rect.overlaps(Offset.zero & projection.size)) return;
    final Paint paint = Paint()
      ..blendMode = blend
      ..shader = ui.Gradient.radial(
        p,
        pad,
        <Color>[color.withValues(alpha: alpha), color.withValues(alpha: 0)],
        <double>[0.0, 1.0],
      );
    canvas.drawCircle(p, pad, paint);
  }

  void _paintSun(Canvas canvas, Size size, GlobeProjection projection) {
    final Vec3 sun = camera.sunDirection;
    final Offset? p = projection.project(sun * 68);
    if (p == null) return;
    final bool onScreen =
        p.dx > -size.width * 0.3 &&
        p.dx < size.width * 1.3 &&
        p.dy > -size.height * 0.3 &&
        p.dy < size.height * 1.3;
    if (!onScreen) return;
    final Color glow = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodSunGlowColor,
    );
    final double strength =
        CinematicGlobeTokens.moodSunGlowStrength * opacity * 0.55;
    final double r = size.height * 0.16;
    canvas.drawCircle(
      p,
      r,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          p,
          r,
          <Color>[
            glow.withValues(alpha: 0.22 * strength),
            glow.withValues(alpha: 0.05 * strength),
            glow.withValues(alpha: 0),
          ],
          <double>[0.0, 0.35, 1.0],
        ),
    );
    canvas.drawCircle(
      p,
      math.max(1.2, size.height * 0.004),
      Paint()
        ..blendMode = BlendMode.plus
        ..color = glow.withValues(alpha: 0.9 * opacity),
    );
  }

  void _paintStars(Canvas canvas, Size size, GlobeProjection projection) {
    final double rotY = reducedMotion ? 0.0 : timeSeconds * 0.0022;
    final double cosR = math.cos(rotY);
    final double sinR = math.sin(rotY);
    final List<List<double>> byColor = List<List<double>>.generate(
      _starColors.length,
      (_) => <double>[],
    );
    final List<(Offset, double, Color)> heroes = <(Offset, double, Color)>[];
    final double starAlpha = CinematicGlobeTokens.moodStarOpacityDay * opacity;

    for (final StarPoint s in starfield.stars) {
      final Vec3 rotated = rotY == 0
          ? s.dir
          : Vec3(
              s.dir.x * cosR + s.dir.z * sinR,
              s.dir.y,
              -s.dir.x * sinR + s.dir.z * cosR,
            );
      final Offset? p = projection.project(rotated * 68);
      if (p == null) continue;
      if (p.dx < -4 ||
          p.dy < -4 ||
          p.dx > size.width + 4 ||
          p.dy > size.height + 4) {
        continue;
      }
      final Color color = _starColors[s.colorIndex];
      if (s.hero) {
        heroes.add((p, s.size, color));
      } else {
        byColor[s.colorIndex]
          ..add(p.dx)
          ..add(p.dy);
      }
    }

    for (var i = 0; i < byColor.length; i++) {
      final List<double> raw = byColor[i];
      if (raw.isEmpty) continue;
      final Paint paint = Paint()
        ..blendMode = BlendMode.plus
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round
        ..color = _starColors[i].withValues(alpha: 0.62 * starAlpha);
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.fromList(raw),
        paint,
      );
    }

    for (final (Offset p, double sizePx, Color color) in heroes) {
      final double scale = (sizePx / 12.0).clamp(0.45, 1.6);
      final double a = 0.85 * starAlpha;
      final Paint glow = Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(
          p,
          7.0 * scale,
          <Color>[
            color.withValues(alpha: a),
            color.withValues(alpha: a * 0.25),
            color.withValues(alpha: 0),
          ],
          <double>[0.0, 0.4, 1.0],
        );
      canvas.drawCircle(p, 7.0 * scale, glow);
      final Paint spike = Paint()
        ..blendMode = BlendMode.plus
        ..strokeWidth = 0.8
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: a * 0.55);
      final double len = 9.0 * scale;
      canvas.drawLine(p + Offset(-len, 0), p + Offset(len, 0), spike);
      canvas.drawLine(p + Offset(0, -len), p + Offset(0, len), spike);
    }
  }

  void _paintMeteors(Canvas canvas, Size size, GlobeProjection projection) {
    if (reducedMotion) return;
    final double opacityBase =
        CinematicGlobeTokens.moodMeteorOpacity * 0.85 * opacity;
    for (final List<double> m in _meteors) {
      final double period = m[6];
      final double offset = m[7];
      final double speed = m[8];
      final double phase = (timeSeconds + offset) % period;
      const double active = 1.15;
      if (phase > active) continue;
      final double t = phase / active;
      final double env = math.sin(t * math.pi);
      final double a = env * env * opacityBase;
      if (a < 0.01) continue;
      final Vec3 start = Vec3(m[0], m[1], m[2]);
      final Vec3 dir = Vec3(m[3], m[4], m[5]).normalized();
      final Vec3 pos = start + dir * (t * speed);
      final Offset? p1 = projection.project(pos);
      final Offset? p2 = projection.project(pos - dir * 2.8);
      if (p1 == null || p2 == null) continue;
      final Rect rect = Rect.fromPoints(p1, p2).inflate(6);
      if (!rect.overlaps(Offset.zero & size)) continue;
      final Paint paint = Paint()
        ..blendMode = BlendMode.plus
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.8
        ..shader = ui.Gradient.linear(p2, p1, <Color>[
          const Color(0xFF8CCBFF).withValues(alpha: a * 0.15),
          const Color(0xFFEAF4FF).withValues(alpha: a),
        ]);
      canvas.drawLine(p2, p1, paint);
    }
  }

  @override
  bool shouldRepaint(SpaceBackgroundPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.reducedMotion != reducedMotion ||
      oldDelegate.opacity != opacity;
}
