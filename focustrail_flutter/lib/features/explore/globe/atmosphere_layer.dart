import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';
import 'globe_timeline.dart';

/// A2 大气壳渲染器：`atmosphere_cinematic.frag`（内缘 1.012R + 外晕 1.15R 的
/// 屏幕空间近似，sunBias 昼 1.0 / 夜 0.24、Mie 前向散射、晨昏暖弧）。
class AtmosphereRenderer {
  AtmosphereRenderer._({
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

  static Future<AtmosphereRenderer> load() async {
    final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
      'shaders/atmosphere_cinematic.frag',
    );
    final ui.FragmentShader shader = program.fragmentShader();

    const floatNames = <String>[
      'uRadius',
      'uDistance',
      'uStrength',
      'uNightWeight',
    ];
    const vec2Names = <String>['uCenter'];
    const vec3Names = <String>[
      'uCamRight',
      'uCamUp',
      'uCamForward',
      'uSunDir',
      'uAtmoInner',
      'uAtmoOuter',
      'uAtmoTwilight',
    ];

    final floats = {for (final n in floatNames) n: shader.getUniformFloat(n)};
    final vec2s = {for (final n in vec2Names) n: shader.getUniformVec2(n)};
    final vec3s = {for (final n in vec3Names) n: shader.getUniformVec3(n)};

    return AtmosphereRenderer._(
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
    GlobeLightingMode lightingMode = GlobeLightingMode.fusion,
  }) {
    vec2s['uCenter']!.set(center.dx, center.dy);
    floats['uRadius']!.set(camera.screenRadius(size));
    floats['uDistance']!.set(math.max(1.001, camera.distance));
    floats['uStrength']!.set(CinematicGlobeTokens.moodAtmosphereStrength);
    floats['uNightWeight']!.set(
      lightingMode == GlobeLightingMode.night ? 1.0 : 0.0,
    );

    final right = camera.right;
    final up = camera.up;
    final forward = camera.forward;
    final sun = camera.sunDirection;
    vec3s['uCamRight']!.set(right.x, right.y, right.z);
    vec3s['uCamUp']!.set(up.x, up.y, up.z);
    vec3s['uCamForward']!.set(forward.x, forward.y, forward.z);
    vec3s['uSunDir']!.set(sun.x, sun.y, sun.z);

    _setColor(vec3s, 'uAtmoInner', CinematicGlobeTokens.moodAtmosphereInner);
    _setColor(vec3s, 'uAtmoOuter', CinematicGlobeTokens.moodAtmosphereOuter);
    _setColor(
      vec3s,
      'uAtmoTwilight',
      CinematicGlobeTokens.moodAtmosphereTwilight,
    );
    return shader;
  }

  void dispose() {
    shader.dispose();
  }
}

/// 球缘外侧的加色大气层。
class AtmosphereShellPainter extends CustomPainter {
  AtmosphereShellPainter({
    required this.renderer,
    required this.camera,
    this.lightingMode = GlobeLightingMode.fusion,
    this.opacity = 1.0,
  });

  final AtmosphereRenderer renderer;
  final GlobeCamera camera;
  final GlobeLightingMode lightingMode;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.atmosphere');
    try {
      if (opacity <= 0.01) return;
      final center = Offset(size.width * 0.5, size.height * 0.5);
      final shader = renderer.buildShader(
        size: size,
        center: center,
        camera: camera,
        lightingMode: lightingMode,
      );
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = shader
          ..blendMode = BlendMode.plus,
      );
    } finally {
      globeTimelineFinish();
    }
  }

  @override
  bool shouldRepaint(AtmosphereShellPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.lightingMode != lightingMode ||
      oldDelegate.opacity != opacity;
}
