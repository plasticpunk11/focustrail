import 'dart:math' as math;

import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import 'globe_controller.dart';
import 'globe_renderer.dart' show GlobeTextureTier;

/// 路线 C 的 `flutter_scene` 适配层：隔离引擎 API，负责场景构建、材质参数、
/// 时间推进与资源生命周期。`ExploreMapShell` 只通过本类与 `SceneView` 交互。
///
/// B1 范围：地球/太阳/晨昏线 + 色彩管线（ACES 1.06 / 参考调色 / DPR 上限 2）
/// + 深空/云/大气/极光/环的最小完整场景；B2–B4 再逐层精修。
class GlobeSceneEngine {
  GlobeSceneEngine();

  final Scene scene = Scene();
  final List<FmatMaterial> _timeMaterials = <FmatMaterial>[];
  final List<Node> _auroraNodes = <Node>[];

  bool _loaded = false;
  Object? _error;
  GlobeLightingMode _lightingMode = GlobeLightingMode.fusion;
  bool _showClouds = true;
  bool _showAurora = true;
  bool _showRings = true;
  bool _showSpace = true;
  bool _showBloom = true;

  bool get loaded => _loaded;
  Object? get error => _error;

  static vm.Vector3 _linear(String hex) {
    final int v = int.parse(hex.substring(1), radix: 16);
    double srgbToLinear(double c) =>
        c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
    return vm.Vector3(
      srgbToLinear(((v >> 16) & 0xFF) / 255.0),
      srgbToLinear(((v >> 8) & 0xFF) / 255.0),
      srgbToLinear((v & 0xFF) / 255.0),
    );
  }

  static vm.Vector3 _toVm(Vec3 v) => vm.Vector3(v.x, v.y, v.z);

  static vm.Matrix4 _eulerXyz(double x, double y, double z) {
    return vm.Matrix4.rotationX(x)
      ..multiply(vm.Matrix4.rotationY(y))
      ..multiply(vm.Matrix4.rotationZ(z));
  }

