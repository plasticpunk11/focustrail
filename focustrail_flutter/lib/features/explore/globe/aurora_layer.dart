import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';
import 'globe_projection.dart';

/// 极光球壳帘幕（B2）：6 条折叠偶极帘幕，参数与参考 `GlobeViewport.tsx:552-589` 一致。
///
/// 参考实现是 Three.js 顶点 billow + 片元 fbm3 + 加色混合；Flutter 标准
/// FragmentProgram 无顶点着色器，这里用 `CustomPainter` 逐顶点几何 + 预计算
/// 噪声替代，保留四色光谱、细射线、亚暴行波、夜半球增强与球缘增强。
class AuroraLayerPainter extends CustomPainter {
  AuroraLayerPainter({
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

  static const List<List<double>> _curtains = <List<double>>[
    <double>[70.0, 0.165, 0.048, 0.4],
    <double>[66.8, 0.135, 0.056, 2.3],
    <double>[63.6, 0.105, 0.042, 4.1],
    <double>[-69.5, 0.155, 0.046, 1.7],
    <double>[-66.0, 0.125, 0.052, 3.6],
    <double>[-63.0, 0.095, 0.038, 5.5],
  ];

  static const int _columns = 192;
  static const int _bands = 12;
  static const double _baseRadius = 1.018;

  @override
  void paint(Canvas canvas, Size size) {
    if (!visible || opacity <= 0.01) return;
    final projection = GlobeProjection(camera: camera, size: size);
    final double t = reducedMotion ? 0.0 : timeSeconds;
    final Vec3 sun = camera.sunDirection;
    final Color edge = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodAuroraColorEdge,
    );
    final Color low = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodAuroraColorLow,
    );
    final Color mid = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodAuroraColorMid,
    );
    final Color high = CinematicGlobeTokens.hexColor(
      CinematicGlobeTokens.moodAuroraColorHigh,
    );

