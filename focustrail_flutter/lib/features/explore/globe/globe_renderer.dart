import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';

/// 地球纹理分档：
/// - [high] 桌面/高端：day/night 4K，normal/data/dark/cloud 2K（≈105 MiB 含 mipmap）。
/// - [medium] 移动默认：day/night 2K，normal/data/dark/cloud/noise 降到 1K（≈33 MiB，满足 §4.3 ≤40）。
/// - [low] 弱机/降级：全部 1K 或更小（≈10 MiB）。
///
/// A1 确认高配 4K day/night；A6 增加 [low] 与 medium 的辅助纹理降采样，
/// 通过 `instantiateImageCodec(targetWidth)` 在解码期降分辨率，不新增资产文件。
enum GlobeTextureTier { high, medium, low }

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

  /// A6 低配：复用现有资产，运行时解码到 1K/512，不新增文件。
  static const Map<String, String> _assetPathsLow = {
    'day': 'assets/globe/earth_day_2k.webp',
    'night': 'assets/globe/earth_night_2k.jpg',
    'normal': 'assets/globe/earth_normal_2k.png',
    'data': 'assets/globe/earth_data_2k.png',
    'dark': 'assets/globe/earth_dark_2k.jpg',
    'cloud': 'assets/globe/cloud_2k.png',
    'noise': 'assets/globe/noise_1k.png',
  };

  static Map<String, String> _pathsFor(GlobeTextureTier tier) =>
      tier == GlobeTextureTier.high
      ? _assetPathsHigh
      : tier == GlobeTextureTier.low
      ? _assetPathsLow
      : _assetPathsMedium;

  /// A6：解码期降采样宽度（0 表示按原尺寸解码）。medium/low 把辅助纹理
  /// 降到 1K 或更小，控制显存；day/night 在 medium 保持 2K 以保城市灯锐度。
  static int _decodeWidthFor(String key, GlobeTextureTier tier) {
    switch (tier) {
      case GlobeTextureTier.high:
        return 0;
      case GlobeTextureTier.medium:
        return key == 'day' || key == 'night' ? 0 : 1024;
      case GlobeTextureTier.low:
        return key == 'day' || key == 'night' ? 1024 : 512;
    }
  }

  /// 该档下每张贴图的标称像素尺寸（用于内存预算与无 GPU 单测）。
  static (int width, int height) _nominalSizeFor(
    String key,
    GlobeTextureTier tier,
  ) {
    final bool wide = key == 'noise';
    final int base = tier == GlobeTextureTier.high
        ? (key == 'day' || key == 'night' ? 4096 : 2048)
        : 2048;
    final int decoded = _decodeWidthFor(key, tier);
    final int width = decoded == 0 ? base : decoded;
    final int height = wide ? width : width ~/ 2;
    return (width, height);
  }

  /// 解码后的纹理驻留显存（RGBA8 估算，不含 mipmap）。供 A6 内存预算单测。
  static double computeTextureMemoryMiB(GlobeTextureTier tier) {
    double sum = 0;
    for (final key in _assets) {
      final (w, h) = _nominalSizeFor(key, tier);
      sum += (w * h * 4) / (1024 * 1024);
    }
    return sum;
  }

  /// 当前档位 day 贴图的像素宽度（交接清晰度计算用）。
  static int dayTextureWidthFor(GlobeTextureTier tier) => switch (tier) {
    GlobeTextureTier.high => 4096,
    GlobeTextureTier.medium => 2048,
    GlobeTextureTier.low => 1024,
  };

  /// 分档规则（纯函数，便于单测）：桌面且短边物理像素 ≥700 走高配 4K；
  /// 移动且物理短边 <700 走低配；其余中配。
  static GlobeTextureTier resolveTier({
    required bool desktop,
    required double physicalShortSide,
    GlobeTextureTier? override,
  }) {
    if (override != null) return override;
    if (desktop && physicalShortSide >= 700) return GlobeTextureTier.high;
    if (!desktop && physicalShortSide < 700) return GlobeTextureTier.low;
    return GlobeTextureTier.medium;
  }

  /// 按「首屏/交接所需中心角分辨率」选档（修正 A6 的 `kIsWeb = 桌面`）。
  ///
  /// - 横向大视口（桌面、横屏平板）才需要 4K day：短边物理 ≥700 且长边 ≥1280；
  /// - 竖屏/小屏（含高 DPR 手机）最多 medium：短边物理 ≥500，否则 low；
  /// - Web 不再一律当桌面：`defaultTargetPlatform` 已能区分移动浏览器，
  ///   由 [isWeb] 仅用于把「Web 桌面」与「原生桌面」区分记录，不参与升档。
  static GlobeTextureTier resolveTierForViewport({
    required ui.Size logicalSize,
    required double devicePixelRatio,
    required TargetPlatform platform,
    GlobeTextureTier? override,
    bool isWeb = false,
  }) {
    if (override != null) return override;
    final double dpr = devicePixelRatio > 0 ? devicePixelRatio : 1.0;
    final double shortSide =
        math.min(logicalSize.width, logicalSize.height) * dpr;
    final double longSide =
        math.max(logicalSize.width, logicalSize.height) * dpr;
    // 不再用 `kIsWeb` 强判桌面：Web 上 `defaultTargetPlatform` 已能区分
    // 桌面浏览器（windows/macOS/linux）与移动浏览器（android/iOS）。
    final bool desktopPlatform =
        platform == TargetPlatform.windows ||
        platform == TargetPlatform.macOS ||
        platform == TargetPlatform.linux;
    final bool desktopViewport =
        desktopPlatform && shortSide >= 700 && longSide >= 1280;
    if (desktopViewport && shortSide >= 700) return GlobeTextureTier.high;
    if (shortSide >= 500) return GlobeTextureTier.medium;
    return GlobeTextureTier.low;
  }

  /// 运行时实际档位：按隐式视图的逻辑尺寸 + DPR + 平台判定。
  static GlobeTextureTier detectTier() {
    final view = ui.PlatformDispatcher.instance.implicitView;
    final double dpr = view?.devicePixelRatio ?? 1.0;
    final ui.Size physical = view?.physicalSize ?? ui.Size.zero;
    final ui.Size logical = dpr > 0 ? physical / dpr : ui.Size.zero;
    return resolveTierForViewport(
      logicalSize: logical,
      devicePixelRatio: dpr,
      platform: defaultTargetPlatform,
      isWeb: kIsWeb,
    );
  }

  static Future<ui.Image> _decodeImage(Uint8List bytes, {int? targetWidth}) {
    final completer = Completer<ui.Image>();
    if (targetWidth == null || targetWidth <= 0) {
      ui.decodeImageFromList(bytes, completer.complete);
      return completer.future;
    }
    ui
        .instantiateImageCodec(bytes, targetWidth: targetWidth)
        .then((ui.Codec codec) async {
          final ui.FrameInfo frame = await codec.getNextFrame();
          completer.complete(frame.image);
        })
        .catchError((Object error) => completer.completeError(error));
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
      images[key] = await _decodeImage(
        data.buffer.asUint8List(),
        targetWidth: _decodeWidthFor(key, resolvedTier),
      );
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
    double spaceKeep = 1.0,
  }) {
    // 预演溶解：空间保留系数 1 → 0 时把晨昏线/夜面/城市灯/浮雕/方向光
    // 逐步压到日面平涂，避免「夜间地球 → 永远亮色的 2D」硬切。
    final double keep = spaceKeep.clamp(0.0, 1.0);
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
      lightingMode == GlobeLightingMode.day ? 0.0 : keep,
    );
    floats['uNightWeight']!.set(
      lightingMode == GlobeLightingMode.night ? keep : 0.0,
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
      CinematicGlobeTokens.styleCityLightIntensity * keep,
    );
    // A2：tileSat 1.55 在 sRGB 域会把陆地推到荧光绿；降到 1.40 贴近参考的哑光感
    floats['uAlbedoSaturation']!.set(1.48);
    floats['uAlbedoContrast']!.set(CinematicGlobeTokens.tileContrast);
    floats['uAlbedoBrightness']!.set(CinematicGlobeTokens.tileBrightness);
    floats['uReliefStrength']!.set(
      CinematicGlobeTokens.styleReliefStrength * (0.3 + 0.7 * keep),
    );
    // 交接前把方向光收向平光（1.0），避免球面高光与亮色 2D 海面不连续。
    floats['uSunIntensity']!.set(
      1.0 + (CinematicGlobeTokens.styleSunIntensity - 1.0) * keep,
    );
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
