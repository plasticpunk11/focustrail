import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';
import 'globe_projection.dart';
import 'globe_timeline.dart';

/// 4200 星场数据（B3）：`assets/globe/starfield.json` 与参考 shaders.ts:1650-1730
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

/// A4 星点图集：参考点精灵 PSF 按**实际像素尺寸**预烘（`tools/bake_globe_stars.py`）。
///
/// Flutter 无顶点着色器 / gl_PointSize，且把一张大精灵缩到 1–3px 会被双线性糊成
/// 方块（A4 首轮实测），因此按 1/2/3/4px 普通星与 8–16px hero 星逐个烘焙、
/// 运行时 1:1 贴图，只承载参考的逐星 `vAlpha × uGlobalOpacity` 闪烁（颜色 alpha）。
class StarSpriteDef {
  const StarSpriteDef({
    required this.kind,
    required this.size,
    required this.rect,
  });

  final String kind;
  final int size;
  final ui.Rect rect;
}

class StarSprites {
  StarSprites._(this.atlas, this.glow, this.spike);

  final ui.Image atlas;

  /// 按尺寸升序。
  final List<StarSpriteDef> glow;
  final List<StarSpriteDef> spike;

  static Future<ui.Image> _decode(String asset) async {
    final ByteData data = await rootBundle.load(asset);
    final ui.Codec codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
    );
    final ui.FrameInfo frame = await codec.getNextFrame();
    return frame.image;
  }

  static Future<StarSprites> load() async {
    final String raw = await rootBundle.loadString(
      'assets/globe/star_atlas.json',
    );
    final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
    final List<StarSpriteDef> glow = <StarSpriteDef>[];
    final List<StarSpriteDef> spike = <StarSpriteDef>[];
    for (final dynamic item in json['sprites'] as List<dynamic>) {
      final Map<String, dynamic> m = item as Map<String, dynamic>;
      final def = StarSpriteDef(
        kind: m['kind'] as String,
        size: (m['size'] as num).toInt(),
        rect: ui.Rect.fromLTWH(
          (m['x'] as num).toDouble(),
          (m['y'] as num).toDouble(),
          (m['w'] as num).toDouble(),
          (m['h'] as num).toDouble(),
        ),
      );
      (def.kind == 'spike' ? spike : glow).add(def);
    }
    final ui.Image atlas = await _decode('assets/globe/star_atlas.png');
    return StarSprites._(atlas, glow, spike);
  }

  /// 选最接近目标尺寸的预制精灵（超出范围取端点）。
  static StarSpriteDef pick(List<StarSpriteDef> defs, double size) {
    var best = defs.first;
    var bestDelta = (best.size - size).abs();
    for (final def in defs.skip(1)) {
      final delta = (def.size - size).abs();
      if (delta < bestDelta) {
        best = def;
        bestDelta = delta;
      }
    }
    return best;
  }

  StarSpriteDef pickFor(StarPoint star) => star.hero
      ? pick(spike, GlobeSpaceMath.pointSize(star.size))
      : pick(glow, GlobeSpaceMath.pointSize(star.size));

  void dispose() {
    atlas.dispose();
  }
}

/// A4 星场/暗角纯函数（参考 `shaders.ts:1730-1780` 与 `VignettePostShader`），
/// 供 painter 与单测共用同一套常量与公式。
class GlobeSpaceMath {
  const GlobeSpaceMath._();

  /// 参考 `starfield.rotation.y = elapsed * 0.0022`。
  static const double starSpinRadPerSec = 0.0022;

  static double rotationY(double timeSeconds) =>
      timeSeconds * starSpinRadPerSec;

  /// 参考 `mix(0.65, 1.45, fract(aPhase * 1.37))`。
  static double twinkleSpeed(double phase) => 0.65 + 0.80 * fract(phase * 1.37);

  /// 参考 `vAlpha = mix(0.36, 0.85, aSpike) + (0.48 - 0.16*aSpike) *
  /// (0.5 + 0.5*sin(uTime*speed + aPhase))`。
  static double starAlpha({
    required double phase,
    required double timeSeconds,
    required bool hero,
  }) {
    final double spike = hero ? 1.0 : 0.0;
    return 0.36 +
        0.49 * spike +
        (0.48 - 0.16 * spike) *
            (0.5 + 0.5 * math.sin(timeSeconds * twinkleSpeed(phase) + phase));
  }