    for (final List<double> cfg in _curtains) {
      final double lat = cfg[0];
      final double height = cfg[1];
      final double wave = cfg[2];
      final double seed = cfg[3];
      final double latRad = lat * math.pi / 180;
      const int row = _columns + 1;

      final List<Offset> positions = <Offset>[];
      final List<Color> colors = <Color>[];
      final List<int> indices = <int>[];
      final List<int> rowStart = <int>[];
      final List<bool> usable = <bool>[];

      for (var iy = 0; iy <= _bands; iy++) {
        rowStart.add(positions.length);
        final double v = iy / _bands;
        for (var ix = 0; ix <= _columns; ix++) {
          final double u = ix / _columns;
          final double angle = u * math.pi * 2;
          final Vec3 pos = _position(
            latRad: latRad,
            height: height,
            wave: wave,
            seed: seed,
            angle: angle,
            v: v,
            t: t,
          );
          final Offset? screen = projection.project(pos);
          if (screen == null) {
            positions.add(Offset.zero);
            colors.add(const Color(0x00000000));
            usable.add(false);
            continue;
          }
          // 极光整体绘制在地球之前，由不透明的球面自然遮挡背面；
          // 不做逐顶点遮挡剔除，避免遮挡边界在网格上切出直线硬边。
          final double streaky = _columnFactor(angle, seed, t);
          final double alpha = _alpha(
            u: u,
            v: v,
            angle: angle,
            seed: seed,
            t: t,
            pos: pos,
            sun: sun,
            projection: projection,
            columnFactor: streaky,
          );
          positions.add(screen);
          colors.add(
            _spectrum(
              edge,
              low,
              mid,
              high,
              v,
            ).withValues(alpha: alpha.clamp(0.0, 1.0)),
          );
          usable.add(true);
        }
      }

      for (var iy = 0; iy < _bands; iy++) {
        for (var ix = 0; ix < _columns; ix++) {
          final int a = iy * row + ix;
          final int b = a + 1;
          final int c = a + row;
          final int d = c + 1;
          if (!usable[a] || !usable[b] || !usable[c] || !usable[d]) continue;
          indices
            ..add(a)
            ..add(c)
            ..add(b)
            ..add(b)
            ..add(c)
            ..add(d);
        }
      }
      if (indices.isEmpty) continue;

      final ui.Vertices vertices = ui.Vertices(
        ui.VertexMode.triangles,
        positions,
        colors: colors,
        indices: indices,
      );
      canvas.drawVertices(
        vertices,
        BlendMode.srcOver,
        Paint()..blendMode = BlendMode.plus,
      );
      vertices.dispose();
    }
  }

  Vec3 _position({
    required double latRad,
    required double height,
    required double wave,
    required double seed,
    required double angle,
    required double v,
    required double t,
  }) {
    final double wobble =
        math.sin(angle * 2.0 + seed) * wave +
        math.cos(angle * 4.0 - seed * 1.4) * (wave * 0.58) +
        math.sin(angle * 7.0 + seed * 2.3) * (wave * 0.34) +
        math.cos(angle * 11.0 - seed * 0.9) * (wave * 0.16);
    final double effLat = latRad + (latRad >= 0 ? wobble : -wobble);
    final double rScale = _baseRadius + math.pow(v, 1.08) * height;
    final double cosLat = math.cos(effLat);
    final double sinLat = math.sin(effLat);
    final double drift =
        math.sin(angle * 3.0 + t * 0.45 + seed) * 0.032 +
        math.sin(angle * 8.0 - t * 0.34 + seed * 1.9) * 0.016 +
        math.cos(angle * 14.0 + t * 0.24 - seed * 0.7) * 0.007;
    final double radOffset = drift * (0.25 + v * 1.05);
    final Vec3 local = Vec3(
      rScale * cosLat * math.cos(angle) + math.cos(angle) * radOffset,
      rScale * sinLat,
      rScale * cosLat * math.sin(angle) + math.sin(angle) * radOffset,
    );
    return Vec3.applyEulerXyz(local, 0.09, 0.0, 0.20);
  }

  double _columnFactor(double angle, double seed, double t) {
    final double warp =
        valueNoise2D(
              math.cos(angle) * 2.5 + t * 0.11,
              math.sin(angle) * 2.5,
              7,
            ) *
            0.6 +
        valueNoise2D(
              math.cos(angle) * 5.0 - t * 0.06,
              math.sin(angle) * 5.0 + seed,
              19,
            ) *
            0.4;
    final double fine =
        valueNoise2D(
              math.cos(angle) * 20.0,
              math.sin(angle) * 20.0 + t * 0.18 + warp * 3.1,
              11,
            ) *
            0.72 +
        valueNoise2D(
              math.cos(angle) * 28.0,
              math.sin(angle) * 28.0 + t * 0.22 + warp * 2.6,
              23,
            ) *
            0.28;
    final double micro = valueNoise2D(
      math.cos(angle) * 32.0,
      math.sin(angle) * 32.0 + t * 0.26 + warp * 2.0,
      13,
    );
    final double streaks =
        0.45 + 0.55 * smoothstep(0.18, 0.72, fine) * (0.72 + 0.28 * micro);
    final double substorm =
        0.58 +
        0.55 *
            math.pow(0.5 + 0.5 * math.sin(angle * 2.0 - t * 0.65 + seed), 2.8);
    final double arcMask =
        0.40 +
        0.60 *
            smoothstep(
              0.18,
              0.70,
              valueNoise2D(angle * 1.5 + seed, t * 0.045 + 1.3, 31),
            );
    return (0.28 + 0.95 * streaks) * arcMask * substorm;
  }

  double _alpha({
    required double u,
    required double v,
    required double angle,
    required double seed,
    required double t,
    required Vec3 pos,
    required Vec3 sun,
    required GlobeProjection projection,
    required double columnFactor,
  }) {
    // 参考下缘从 0 渐入；这里保留 0.30 的底缘亮度，避免帘幕与球缘之间出现黑缝。
    final double lowEdge = 0.30 + 0.70 * smoothstep(0.0, 0.09, v);
    final double upperFade = math.pow(math.max(1.0 - v, 0.0), 1.65).toDouble();
    final double baseBright =
        smoothstep(0.03, 0.12, v) * smoothstep(0.28, 0.10, v);
    final double vGrad = lowEdge * upperFade * (1.0 + baseBright * 0.85);
    final Vec3 n = pos.normalized();
    final double ndl = n.dot(sun);
    final double nightBoost = mix(1.30, 0.16, smoothstep(-0.18, 0.36, ndl));
    final Vec3 view = projection.eye - pos;
    final double viewDot = n.dot(view.normalized()).abs();
    final double viewSoft = mix(0.32, 1.0, smoothstep(0.05, 0.58, viewDot));
    final double limbBoost = 0.78 + 0.65 * (1.0 - viewDot);
    final double alpha =
        vGrad *
        columnFactor *
        nightBoost *
        viewSoft *
        limbBoost *
        CinematicGlobeTokens.moodAuroraOpacity *
        0.72 *
        opacity;
    return alpha;
  }

  Color _spectrum(Color edge, Color low, Color mid, Color high, double v) {
    Color col = Color.lerp(edge, low, smoothstep(0.02, 0.17, v))!;
    col = Color.lerp(col, mid, smoothstep(0.28, 0.56, v))!;
    col = Color.lerp(col, high, smoothstep(0.52, 0.94, v))!;
    return col;
  }

  @override
  bool shouldRepaint(AuroraLayerPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.reducedMotion != reducedMotion ||
      oldDelegate.opacity != opacity ||
      oldDelegate.visible != visible;
}