  Future<void> load({
    required GlobeTextureTier tier,
    GlobeLightingMode lightingMode = GlobeLightingMode.fusion,
    bool showClouds = true,
    bool showAurora = true,
    bool showRings = true,
    bool showSpace = true,
    bool showBloom = true,
    GlobeCamera camera = const GlobeCamera(),
  }) async {
    _lightingMode = lightingMode;
    _showClouds = showClouds;
    _showAurora = showAurora;
    _showRings = showRings;
    _showSpace = showSpace;
    _showBloom = showBloom;
    try {
      await Scene.initializeStaticResources();
      final bool tier4k = tier == GlobeTextureTier.high;
      final String dayPath = tier4k
          ? 'assets/globe/earth_day_4k.webp'
          : 'assets/globe/earth_day_2k.webp';
      final String nightPath = tier4k
          ? 'assets/globe/earth_night_4k.jpg'
          : 'assets/globe/earth_night_2k.jpg';

      final results = await Future.wait<Object>([
        loadFmatMaterial('assets/globe/materials/earth.fmat'),
        loadFmatMaterial('assets/globe/materials/cloud.fmat'),
        loadFmatMaterial('assets/globe/materials/atmosphere.fmat'),
        loadFmatMaterial('assets/globe/materials/aurora.fmat'),
        loadFmatMaterial('assets/globe/materials/ring.fmat'),
        loadFmatMaterial('assets/globe/materials/space.fmat'),
        loadTexture(dayPath),
        loadTexture(nightPath),
        loadTexture('assets/globe/earth_normal_2k.png'),
        loadTexture('assets/globe/earth_data_2k.png'),
        loadTexture('assets/globe/earth_dark_2k.jpg'),
      ]);
      final earthMat = results[0] as FmatMaterial;
      final cloudMat = results[1] as FmatMaterial;
      final atmoMat = results[2] as FmatMaterial;
      final ringMat = results[4] as FmatMaterial;
      final spaceMat = results[5] as FmatMaterial;
      final dayTex = results[6] as TextureSource;
      final nightTex = results[7] as TextureSource;
      final normalTex = results[8] as TextureSource;
      final dataTex = results[9] as TextureSource;
      final darkTex = results[10] as TextureSource;

      final vm.Vector3 sunDir = _toVm(camera.sunDirection);
      final double terminator = _lightingMode == GlobeLightingMode.day ? 0.0 : 1.0;
      final double nightWeight = _lightingMode == GlobeLightingMode.night ? 1.0 : 0.0;

      // 参考项目默认：style=ne2、mood=cinematic、lighting=fusion、tuning=1.0。
      // 地球 day_map 是 NE2 等距圆柱纹理，因此使用参考 tileLayer 的 NE2 覆盖值
      // （sat 1.55 / con 1.55 / bri 0.88 / pivot 0.78 / replaceWhiteOcean=true）。
      earthMat.parameters
        ..setTextureSource('day_map', dayTex)
        ..setTextureSource('night_map', nightTex)
        ..setTextureSource('normal_map', normalTex)
        ..setTextureSource('data_map', dataTex)
        ..setTextureSource('dark_map', darkTex)
        ..setVec3('sun_dir', sunDir)
        ..setFloat('time', 0)
        ..setFloat('terminator_enabled', terminator)
        ..setFloat('night_weight', nightWeight)
        ..setFloat('clouds_enabled', _showClouds ? 1 : 0)
        ..setFloat('aurora_enabled', _showAurora ? 1 : 0)
        ..setFloat('exposure', 1.0)
        ..setVec3('night_ocean', _linear('#02060e'))
        ..setVec3('night_land', _linear('#080e1a'))
        ..setVec3('city_core', _linear('#fff3d6'))
        ..setVec3('city_warm', _linear('#f09a40'))
        ..setVec3('twilight_warm', _linear('#f29248'))
        ..setVec3('twilight_rose', _linear('#c85b74'))
        ..setVec3('twilight_color', _linear('#2c4c9e'))
        ..setVec3('atmo_inner', _linear('#63d6ff'))
        ..setVec3('aurora_low', _linear('#23f0ad'))
        ..setVec3('aurora_high', _linear('#e04878'))
        ..setVec3('sun_color', _linear('#fffbf0'))
        ..setVec3('ambient_cool', _linear('#a8cbe0'))
        ..setVec3('sea_deep', _linear('#4aa8d1'))
        ..setVec3('sea_mid', _linear('#69c2e0'))
        ..setVec3('sea_shelf', _linear('#e3f5f7'))
        ..setVec3('focus_dir', vm.Vector3(0, 1, 0))
        ..setFloat('city_intensity', 0.98)
        ..setFloat('city_boost', 1.0)
        ..setFloat('aurora_boost', 1.0)
        ..setFloat('always_city_lights', 0.0)
        ..setFloat('focus_weight', 0.0)
        ..setFloat('albedo_saturation', 1.55)
        ..setFloat('albedo_contrast', 1.55)
        ..setFloat('albedo_brightness', 0.88)
        ..setFloat('albedo_pivot', 0.78)
        ..setFloat('replace_white_ocean', 1.0)
        ..setFloat('relief_strength', 0.52)
        ..setFloat('ocean_shininess', 0.26)
        ..setFloat('atmo_strength', 0.72)
        ..setFloat('sun_intensity', 1.06)
        ..setFloat('direct_output', 0.0);

      cloudMat.parameters
        ..setTextureSource('night_map', nightTex)
        ..setTextureSource('data_map', dataTex)
        ..setVec3('sun_dir', sunDir)
        ..setFloat('time', 0)
        ..setFloat('opacity', 0.25)
        ..setFloat('aurora_enabled', _showAurora ? 1 : 0)
        ..setFloat('terminator_enabled', terminator)
        ..setFloat('night_weight', nightWeight)
        ..setVec3('cloud_day', _linear('#ffffff'))
        ..setVec3('cloud_shadow', _linear('#c9d7e3'))
        ..setVec3('cloud_twilight', _linear('#f59c6c'))
        ..setVec3('twilight_rose', _linear('#c85b74'))
        ..setVec3('cloud_night', _linear('#0e182a'))
        ..setVec3('city_warm', _linear('#f09a40'))
        ..setVec3('aurora_low', _linear('#23f0ad'))
        ..setFloat('cloud_density', 1.0)
        ..setFloat('layer_fade', 1.0)
        ..setFloat('city_boost', 1.0)
        ..setVec3('focus_dir', vm.Vector3(0, 1, 0))
        ..setFloat('focus_weight', 0.0);

      atmoMat.parameters
        ..setVec3('sun_dir', sunDir)
        ..setVec3('atmo_inner', _linear('#63d6ff'))
        ..setVec3('atmo_outer', _linear('#2d7cd6'))
        ..setVec3('atmo_twilight', _linear('#ea804e'))
        ..setFloat('strength', 0.72)
        ..setFloat('night_weight', nightWeight);

      ringMat.parameters
        ..setVec3('sun_dir', sunDir)
        ..setFloat('time', 0)
        ..setFloat('opacity', 0.22)
        ..setFloat('ring_density', 1.0)
        ..setFloat('planet_radius', 1.0)
        ..setFloat('terminator_enabled', terminator)
        ..setFloat('night_weight', nightWeight)
        ..setVec3('inner_color', _linear('#9ab0c4'))
        ..setVec3('outer_color', _linear('#768ea6'))
        ..setVec3('accent_color', _linear('#e8dcc8'))
        ..setVec3('twilight_warm', _linear('#f29248'));

      spaceMat.parameters
        ..setVec3('sun_dir', sunDir)
        ..setFloat('night_weight', nightWeight)
        ..setFloat('exposure', 1.0)
        ..setVec3('bg', _linear('#040811'))
        ..setVec3('tint_a', _linear('#0b182c'))
        ..setVec3('tint_b', _linear('#081222'))
        ..setVec3('milky_way', _linear('#1a2b44'))
        ..setVec3('milky_way_core', _linear('#3a3028'))
        ..setVec3('sun_glow_color', _linear('#fff1d4'))
        ..setFloat('sun_glow_strength', 0.65);

      _timeMaterials
        ..add(earthMat)
        ..add(cloudMat)
        ..add(ringMat);

      if (_showSpace) {
        scene.add(Node(
          name: 'space',
          mesh: Mesh(SphereGeometry(radius: 50, segments: 48, rings: 24), spaceMat),
        ));
      }
      scene.add(Node(
        name: 'earth',
        mesh: Mesh(SphereGeometry(radius: 1.0, segments: 128, rings: 96), earthMat),
      ));
      if (_showClouds) {
        scene.add(Node(
          name: 'clouds',
          mesh: Mesh(SphereGeometry(radius: 1.016, segments: 96, rings: 64), cloudMat),
        ));
      }
      scene.add(Node(
        name: 'atmosphere',
        mesh: Mesh(SphereGeometry(radius: 1.15, segments: 76, rings: 52), atmoMat),
      ));
      if (_showRings) {
        scene.add(Node(
          name: 'ring',
          localTransform: _eulerXyz(0.26, 0.14, -0.34),
          mesh: Mesh(_buildRingGeometry(1.24, 1.62, 240, 2), ringMat),
        ));
      }
      if (_showAurora) {
        const List<List<double>> curtains = <List<double>>[
          <double>[70.0, 0.165, 0.048, 0.4],
          <double>[66.8, 0.135, 0.056, 2.3],
          <double>[63.6, 0.105, 0.042, 4.1],
          <double>[-69.5, 0.155, 0.046, 1.7],
          <double>[-66.0, 0.125, 0.052, 3.6],
          <double>[-63.0, 0.095, 0.038, 5.5],
        ];
        final vm.Matrix4 auroraTilt = _eulerXyz(0.09, 0.0, 0.20);
        for (int i = 0; i < curtains.length; i++) {
          final List<double> c = curtains[i];
          final FmatMaterial mat =
              await loadFmatMaterial('assets/globe/materials/aurora.fmat');
          mat.parameters
            ..setFloat('time', 0)
            ..setFloat('seed', c[3])
            ..setFloat('opacity', 1.12)
            ..setFloat('terminator_enabled', terminator)
            ..setFloat('night_weight', nightWeight)
            ..setVec3('sun_dir', sunDir)
            ..setVec3('color_edge', _linear('#9e54ff'))
            ..setVec3('color_low', _linear('#23f0ad'))
            ..setVec3('color_mid', _linear('#2dc8ff'))
            ..setVec3('color_high', _linear('#e04878'));
          _timeMaterials.add(mat);
          final Node node = Node(
            name: 'aurora_$i',
            localTransform: auroraTilt.clone(),
            mesh: Mesh(_buildAuroraGeometry(c[0], c[1], c[2], c[3]), mat),
          );
          _auroraNodes.add(node);
          scene.add(node);
        }
      }

      // 参考口径：ACESFilmicToneMapping + toneMappingExposure 1.06。
      // scene3d 的 ACES 与 Three.js 0.188 同源（shader 内 exposure / 0.6）。
      scene.environmentSettings = EnvironmentSettings(
        toneMapping: ToneMappingMode.aces,
        exposure: 1.06,
        bloomEnabled: _showBloom,
        bloomThreshold: 0.90,
        bloomIntensity: 0.17,
        bloomScatter: 0.58,
        vignetteEnabled: true,
        vignetteIntensity: 0.18,
        vignetteRadius: 0.75,
        vignetteSmoothness: 0.5,
      );
      scene.antiAliasingMode = AntiAliasingMode.fxaa;
      _loaded = true;
    } catch (e) {
      _error = e;
      rethrow;
    }
  }