  /// 参考 `starOpacityDay (0.48)` / `starOpacityNight (0.96)`。
  static double globalStarOpacity(GlobeLightingMode mode) =>
      mode == GlobeLightingMode.night
      ? CinematicGlobeTokens.moodStarOpacityNight
      : CinematicGlobeTokens.moodStarOpacityDay;

  /// 参考 `gl_PointSize = aSize * pixelRatio`（设备像素）；Flutter 逻辑坐标已含 DPR，
  /// 故此处只保底 1 逻辑像素，避免 sub-pixel 星点被过滤成噪声。
  static double pointSize(double aSize) => math.max(aSize, 1.0);

  /// 参考把整场景放在**线性 HDR** 里合成，最后由 OutputPass 统一 ACES + sRGB；
  /// 星点/流星是加色层，其最终 sRGB 亮度等价于 `srgbOetf(ACES(alpha·1.06/0.6))`。
  /// Flutter 直接在 sRGB 画布上叠加，故先把 alpha 预映射，避免「线性域 0.2 被当成
  /// sRGB 0.2」导致整片星点偏暗（A4 三轮实测：星点亮度只有参考的 1/3）。
  static double toneMapAlpha(double linear) {
    if (linear <= 0) return 0;
    final double v = linear * 1.06 / 0.6;
    final double fit =
        (v * (v + 0.0245786) - 0.000090537) /
        (v * (0.983729 * v + 0.4329510) + 0.238081);
    final double c = fit.clamp(0.0, 1.0);
    return c <= 0.0031308 ? 12.92 * c : 1.055 * math.pow(c, 1.0 / 2.4) - 0.055;
  }

  /// 参考 `VignettePostShader`：`rgb *= mix(0.66, 1.0, vig)`，
  /// `vig = clamp(1 - dot(uv, uv) * darkness, 0, 1)`。
  /// 返回等效的「压暗系数」k（0.66..1.0）；黑色叠加层的 alpha = 1 - k。
  static double vignetteFactor(
    double uvX,
    double uvY, {
    double offset = 1.06,
    double darkness = 0.18,
  }) {
    final double x = uvX * offset;
    final double y = uvY * offset;
    final double vig = (1.0 - (x * x + y * y) * darkness).clamp(0.0, 1.0);
    return 0.66 + (1.0 - 0.66) * vig;
  }

  static double fract(double v) => v - v.floorToDouble();
}

/// 深空层：星场（精灵批量绘制）+ 4 条流星；`space_cinematic.frag` 加载失败时
/// 回退到 B3 的银河软斑近似（`fallbackSky = true`）。
class SpaceBackgroundPainter extends CustomPainter {
  SpaceBackgroundPainter({
    required this.camera,
    required this.starfield,
    required this.timeSeconds,
    required this.reducedMotion,
    this.sprites,
    this.lightingMode = GlobeLightingMode.fusion,
    this.fallbackSky = false,
    this.opacity = 1.0,
  });

  final GlobeCamera camera;
  final StarfieldData starfield;
  final double timeSeconds;
  final bool reducedMotion;
  final StarSprites? sprites;
  final GlobeLightingMode lightingMode;

