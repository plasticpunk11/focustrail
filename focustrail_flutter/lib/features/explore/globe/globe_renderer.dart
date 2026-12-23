import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';

/// 地球 FragmentProgram 渲染器：加载 7 张离线纹理 + 按参考色值绑定 uniforms。
///
/// B1a 使用 2K 纹理档（Web 首屏预算内）；4K 分档留待 B5。
class GlobeRenderer {
  GlobeRenderer._({
    required this.program,
    required this.shader,
    required this.images,
    required this.floats,
    required this.vec2s,
    required this.vec3s,
  });

  final ui.FragmentProgram program;

  /// 唯一 FragmentShader 实例：uniform slot 与实例强绑定，不可跨实例混用。
  final ui.FragmentShader shader;
  final Map<String, ui.Image> images;
  final Map<String, ui.UniformFloatSlot> floats;
  final Map<String, ui.UniformVec2Slot> vec2s;
  final Map<String, ui.UniformVec3Slot> vec3s;

  /// sampler 索引必须与 earth_cinematic.frag 中 sampler2D 声明顺序一致。
  /// Web 端（CanvasKit/Skwasm）不支持 getImageSampler(name)，只能用 setImageSampler(index, image)。
  static const List<String> _assets = [
    'day', // 0 uDayMap
    'night', // 1 uNightMap
    'normal', // 2 uNormalMap
    'data', // 3 uDataMap
    'dark', // 4 uDarkMap
    'cloud', // 5 uCloudMap
    'noise', // 6 uNoiseMap
  ];

  static const Map<String, String> _assetPaths = {
    'day': 'assets/globe/earth_day_2k.webp',
    'night': 'assets/globe/earth_night_2k.jpg',
    'normal': 'assets/globe/earth_normal_2k.png',
    'data': 'assets/globe/earth_data_2k.png',
    'dark': 'assets/globe/earth_dark_2k.jpg',
    'cloud': 'assets/globe/cloud_2k.png',
    'noise': 'assets/globe/noise_1k.png',
  };

  static Future<ui.Image> _decodeImage(Uint8List bytes) {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromList(bytes, completer.complete);
    return completer.future;
  }

  static Future<GlobeRenderer> load() async {
    final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
      'shaders/earth_cinematic.frag',
    );
    final ui.FragmentShader shader = program.fragmentShader();

    final Map<String, ui.Image> images = {};
    for (final key in _assets) {
      final ByteData data = await rootBundle.load(_assetPaths[key]!);
      images[key] = await _decodeImage(data.buffer.asUint8List());
    }

    final floatNames = [
      'uRadius',
      'uTime',
      'uCloudsEnabled',
      'uAuroraEnabled',
      'uTerminatorEnabled',
      'uNightWeight',
      'uCityLightIntensity',
      'uAlbedoSaturation',
      'uAlbedoContrast',
      'uAlbedoBrightness',
      'uReliefStrength',
      'uSunIntensity',
      'uExposure',
    ];
    final vec2Names = ['uCenter'];
    final vec3Names = [
      'uCamRight',
      'uCamUp',
      'uCamForward',
      'uSunDir',
      'uNightOcean',
      'uNightLand',
      'uCityLightCore',
      'uCityLightWarm',
      'uTwilightWarm',
      'uTwilightRose',
      'uTwilightColor',
      'uAtmoInner',
      'uAuroraLow',
      'uAuroraHigh',
      'uSunColor',
      'uAmbientCool',
    ];
    final floats = {for (final n in floatNames) n: shader.getUniformFloat(n)};
    final vec2s = {for (final n in vec2Names) n: shader.getUniformVec2(n)};
    final vec3s = {for (final n in vec3Names) n: shader.getUniformVec3(n)};

    return GlobeRenderer._(
      program: program,
      shader: shader,
      images: images,
      floats: floats,
      vec2s: vec2s,
      vec3s: vec3s,
    );
  }

  /// Three.js ColorManagement 的 hex(sRGB) → linear 转换。
  static double _srgbToLinear(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

  static (double, double, double) _linearRgb(String hex) {
    final c = CinematicGlobeTokens.hexColor(hex);
    return (_srgbToLinear(c.r), _srgbToLinear(c.g), _srgbToLinear(c.b));
  }

  void _setColor(String name, String hex) {
    final (r, g, b) = _linearRgb(hex);
    vec3s[name]!.set(r, g, b);
  }

  ui.FragmentShader buildShader({
    required Size size,
    required Offset center,
    required GlobeCamera camera,
    required double timeSeconds,
    bool cloudsEnabled = true,
    bool auroraEnabled = true,
    GlobeLightingMode lightingMode = GlobeLightingMode.fusion,
  }) {
    final shader = this.shader;
    final radius = camera.screenRadius(size);
    vec2s['uCenter']!.set(center.dx, center.dy);
    floats['uRadius']!.set(radius);
    floats['uTime']!.set(timeSeconds);
    floats['uCloudsEnabled']!.set(cloudsEnabled ? 1.0 : 0.0);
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

    _setColor('uNightOcean', CinematicGlobeTokens.moodNightOcean);
    _setColor('uNightLand', CinematicGlobeTokens.moodNightLand);
    _setColor('uCityLightCore', CinematicGlobeTokens.moodCityLightCore);
    _setColor('uCityLightWarm', CinematicGlobeTokens.moodCityLightWarm);
    _setColor('uTwilightWarm', CinematicGlobeTokens.moodTwilightWarm);
    _setColor('uTwilightRose', CinematicGlobeTokens.moodTwilightRose);
    _setColor('uTwilightColor', CinematicGlobeTokens.moodTwilightColor);
    _setColor('uAtmoInner', CinematicGlobeTokens.moodAtmosphereInner);
    _setColor('uAuroraLow', CinematicGlobeTokens.moodAuroraColorLow);
    _setColor('uAuroraHigh', CinematicGlobeTokens.moodAuroraColorHigh);
    _setColor('uSunColor', CinematicGlobeTokens.styleSunColor);
    _setColor('uAmbientCool', CinematicGlobeTokens.styleAmbientCool);

    floats['uCityLightIntensity']!.set(
      CinematicGlobeTokens.styleCityLightIntensity,
    );
    floats['uAlbedoSaturation']!.set(CinematicGlobeTokens.tileSat);
    floats['uAlbedoContrast']!.set(CinematicGlobeTokens.tileContrast);
    floats['uAlbedoBrightness']!.set(CinematicGlobeTokens.tileBrightness);
    floats['uReliefStrength']!.set(CinematicGlobeTokens.styleReliefStrength);
    floats['uSunIntensity']!.set(CinematicGlobeTokens.styleSunIntensity);
    floats['uExposure']!.set(1.0);

    // Web 端只支持按 sampler 声明顺序 setImageSampler(index, image)
    for (var i = 0; i < _assets.length; i++) {
      shader.setImageSampler(
        i,
        images[_assets[i]]!,
        filterQuality: ui.FilterQuality.low,
      );
    }
    return shader;
  }

  void dispose() {
    shader.dispose();
    for (final image in images.values) {
      image.dispose();
    }
  }
}