  /// 每帧推进时间 uniform 与极光自转（参考 `auroraSpinGroup.rotation.y = t * 0.020`）。
  void updateTime(double t) {
    for (final FmatMaterial m in _timeMaterials) {
      m.parameters.setFloat('time', t);
    }
    if (_auroraNodes.isNotEmpty) {
      final vm.Matrix4 spin = vm.Matrix4.rotationY(t * 0.020);
      final vm.Matrix4 m = _eulerXyz(0.09, 0.0, 0.20)..multiply(spin);
      for (final Node n in _auroraNodes) {
        n.localTransform = m.clone();
      }
    }
  }

  PerspectiveCamera cameraFor(GlobeCamera camera) {
    final vm.Vector3 forward = _toVm(camera.forward);
    return PerspectiveCamera(
      position: forward * camera.distance,
      target: vm.Vector3.zero(),
      up: vm.Vector3(0, 1, 0),
      fovRadiansY: camera.fov * math.pi / 180.0,
      fovNear: 0.01,
      fovFar: 200,
    );
  }

  void dispose() {
    _timeMaterials.clear();
    _auroraNodes.clear();
    scene.dispose();
  }
}

MeshGeometry _buildAuroraGeometry(
  double latDeg,
  double height,
  double waveAmp,
  double seed,
) {
  const int segments = 224;
  const int heightSegs = 18;
  const double baseRadius = 1.018;
  final double latRad = latDeg * math.pi / 180.0;
  final GeometryBuilder builder = GeometryBuilder();
  const int row = segments + 1;
  for (int iy = 0; iy <= heightSegs; iy++) {
    final double v = iy / heightSegs;
    final double rScale = baseRadius + math.pow(v, 1.08) * height;
    for (int ix = 0; ix <= segments; ix++) {
      final double u = ix / segments;
      final double angle = u * math.pi * 2;
      final double wobble =
          math.sin(angle * 2.0 + seed) * waveAmp +
          math.cos(angle * 4.0 - seed * 1.4) * (waveAmp * 0.58) +
          math.sin(angle * 7.0 + seed * 2.3) * (waveAmp * 0.34) +
          math.cos(angle * 11.0 - seed * 0.9) * (waveAmp * 0.16);
      final double effLat = latRad + (latDeg >= 0 ? wobble : -wobble);
      final double rLat = math.cos(effLat);
      final double yLat = math.sin(effLat);
      builder
        ..texCoord(vm.Vector2(u, v))
        ..addVertex(vm.Vector3(
          rScale * rLat * math.cos(angle),
          rScale * yLat,
          rScale * rLat * math.sin(angle),
        ));
    }
  }
  for (int iy = 0; iy < heightSegs; iy++) {
    for (int ix = 0; ix < segments; ix++) {
      final int a = iy * row + ix;
      final int b = a + 1;
      final int c = a + row;
      final int d = c + 1;
      builder
        ..addTriangle(a, c, b)
        ..addTriangle(b, c, d);
    }
  }
  return builder.build();
}

MeshGeometry _buildRingGeometry(
  double inner,
  double outer,
  int segments,
  int radialSegs,
) {
  final GeometryBuilder builder = GeometryBuilder();
  final int row = segments + 1;
  for (int ir = 0; ir <= radialSegs; ir++) {
    final double rT = ir / radialSegs;
    final double r = inner + (outer - inner) * rT;
    for (int ia = 0; ia <= segments; ia++) {
      final double u = ia / segments;
      final double angle = u * math.pi * 2;
      builder
        ..texCoord(vm.Vector2(rT, u))
        ..addVertex(vm.Vector3(r * math.cos(angle), 0, r * math.sin(angle)));
    }
  }
  for (int ir = 0; ir < radialSegs; ir++) {
    for (int ia = 0; ia < segments; ia++) {
      final int a = ir * row + ia;
      final int b = a + 1;
      final int c = a + row;
      final int d = c + 1;
      builder
        ..addTriangle(a, b, c)
        ..addTriangle(b, d, c);
    }
  }
  return builder.build();
}
