import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';
import 'ring_belt_painter.dart' show RingHalf;

/// A3 行星带渲染器：`ring_cinematic.frag`（透视射线 × 环平面、ribbonA/B/C、
/// fineGrain、azimuthBreath、行进 glint、解析地球本影、逐像素遮挡）。
///
/// 与 B2 的 `RingBeltPainter`（52×144 顶点网格）相比，径向/角向不再量化，
/// 远/近半由「地球之前 → 地球 → 地球之后」两次绘制 + 逐像素 t 比较决定。
class RingRenderer {
  RingRenderer._({
    required this.program,
    required this.shader,
    required this.floats,
    required this.vec2s,
    required this.vec3s,
  });

  final ui.FragmentProgram program;
  final ui.FragmentShader shader;
  final Map<String, ui.UniformFloatSlot> floats;
  final Map<String, ui.UniformVec2Slot> vec2s;
  final Map<String, ui.UniformVec3Slot> vec3s;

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

  static Future<RingRenderer> load() async {
    final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
      'shaders/ring_cinematic.frag',
    );
    final ui.FragmentShader shader = program.fragmentShader();

    const floatNames = <String>[
      'uRadius',
      'uDistance',
      'uTime',
      'uOpacity',
      'uRingDensity',
      'uInnerRadius',
      'uOuterRadius',
      'uPlanetRadius',
      'uTerminatorEnabled',
      'uNightWeight',
      'uHalf',
    ];
    const vec2Names = <String>['uCenter'];
    const vec3Names = <String>[
      'uCamRight',
      'uCamUp',
      'uCamForward',
      'uSunDir',
      'uRingTilt',
      'uInnerColor',
      'uOuterColor',
      'uAccentColor',
      'uTwilightWarm',
    ];

    final floats = {for (final n in floatNames) n: shader.getUniformFloat(n)};
    final vec2s = {for (final n in vec2Names) n: shader.getUniformVec2(n)};
    final vec3s = {for (final n in vec3Names) n: shader.getUniformVec3(n)};

    return RingRenderer._(
      program: program,
      shader: shader,
      floats: floats,
      vec2s: vec2s,
      vec3s: vec3s,
    );
  }

  ui.FragmentShader buildShader({
    required Size size,
    required Offset center,
    required GlobeCamera camera,
    required double timeSeconds,
    RingHalf half = RingHalf.near,
    GlobeLightingMode lightingMode = GlobeLightingMode.fusion,
  }) {
    vec2s['uCenter']!.set(center.dx, center.dy);
    floats['uRadius']!.set(camera.screenRadius(size));
    floats['uDistance']!.set(math.max(1.001, camera.distance));
    floats['uTime']!.set(timeSeconds);
    floats['uOpacity']!.set(CinematicGlobeTokens.moodRingOpacity);
    floats['uRingDensity']!.set(1.0);
    floats['uInnerRadius']!.set(CinematicGlobeTokens.ringInnerRadius);
    floats['uOuterRadius']!.set(CinematicGlobeTokens.ringOuterRadius);
    floats['uPlanetRadius']!.set(1.0);
    floats['uTerminatorEnabled']!.set(
      lightingMode == GlobeLightingMode.day ? 0.0 : 1.0,
    );
    floats['uNightWeight']!.set(
      lightingMode == GlobeLightingMode.night ? 1.0 : 0.0,
    );
    floats['uHalf']!.set(half == RingHalf.near ? 1.0 : 0.0);

    final right = camera.right;
    final up = camera.up;
    final forward = camera.forward;
    final sun = camera.sunDirection;
    vec3s['uCamRight']!.set(right.x, right.y, right.z);
    vec3s['uCamUp']!.set(up.x, up.y, up.z);
    vec3s['uCamForward']!.set(forward.x, forward.y, forward.z);
    vec3s['uSunDir']!.set(sun.x, sun.y, sun.z);
    const tilt = CinematicGlobeTokens.ringRotation;
    vec3s['uRingTilt']!.set(tilt[0], tilt[1], tilt[2]);

    _setColor(vec3s, 'uInnerColor', CinematicGlobeTokens.moodRingInnerColor);
    _setColor(vec3s, 'uOuterColor', CinematicGlobeTokens.moodRingOuterColor);
    _setColor(vec3s, 'uAccentColor', CinematicGlobeTokens.moodRingAccentColor);
    _setColor(vec3s, 'uTwilightWarm', CinematicGlobeTokens.moodTwilightWarm);
    return shader;
  }

  void dispose() {
    shader.dispose();
  }
}

/// 行星带全屏绘制：远半在地球之前、近半在地球之后。
class RingShellPainter extends CustomPainter {
  RingShellPainter({
    required this.renderer,
    required this.camera,
    required this.timeSeconds,
    this.half = RingHalf.near,
    this.lightingMode = GlobeLightingMode.fusion,
    this.opacity = 1.0,
    this.visible = true,
  });

  final RingRenderer renderer;
  final GlobeCamera camera;
  final double timeSeconds;
  final RingHalf half;
  final GlobeLightingMode lightingMode;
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
      half: half,
      lightingMode: lightingMode,
    );
    final Rect rect = Offset.zero & size;
    final bool fade = opacity < 0.999;
    if (fade) {
      canvas.saveLayer(rect, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
    }
    canvas.drawRect(rect, Paint()..shader = shader);
    if (fade) canvas.restore();
  }

  @override
  bool shouldRepaint(RingShellPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.half != half ||
      oldDelegate.lightingMode != lightingMode ||
      oldDelegate.opacity != opacity ||
      oldDelegate.visible != visible;
}

/// 环平面几何（纯函数，供单测与着色器同式核验）。
class RingGeometryMath {
  const RingGeometryMath._();

  /// 参考 `orbitGroup.rotation.set(0.26, 0.14, -0.34)` 的环平面法线。
  static Vec3 planeNormal() => Vec3.applyEulerXyz(
    const Vec3(0, 1, 0),
    CinematicGlobeTokens.ringRotation[0],
    CinematicGlobeTokens.ringRotation[1],
    CinematicGlobeTokens.ringRotation[2],
  );

  /// 透视射线 × 环平面；返回世界交点与径向参数 t∈[0,1]，不命中返回 null。
  static ({Vec3 point, double radialT, double t})? rayPlaneHit(
    Vec3 rayDir,
    GlobeCamera camera,
  ) {
    final Vec3 eye = camera.forward * camera.distance;
    final Vec3 n = planeNormal();
    final double denom = rayDir.dot(n);
    if (denom.abs() < 1e-6) return null;
    final double t = -eye.dot(n) / denom;
    if (t <= 0) return null;
    final Vec3 p = eye + rayDir * t;
    final double r = p.length;
    const double span =
        CinematicGlobeTokens.ringOuterRadius -
        CinematicGlobeTokens.ringInnerRadius;
    return (
      point: p,
      radialT: (r - CinematicGlobeTokens.ringInnerRadius) / span,
      t: t,
    );
  }
}
