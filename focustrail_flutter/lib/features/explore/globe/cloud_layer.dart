import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';
import 'globe_timeline.dart';

/// A2 云壳渲染器：`cloud_cinematic.frag`（1.016R 全屏片元、3D 域扭曲积云/卷云、
/// 自阴影、晨昏金边、夜间城市底光）。
///
/// 贴图复用 [GlobeRenderer] 已解码的 night / data（不重复占显存）。
class CloudRenderer {
  CloudRenderer._({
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

  static double _srgbToLinear(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

  static (double, double, double) _linearRgb(String hex) {
    final c = CinematicGlobeTokens.hexColor(hex);
    return (_srgbToLinear(c.r), _srgbToLinear(c.g), _srgbToLinear(c.b));
  }

  static void _setColor(
    Map<String, ui.UniformVec3Slot> slots,
    String name,
    String hex,
  ) {
    final (r, g, b) = _linearRgb(hex);
    slots[name]!.set(r, g, b);
  }

  static Future<CloudRenderer> load({
    required ui.Image nightMap,
    required ui.Image dataMap,
  }) async {
    final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
      'shaders/cloud_cinematic.frag',
    );
    final ui.FragmentShader shader = program.fragmentShader();
    final ui.FragmentShader glowShader = program.fragmentShader();

    const floatNames = <String>[
      'uRadius',
      'uDistance',
      'uTime',
      'uOpacity',
      'uGlowOnly',
      'uAuroraEnabled',
      'uTerminatorEnabled',
      'uNightWeight',
    ];
    const vec2Names = <String>['uCenter'];
    const vec3Names = <String>[
      'uCamRight',
      'uCamUp',
      'uCamForward',
      'uSunDir',
      'uCloudDay',
      'uCloudShadow',
      'uCloudTwilight',
      'uCloudNight',
      'uCityLightWarm',
      'uAtmoInner',
      'uAuroraLow',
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

    for (final ui.FragmentShader s in <ui.FragmentShader>[shader, glowShader]) {
      s.setImageSampler(0, nightMap, filterQuality: ui.FilterQuality.medium);
      s.setImageSampler(1, dataMap, filterQuality: ui.FilterQuality.medium);
    }

    return CloudRenderer._(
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
    bool auroraEnabled = true,
    bool glowOnly = false,
    double opacity = 0.90,
    GlobeLightingMode lightingMode = GlobeLightingMode.fusion,
  }) {
    final ui.FragmentShader shader = glowOnly ? glowShader : this.shader;
    final floats = glowOnly ? glowFloats : this.floats;
    final vec2s = glowOnly ? glowVec2s : this.vec2s;
    final vec3s = glowOnly ? glowVec3s : this.vec3s;

    vec2s['uCenter']!.set(center.dx, center.dy);
    floats['uRadius']!.set(camera.screenRadius(size));
    floats['uDistance']!.set(math.max(1.001, camera.distance));
    floats['uTime']!.set(timeSeconds);
    floats['uOpacity']!.set(opacity);
    floats['uGlowOnly']!.set(glowOnly ? 1.0 : 0.0);
    floats['uAuroraEnabled']!.set(auroraEnabled ? 1.0 : 0.0);
    floats['uTerminatorEnabled']!.set(
      lightingMode == GlobeLightingMode.day ? 0.0 : 1.0,
    );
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

    _setColor(vec3s, 'uCloudDay', CinematicGlobeTokens.moodCloudDayColor);
    _setColor(vec3s, 'uCloudShadow', CinematicGlobeTokens.moodCloudShadowColor);
    _setColor(
      vec3s,
      'uCloudTwilight',
      CinematicGlobeTokens.moodCloudTwilightColor,
    );
    _setColor(vec3s, 'uCloudNight', CinematicGlobeTokens.moodCloudNightColor);
    _setColor(vec3s, 'uCityLightWarm', CinematicGlobeTokens.moodCityLightWarm);
    _setColor(vec3s, 'uAtmoInner', CinematicGlobeTokens.moodAtmosphereInner);
    _setColor(vec3s, 'uAuroraLow', CinematicGlobeTokens.moodAuroraColorLow);
    return shader;
  }

  void dispose() {
    shader.dispose();
    glowShader.dispose();
  }
}

/// 全屏云壳绘制。
class CloudShellPainter extends CustomPainter {
  CloudShellPainter({
    required this.renderer,
    required this.camera,
    required this.timeSeconds,
    this.auroraEnabled = true,
    this.opacity = 0.90,
    this.lightingMode = GlobeLightingMode.fusion,
  });

  final CloudRenderer renderer;
  final GlobeCamera camera;
  final double timeSeconds;
  final bool auroraEnabled;
  final double opacity;
  final GlobeLightingMode lightingMode;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.clouds');
    try {
      final center = Offset(size.width * 0.5, size.height * 0.5);
      final shader = renderer.buildShader(
        size: size,
        center: center,
        camera: camera,
        timeSeconds: timeSeconds,
        auroraEnabled: auroraEnabled,
        opacity: opacity,
        lightingMode: lightingMode,
      );
      canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
    } finally {
      globeTimelineFinish();
    }
  }

  @override
  bool shouldRepaint(CloudShellPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.auroraEnabled != auroraEnabled ||
      oldDelegate.opacity != opacity ||
      oldDelegate.lightingMode != lightingMode;
}
