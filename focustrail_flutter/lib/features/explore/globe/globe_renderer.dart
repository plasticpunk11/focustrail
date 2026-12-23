import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';

/// 地球纹理分档：高配（桌面）用 4K day/night，中配（移动/低配）用 2K。
///
/// 参考 A1 退出条件：高配 4K day/night、中配 2K；4K 采样决定夜间城市灯锐度。
enum GlobeTextureTier { high, medium }

/// 地球 FragmentProgram 渲染器：加载 7 张离线纹理 + 按参考色值绑定 uniforms。
class GlobeRenderer {
  GlobeRenderer._({
    required this.program,
    required this.shader,
    required this.glowShader,
    required this.images,
    required this.floats,
    required this.glowFloats,
    required this.vec2s,
    required this.glowVec2s,
    required this.vec3s,
    required this.glowVec3s,
    required this.tier,
  });

  final ui.FragmentProgram program;

  /// 实际使用的纹理档（报告/调试用）。
  final GlobeTextureTier tier;

  /// uniform slot 与实例强绑定，不可跨实例混用；A2 起用第二个实例
  /// 单独渲染 Bloom 的「自发光」通道，避免同帧两次改 uniform 互相覆盖。
  final ui.FragmentShader shader;
  final ui.FragmentShader glowShader;
  final Map<String, ui.Image> images;
  final Map<String, ui.UniformFloatSlot> floats;
  final Map<String, ui.UniformFloatSlot> glowFloats;
  final Map<String, ui.UniformVec2Slot> vec2s;
  final Map<String, ui.UniformVec2Slot> glowVec2s;
  final Map<String, ui.UniformVec3Slot> vec3s;
  final Map<String, ui.UniformVec3Slot> glowVec3s;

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

  static const Map<String, String> _assetPathsMedium = {
    'day': 'assets/globe/earth_day_2k.webp',
    'night': 'assets/globe/earth_night_2k.jpg',
    'normal': 'assets/globe/earth_normal_2k.png',
    'data': 'assets/globe/earth_data_2k.png',
    'dark': 'assets/globe/earth_dark_2k.jpg',
    'cloud': 'assets/globe/cloud_2k.png',
    'noise': 'assets/globe/noise_1k.png',
  };

  /// 高配仅在桌面/大屏启用 4K day/night（A1 分档；移动端仍走 2K 控制显存）。
  static const Map<String, String> _assetPathsHigh = {
    'day': 'assets/globe/earth_day_4k.webp',
    'night': 'assets/globe/earth_night_4k.jpg',
    'normal': 'assets/globe/earth_normal_2k.png',
    'data': 'assets/globe/earth_data_2k.png',
    'dark': 'assets/globe/earth_dark_2k.jpg',
    'cloud': 'assets/globe/cloud_2k.png',
    'noise': 'assets/globe/noise_1k.png',
  };

  static Map<String, String> _pathsFor(GlobeTextureTier tier) =>
      tier == GlobeTextureTier.high ? _assetPathsHigh : _assetPathsMedium;

  /// 分档规则（纯函数，便于单测）：桌面且短边物理像素 ≥700 才走高配 4K。
  static GlobeTextureTier resolveTier({
    required bool desktop,
    required double physicalShortSide,
    GlobeTextureTier? override,
  }) {
    if (override != null) return override;
    return desktop && physicalShortSide >= 700
        ? GlobeTextureTier.high
        : GlobeTextureTier.medium;
  }

  static GlobeTextureTier detectTier() {
    final view = ui.PlatformDispatcher.instance.implicitView;
    final double dpr = view?.devicePixelRatio ?? 1.0;
    final ui.Size physical = view?.physicalSize ?? ui.Size.zero;
    final bool desktop =
        kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;
    return resolveTier(
      desktop: desktop,
      physicalShortSide: math.min(physical.width, physical.height) * dpr,
    );
  }

  static Future<ui.Image> _decodeImage(Uint8List bytes) {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromList(bytes, completer.complete);
    return completer.future;
  }

