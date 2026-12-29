import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';
import 'globe_timeline.dart';
import 'space_background_painter.dart';

/// A4 深空穹顶渲染器：`space_cinematic.frag`（参考 `createCosmosBackdropMaterial`）。
///
/// 参考以半径 68 的 BackSide 球体承载银河/暗裂/星云/日冕；这里用透视射线取"无限远"
/// 方向，屏内每像素与参考同式（fbm3 星云、银道带 + 大暗裂、银心聚光、太阳日冕）。
/// 输出前做 ACES + 曝光 1.06（参考硬件路径 OutputPass），与地表着色器同一合成口径。
class SpaceRenderer {
  SpaceRenderer._({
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

  /// 参考 `uExposure`：OutputPass 的 toneMappingExposure = 1.06。
  static const double exposure = 1.06;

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

  static Future<SpaceRenderer> load() async {
    final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
      'shaders/space_cinematic.frag',
    );
    final ui.FragmentShader shader = program.fragmentShader();

    const floatNames = <String>[
      'uRadius',
      'uDistance',
      'uNightWeight',
      'uExposure',
      'uSunGlowStrength',
    ];
    const vec2Names = <String>['uCenter'];
    const vec3Names = <String>[
      'uCamRight',
      'uCamUp',
      'uCamForward',
      'uSunDir',
      'uBg',
      'uTintA',
      'uTintB',
      'uMilkyWay',
      'uMilkyWayCore',
      'uSunGlowColor',
    ];

    final floats = {for (final n in floatNames) n: shader.getUniformFloat(n)};
    final vec2s = {for (final n in vec2Names) n: shader.getUniformVec2(n)};
    final vec3s = {for (final n in vec3Names) n: shader.getUniformVec3(n)};

    _setColor(vec3s, 'uBg', CinematicGlobeTokens.moodSpaceBg);
    _setColor(vec3s, 'uTintA', CinematicGlobeTokens.moodNebulaTintA);
    _setColor(vec3s, 'uTintB', CinematicGlobeTokens.moodNebulaTintB);
    _setColor(vec3s, 'uMilkyWay', CinematicGlobeTokens.moodMilkyWayTint);
    _setColor(vec3s, 'uMilkyWayCore', CinematicGlobeTokens.moodMilkyWayCore);
    _setColor(vec3s, 'uSunGlowColor', CinematicGlobeTokens.moodSunGlowColor);
    floats['uSunGlowStrength']!.set(CinematicGlobeTokens.moodSunGlowStrength);
    floats['uExposure']!.set(exposure);

    return SpaceRenderer._(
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
    return shader;
  }

  void dispose() {
    shader.dispose();
  }
}

/// 深空穹顶（整屏一片元程序）：位于所有图层最底部。
class SpaceSkyPainter extends CustomPainter {
  SpaceSkyPainter({
    required this.renderer,
    required this.camera,
    this.lightingMode = GlobeLightingMode.fusion,
  });

  final SpaceRenderer renderer;
  final GlobeCamera camera;
  final GlobeLightingMode lightingMode;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.space_sky');
    try {
      final center = Offset(size.width * 0.5, size.height * 0.5);
      final shader = renderer.buildShader(
        size: size,
        center: center,
        camera: camera,
        lightingMode: lightingMode,
      );
      canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
    } finally {
      globeTimelineFinish();
    }
  }

  @override
  bool shouldRepaint(SpaceSkyPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.lightingMode != lightingMode ||
      oldDelegate.renderer != renderer;
}

/// 深空段（穹顶 + 星场/流星）：插在图层栈最底部，先于行星带/地球。
///
/// 着色器缺失时 `space` 为 null，星场 Painter 回退到 B3 的软斑近似补底。
class SpaceBackdrop extends StatelessWidget {
  const SpaceBackdrop({
    super.key,
    required this.controller,
    required this.lightingMode,
    required this.timeSeconds,
    required this.reducedMotion,
    this.sky,
    this.starfield,
    this.sprites,
  });

  final GlobeController controller;
  final GlobeLightingMode lightingMode;
  final double timeSeconds;
  final bool reducedMotion;
  final SpaceRenderer? sky;
  final StarfieldData? starfield;
  final StarSprites? sprites;

  @override
  Widget build(BuildContext context) {
    final renderer = sky;
    final stars = starfield;
    if (renderer == null && stars == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Stack(
        children: <Widget>[
          if (renderer != null)
            Positioned.fill(
              child: CustomPaint(
                painter: SpaceSkyPainter(
                  renderer: renderer,
                  camera: controller.camera,
                  lightingMode: lightingMode,
                ),
              ),
            ),
          if (stars != null)
            Positioned.fill(
              child: CustomPaint(
                painter: SpaceBackgroundPainter(
                  camera: controller.camera,
                  starfield: stars,
                  timeSeconds: timeSeconds,
                  reducedMotion: reducedMotion,
                  sprites: sprites,
                  lightingMode: lightingMode,
                  fallbackSky: renderer == null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A4 暗角渲染器：`vignette_cinematic.frag`（参考 `VignettePostShader`）。
class VignetteRenderer {
  VignetteRenderer._({
    required this.program,
    required this.shader,
    required this.floats,
    required this.sizeSlot,
  });

  final ui.FragmentProgram program;
  final ui.FragmentShader shader;
  final Map<String, ui.UniformFloatSlot> floats;
  final ui.UniformVec2Slot sizeSlot;

  static Future<VignetteRenderer> load() async {
    final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
      'shaders/vignette_cinematic.frag',
    );
    final ui.FragmentShader shader = program.fragmentShader();
    const floatNames = <String>['uDarkness', 'uOffset', 'uOpacity'];
    final floats = {for (final n in floatNames) n: shader.getUniformFloat(n)};
    return VignetteRenderer._(
      program: program,
      shader: shader,
      floats: floats,
      sizeSlot: shader.getUniformVec2('uSize'),
    );
  }

  /// 参考 `VignettePostShader.uniforms`：`uDarkness = mood.vignetteDarkness (0.18)`、
  /// `uOffset = 1.06`。
  ui.FragmentShader buildShader({required Size size, double opacity = 1.0}) {
    sizeSlot.set(size.width, size.height);
    floats['uDarkness']!.set(CinematicGlobeTokens.moodVignetteDarkness);
    floats['uOffset']!.set(1.06);
    floats['uOpacity']!.set(opacity);
    return shader;
  }

  void dispose() {
    shader.dispose();
  }
}

/// 暗角叠加层（等效 `rgb *= mix(0.66, 1.0, vig)`）：全屏压暗，最上层、不吃手势。
class VignetteOverlayPainter extends CustomPainter {
  VignetteOverlayPainter({required this.renderer, this.opacity = 1.0});

  final VignetteRenderer renderer;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.vignette_shader');
    try {
      if (opacity <= 0.001) return;
      final shader = renderer.buildShader(size: size, opacity: opacity);
      canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
    } finally {
      globeTimelineFinish();
    }
  }

  @override
  bool shouldRepaint(VignetteOverlayPainter oldDelegate) =>
      oldDelegate.opacity != opacity || oldDelegate.renderer != renderer;
}