  /// 深空着色器不可用时用旧软斑近似补背景（不可用时才为 true）。
  final bool fallbackSky;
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
    globeTimelineStart('globe.paint.stars');
    try {
      final projection = GlobeProjection(camera: camera, size: size);
      if (fallbackSky) {
        canvas.drawColor(
          CinematicGlobeTokens.hexColor(
            CinematicGlobeTokens.moodSpaceBg,
          ).withValues(alpha: opacity),
          BlendMode.srcOver,
        );
        _paintNebulaFallback(canvas, size, projection);
        _paintSunFallback(canvas, size, projection);
      }
      _paintStars(canvas, size, projection);
      _paintMeteors(canvas, size, projection);
    } finally {
      globeTimelineFinish();
    }
  }

  /// 参考 `createStarfield`：星星绕 Y 以 0.0022 rad/s 旋转；逐星尺寸与闪烁同式。
  ///
  /// - `gl_PointSize = aSize * pixelRatio`（设备像素）⇒ Flutter 逻辑尺寸即 `aSize`
  ///   （`pixelRatio` 已由画布 DPR 承担），故不再乘 dpr、也不再用固定 1.7px 笔画。
  /// - `vAlpha = mix(0.36, 0.85, spike) + (0.48 - 0.16·spike)·(0.5 + 0.5·sin(t·speed+phase))`
  ///   其中 `speed = mix(0.65, 1.45, fract(phase·1.37))`，`spike` hero 星为 1。
  /// - 全局透明度 = `starOpacityDay (0.48)` / `starOpacityNight (0.96)`。
  void _paintStars(Canvas canvas, Size size, GlobeProjection projection) {
    final sprites = this.sprites;
    if (sprites == null) return;
    final double rotY = GlobeSpaceMath.rotationY(timeSeconds);
    final double cosR = math.cos(rotY);
    final double sinR = math.sin(rotY);
    final double globalOpacity =
        GlobeSpaceMath.globalStarOpacity(lightingMode) * opacity;

    final List<RSTransform> transforms = <RSTransform>[];
    final List<Rect> rects = <Rect>[];
    final List<Color> colors = <Color>[];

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
      if (p.dx < -24 ||
          p.dy < -24 ||
          p.dx > size.width + 24 ||
          p.dy > size.height + 24) {
        continue;
      }
      final double vAlpha = GlobeSpaceMath.starAlpha(
        phase: s.phase,
        timeSeconds: timeSeconds,
        hero: s.hero,
      );
      final double alpha = GlobeSpaceMath.toneMapAlpha(
        vAlpha * globalOpacity,
      ).clamp(0.0, 1.0);
      if (alpha <= 0.004) continue;
      final StarSpriteDef def = sprites.pickFor(s);
      final Rect rect = def.rect;
      // 参考点精灵落在整像素栅格；这里同样对齐像素，避免 1–4px 星点被半像素模糊。
      transforms.add(
        RSTransform(
          1.0,
          0.0,
          (p.dx - rect.width * 0.5).roundToDouble(),
          (p.dy - rect.height * 0.5).roundToDouble(),
        ),
      );
      rects.add(rect);
      colors.add(_starColors[s.colorIndex].withValues(alpha: alpha));
    }

    if (transforms.isEmpty) return;
    canvas.drawAtlas(
      sprites.atlas,
      transforms,
      rects,
      colors,
      BlendMode.modulate,
      null,
      Paint()
        ..blendMode = BlendMode.plus
        ..filterQuality = FilterQuality.low,
    );
  }

  void _paintMeteors(Canvas canvas, Size size, GlobeProjection projection) {
    if (reducedMotion) return;
    // 参考 meteorSystem.update(elapsed, mood.meteorOpacity * (night ? 1.0 : 0.35))
    final double opacityBase =
        CinematicGlobeTokens.moodMeteorOpacity *
        (lightingMode == GlobeLightingMode.night ? 1.0 : 0.35) *
        opacity;
    for (final List<double> m in _meteors) {
      final double period = m[6];
      final double offset = m[7];
      final double speed = m[8];
      final double phase = (timeSeconds + offset) % period;
      const double active = 1.15;
      if (phase > active) continue;
      final double t = phase / active;
      final double env = math.sin(t * math.pi);
      final double a = GlobeSpaceMath.toneMapAlpha(env * env * opacityBase);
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

  /// B3 回退：150 软斑银河 + 26 暗裂（仅深空着色器不可用时使用）。
  void _paintNebulaFallback(
    Canvas canvas,
    Size size,
    GlobeProjection projection,
  ) {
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

  void _paintSunFallback(Canvas canvas, Size size, GlobeProjection projection) {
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

  @override
  bool shouldRepaint(SpaceBackgroundPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.reducedMotion != reducedMotion ||
      oldDelegate.lightingMode != lightingMode ||
      oldDelegate.sprites != sprites ||
      oldDelegate.fallbackSky != fallbackSky ||
      oldDelegate.opacity != opacity;
}