  static Future<GlobeRenderer> load({GlobeTextureTier? tier}) async {
    final GlobeTextureTier resolvedTier = tier ?? detectTier();
    final Map<String, String> assetPaths = _pathsFor(resolvedTier);
    final ui.FragmentProgram program = await ui.FragmentProgram.fromAsset(
      'shaders/earth_cinematic.frag',
    );
    final ui.FragmentShader shader = program.fragmentShader();
    final ui.FragmentShader glowShader = program.fragmentShader();

    final Map<String, ui.Image> images = {};
    for (final key in _assets) {
      final ByteData data = await rootBundle.load(assetPaths[key]!);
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
      'uDistance',
      'uGlowOnly',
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
    final glowFloats = {
      for (final n in floatNames) n: glowShader.getUniformFloat(n),
    };
    final glowVec2s = {
      for (final n in vec2Names) n: glowShader.getUniformVec2(n),
    };
    final glowVec3s = {
      for (final n in vec3Names) n: glowShader.getUniformVec3(n),
    };

    return GlobeRenderer._(
      program: program,
      shader: shader,
      glowShader: glowShader,
      images: images,
      floats: floats,
      glowFloats: glowFloats,
      vec2s: vec2s,
      glowVec2s: glowVec2s,
      vec3s: vec3s,
      glowVec3s: glowVec3s,
      tier: resolvedTier,
    );
  }

  /// Three.js ColorManagement 的 hex(sRGB) → linear 转换。
  static double _srgbToLinear(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

  static (double, double, double) _linearRgb(String hex) {
    final c = CinematicGlobeTokens.hexColor(hex);
    return (_srgbToLinear(c.r), _srgbToLinear(c.g), _srgbToLinear(c.b));
  }

  static void _setColorOn(
    Map<String, ui.UniformVec3Slot> slots,
    String name,
    String hex,
  ) {
    final (r, g, b) = _linearRgb(hex);
    slots[name]!.set(r, g, b);
  }

  ui.FragmentShader buildShader({
    required Size size,
    required Offset center,
    required GlobeCamera camera,
    required double timeSeconds,
    bool cloudsEnabled = true,
    bool auroraEnabled = true,
    GlobeLightingMode lightingMode = GlobeLightingMode.fusion,
    bool glowOnly = false,
  }) {
    final ui.FragmentShader shader = glowOnly ? glowShader : this.shader;
    final Map<String, ui.UniformFloatSlot> floats = glowOnly
        ? glowFloats
        : this.floats;
    final Map<String, ui.UniformVec2Slot> vec2s = glowOnly
        ? glowVec2s
        : this.vec2s;
    final Map<String, ui.UniformVec3Slot> vec3s = glowOnly
        ? glowVec3s
        : this.vec3s;
    void setColor(String name, String hex) => _setColorOn(vec3s, name, hex);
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
    floats['uDistance']!.set(math.max(1.001, camera.distance));
    floats['uGlowOnly']!.set(glowOnly ? 1.0 : 0.0);

    setColor('uNightOcean', CinematicGlobeTokens.moodNightOcean);
    // A2：夜间陆地用 GLOBE_STYLES 的 #0d1522（mood 的 #080e1a 过暗，夜间大陆不可读）
    setColor('uNightLand', CinematicGlobeTokens.styleNightLand);
    setColor('uCityLightCore', CinematicGlobeTokens.moodCityLightCore);
    setColor('uCityLightWarm', CinematicGlobeTokens.moodCityLightWarm);
    setColor('uTwilightWarm', CinematicGlobeTokens.moodTwilightWarm);
    setColor('uTwilightRose', CinematicGlobeTokens.moodTwilightRose);
    setColor('uTwilightColor', CinematicGlobeTokens.moodTwilightColor);
    setColor('uAtmoInner', CinematicGlobeTokens.moodAtmosphereInner);
    setColor('uAuroraLow', CinematicGlobeTokens.moodAuroraColorLow);
    setColor('uAuroraHigh', CinematicGlobeTokens.moodAuroraColorHigh);
    setColor('uSunColor', CinematicGlobeTokens.styleSunColor);
    setColor('uAmbientCool', CinematicGlobeTokens.styleAmbientCool);

    floats['uCityLightIntensity']!.set(
      CinematicGlobeTokens.styleCityLightIntensity,
    );
    // A2：tileSat 1.55 在 sRGB 域会把陆地推到荧光绿；降到 1.40 贴近参考的哑光感
    floats['uAlbedoSaturation']!.set(1.48);
    floats['uAlbedoContrast']!.set(CinematicGlobeTokens.tileContrast);
    floats['uAlbedoBrightness']!.set(CinematicGlobeTokens.tileBrightness);
    floats['uReliefStrength']!.set(CinematicGlobeTokens.styleReliefStrength);
    floats['uSunIntensity']!.set(CinematicGlobeTokens.styleSunIntensity);
    floats['uExposure']!.set(1.0);

    // Web 端只支持按 sampler 声明顺序 setImageSampler(index, image)。
    // A1：4K/2K 纹理降到屏幕半径约 1/3–1/5，用 medium（mipmap 预过滤）
    // 抑制缩小时的星点/海岸线闪烁；high（bicubic）在 Impeller/Web 上开销与
    // 行为不一致，故统一 medium。
    for (var i = 0; i < _assets.length; i++) {
      shader.setImageSampler(
        i,
        images[_assets[i]]!,
        filterQuality: ui.FilterQuality.medium,
      );
    }
    return shader;
  }

  void dispose() {
    shader.dispose();
    glowShader.dispose();
    for (final image in images.values) {
      image.dispose();
    }
  }
}