/// A3 极光渲染器：`aurora_cinematic.frag`（磁坐标 2.5D 体积步进）。
///
/// 与 [AuroraLayerPainter]（B2 顶点帘幕，保留为回退）相比：帘幕不再是 192×12
/// 折面，球缘是逐像素细丝而不是矩形硬条；绘制顺序移到地球之后，按射线-地球
/// 交点 t 逐像素遮挡，正面帘幕不再被球面整片盖掉。
class AuroraRenderer {
  AuroraRenderer._({
    required this.program,
    required this.shader,
    required this.glowShader,
    required this.floats,
    required this.glowFloats,
    required this.vec2s,
    required this.glowVec2s,
    required this.vec3s,
    required this.glowVec3s,
  });

  final ui.FragmentProgram program;
  final ui.FragmentShader shader;
  final ui.FragmentShader glowShader;
  final Map<String, ui.UniformFloatSlot> floats;
  final Map<String, ui.UniformFloatSlot> glowFloats;
  final Map<String, ui.UniformVec2Slot> vec2s;
  final Map<String, ui.UniformVec2Slot> glowVec2s;
  final Map<String, ui.UniformVec3Slot> vec3s;
  final Map<String, ui.UniformVec3Slot> glowVec3s;

  /// 参考 `auroraSpinGroup.rotation.y = elapsed * 0.020`。
  static const double spinRate = 0.020;

  static double _srgbToLinear(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

  static void _setColor(
    Map<String, ui.UniformVec3Slot> slots,
    String name,
    String hex,
  ) {
    final c = CinematicGlobeTokens.hexColor(hex);
    slots[name]!.set(
      _srgbToLinear(c.r),
      _srgbToLinear(c.g),
      _srgbToLinear(c.b),
    );
  }

  static Future<AuroraRenderer> load() async {
    final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
      'shaders/aurora_cinematic.frag',
    );
    final ui.FragmentShader shader = program.fragmentShader();
    final ui.FragmentShader glowShader = program.fragmentShader();

    const floatNames = <String>[
      'uRadius',
      'uDistance',
      'uTime',
      'uOpacity',
      'uTerminatorEnabled',
      'uNightWeight',
      'uGlowOnly',
      'uAuroraSpin',
    ];
    const vec2Names = <String>['uCenter'];
    const vec3Names = <String>[
      'uCamRight',
      'uCamUp',
      'uCamForward',
      'uSunDir',
      'uAuroraTilt',
      'uColorEdge',
      'uColorLow',
      'uColorMid',
      'uColorHigh',
    ];

    final floats = {for (final n in floatNames) n: shader.getUniformFloat(n)};
    final vec2s = {for (final n in vec2Names) n: shader.getUniformVec2(n)};
    final vec3s = {for (final n in vec3Names) n: shader.getUniformVec3(n)};
    final glowFloats = {
      for (final n in floatNames) n: glowShader.getUniformFloat(n),
    };
    final glowVec2s = {
      for (final n in vec2Names) n: glowShader.getUniformVec2(n),
    };
    final glowVec3s = {
      for (final n in vec3Names) n: glowShader.getUniformVec3(n),
    };

    return AuroraRenderer._(
      program: program,
      shader: shader,
      glowShader: glowShader,
      floats: floats,
      glowFloats: glowFloats,
      vec2s: vec2s,
      glowVec2s: glowVec2s,
      vec3s: vec3s,
      glowVec3s: glowVec3s,
    );
  }

  ui.FragmentShader buildShader({
    required Size size,
    required Offset center,
    required GlobeCamera camera,
    required double timeSeconds,
    GlobeLightingMode lightingMode = GlobeLightingMode.fusion,
    bool glowOnly = false,
    bool animated = true,
  }) {
    final ui.FragmentShader shader = glowOnly ? glowShader : this.shader;
    final floats = glowOnly ? glowFloats : this.floats;
    final vec2s = glowOnly ? glowVec2s : this.vec2s;
    final vec3s = glowOnly ? glowVec3s : this.vec3s;

    vec2s['uCenter']!.set(center.dx, center.dy);
    floats['uRadius']!.set(camera.screenRadius(size));
    floats['uDistance']!.set(math.max(1.001, camera.distance));
    floats['uTime']!.set(timeSeconds);
    floats['uOpacity']!.set(CinematicGlobeTokens.moodAuroraOpacity);
    floats['uTerminatorEnabled']!.set(
      lightingMode == GlobeLightingMode.day ? 0.0 : 1.0,
    );
    floats['uNightWeight']!.set(
      lightingMode == GlobeLightingMode.night ? 1.0 : 0.0,
    );
    floats['uGlowOnly']!.set(glowOnly ? 1.0 : 0.0);
    // reduced-motion 时冻结自转，帘幕形态保留（计划 §4.3 无障碍要求）。
    floats['uAuroraSpin']!.set(animated ? timeSeconds * spinRate : 0.0);

    final right = camera.right;
    final up = camera.up;
    final forward = camera.forward;
    final sun = camera.sunDirection;
    vec3s['uCamRight']!.set(right.x, right.y, right.z);
    vec3s['uCamUp']!.set(up.x, up.y, up.z);
    vec3s['uCamForward']!.set(forward.x, forward.y, forward.z);
    vec3s['uSunDir']!.set(sun.x, sun.y, sun.z);
    const tilt = CinematicGlobeTokens.auroraTiltRotation;
    vec3s['uAuroraTilt']!.set(tilt[0], tilt[1], tilt[2]);

    _setColor(vec3s, 'uColorEdge', CinematicGlobeTokens.moodAuroraColorEdge);
    _setColor(vec3s, 'uColorLow', CinematicGlobeTokens.moodAuroraColorLow);
    _setColor(vec3s, 'uColorMid', CinematicGlobeTokens.moodAuroraColorMid);
    _setColor(vec3s, 'uColorHigh', CinematicGlobeTokens.moodAuroraColorHigh);
    return shader;
  }

  void dispose() {
    shader.dispose();
    glowShader.dispose();
  }
}

/// 极光全屏加色层（地球之后绘制，逐像素遮挡）。
class AuroraShellPainter extends CustomPainter {
  AuroraShellPainter({
    required this.renderer,
    required this.camera,
    required this.timeSeconds,
    this.lightingMode = GlobeLightingMode.fusion,
    this.reducedMotion = false,
    this.opacity = 1.0,
    this.visible = true,
  });

  final AuroraRenderer renderer;
  final GlobeCamera camera;
  final double timeSeconds;
  final GlobeLightingMode lightingMode;
  final bool reducedMotion;
  final double opacity;
  final bool visible;

  @override
  void paint(Canvas canvas, Size size) {
    if (!visible || opacity <= 0.01) return;
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final shader = renderer.buildShader(
      size: size,
      center: center,
      camera: camera,
      timeSeconds: timeSeconds,
      lightingMode: lightingMode,
      animated: !reducedMotion,
    );
    final Rect rect = Offset.zero & size;
    final bool fade = opacity < 0.999;
    if (fade) {
      canvas.saveLayer(rect, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
    }
    canvas.drawRect(
      rect,
      Paint()
        ..shader = shader
        ..blendMode = BlendMode.plus,
    );
    if (fade) canvas.restore();
  }

  @override
  bool shouldRepaint(AuroraShellPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.lightingMode != lightingMode ||
      oldDelegate.reducedMotion != reducedMotion ||
      oldDelegate.opacity != opacity ||
      oldDelegate.visible != visible;
}

/// 极光几何（纯函数）：与 `aurora_cinematic.frag` 同式的正向/逆向变换，
/// 供单测做「帘幕点 → 世界 → 磁坐标」往返核验。
class AuroraGeometryMath {
  const AuroraGeometryMath._();

  static Vec3 _spin(Vec3 v, double angle) {
    final c = math.cos(angle), s = math.sin(angle);
    return Vec3(c * v.x + s * v.z, v.y, -s * v.x + c * v.z);
  }

  static Vec3 _eulerInverse(Vec3 v) {
    const tilt = CinematicGlobeTokens.auroraTiltRotation;
    final a = math.cos(tilt[0]), b = math.sin(tilt[0]);
    final c = math.cos(tilt[1]), d = math.sin(tilt[1]);
    final e = math.cos(tilt[2]), f = math.sin(tilt[2]);
    final m00 = c * e, m01 = -c * f, m02 = d;
    final m10 = a * f + b * e * d, m11 = a * e - b * f * d, m12 = -b * c;
    final m20 = b * f - a * e * d, m21 = b * e + a * f * d, m22 = a * c;
    return Vec3(
      m00 * v.x + m10 * v.y + m20 * v.z,
      m01 * v.x + m11 * v.y + m21 * v.z,
      m02 * v.x + m12 * v.y + m22 * v.z,
    );
  }

  /// 局部（磁坐标）→ 世界：先绕 Y 自转，再叠加地磁倾角。
  static Vec3 toWorld(Vec3 local, {double spin = 0.0}) {
    const tilt = CinematicGlobeTokens.auroraTiltRotation;
    return Vec3.applyEulerXyz(_spin(local, spin), tilt[0], tilt[1], tilt[2]);
  }

  /// 世界 → 磁纬度/经度（弧度）。
  static ({double lat, double lon}) toMagnetic(
    Vec3 world, {
    double spin = 0.0,
  }) {
    final Vec3 local = _spin(_eulerInverse(world), -spin);
    final double r = local.length;
    return (
      lat: math.asin((local.y / (r == 0 ? 1 : r)).clamp(-1.0, 1.0)),
      lon: math.atan2(local.z, local.x),
    );
  }

  /// 参考 `createAuroraOvalGeometry` 的一条帘幕上 (angle, v) 处的位置。
  static Vec3 curtainPoint({
    required double latDeg,
    required double height,
    required double wave,
    required double seed,
    required double angle,
    required double v,
  }) {
    final double latRad = latDeg * math.pi / 180.0;
    final double wobble =
        math.sin(angle * 2.0 + seed) * wave +
        math.cos(angle * 4.0 - seed * 1.4) * (wave * 0.58) +
        math.sin(angle * 7.0 + seed * 2.3) * (wave * 0.34) +
        math.cos(angle * 11.0 - seed * 0.9) * (wave * 0.16);
    final double effLat = latRad + (latDeg >= 0 ? wobble : -wobble);
    // 参考 baseRadius = 1.018（cinematic_tokens.json · aurora.baseRadius）。
    final double rScale = 1.018 + math.pow(v, 1.08) * height;
    final double rLat = math.cos(effLat);
    return Vec3(
      rScale * rLat * math.cos(angle),
      rScale * math.sin(effLat),
      rScale * rLat * math.sin(angle),
    );
  }
}
