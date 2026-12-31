import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import 'globe_controller.dart';
import 'globe_texture_tier.dart';

/// 2.4 core-first：核心层材质资源（揭幕前加载并随 `SceneView.warmUp` 编译）。
///
/// 顺序与 [GlobeSceneEngine.loadCore] 的结果下标一一对应：
/// earth / cloud / atmosphere / atmosphere_inner / space。
const List<String> kGlobeCoreMaterialAssets = <String>[
  'assets/globe/materials/earth.fmat',
  'assets/globe/materials/cloud.fmat',
  'assets/globe/materials/atmosphere.fmat',
  'assets/globe/materials/atmosphere_inner.fmat',
  'assets/globe/materials/space.fmat',
];

/// 2.2 云层烘焙查表开关：默认开；`--dart-define=EXPLORE_GLOBE_CLOUD_MAP=false`
/// 回退到程序化 fbm 云（`earth_procedural.fmat` / `cloud_procedural.fmat`）。
const bool kExploreGlobeCloudMap = bool.fromEnvironment(
  'EXPLORE_GLOBE_CLOUD_MAP',
  defaultValue: true,
);

/// 2.2：烘焙云场贴图（`tools/bake_globe_cloud_field.py`；R=cumulus、G=cirrus）。
const String kGlobeCloudFieldAsset = 'assets/globe/cloud_field_2k.png';

/// 2.1 深空烘焙开关：默认开；`--dart-define=EXPLORE_GLOBE_SPACE_MAP=false`
/// 回退到程序化 fbm 深空（`space_procedural.fmat`）。
const bool kExploreGlobeSpaceMap = bool.fromEnvironment(
  'EXPLORE_GLOBE_SPACE_MAP',
  defaultValue: true,
);

/// 2.1：烘焙深空静态色场贴图（`tools/bake_globe_space_field.py`；
/// sRGB 编码的线性色 / 16）。
const String kGlobeSpaceFieldAsset = 'assets/globe/space_field_1k.png';

/// 2.2/2.1：按开关取核心层材质清单（顺序与 [GlobeSceneEngine.loadCore]
/// 的结果下标一一对应）；关掉对应烘焙图时换回程序化 fmat。
List<String> globeCoreMaterialAssets({
  bool cloudMap = kExploreGlobeCloudMap,
  bool spaceMap = kExploreGlobeSpaceMap,
}) {
  if (cloudMap && spaceMap) return kGlobeCoreMaterialAssets;
  return <String>[
    for (final String path in kGlobeCoreMaterialAssets)
      if (path == 'assets/globe/materials/earth.fmat' && !cloudMap)
        'assets/globe/materials/earth_procedural.fmat'
      else if (path == 'assets/globe/materials/cloud.fmat' && !cloudMap)
        'assets/globe/materials/cloud_procedural.fmat'
      else if (path == 'assets/globe/materials/space.fmat' && !spaceMap)
        'assets/globe/materials/space_procedural.fmat'
      else
        path,
  ];
}

/// 2.4 core-first：延后层材质资源（首帧之后加载，屏幕外预热帧分片预编译）。
///
/// 顺序与 [GlobeSceneEngine.loadDeferred] 的结果下标一一对应：
/// aurora×6 / ring / stars / dust / guide×3 / meteor×4 / border×2。
const List<String> kGlobeDeferredMaterialAssets = <String>[
  'assets/globe/materials/aurora.fmat',
  'assets/globe/materials/aurora.fmat',
  'assets/globe/materials/aurora.fmat',
  'assets/globe/materials/aurora.fmat',
  'assets/globe/materials/aurora.fmat',
  'assets/globe/materials/aurora.fmat',
  'assets/globe/materials/ring.fmat',
  'assets/globe/materials/stars.fmat',
  'assets/globe/materials/dust.fmat',
  'assets/globe/materials/guide.fmat',
  'assets/globe/materials/guide.fmat',
  'assets/globe/materials/guide.fmat',
  'assets/globe/materials/meteor.fmat',
  'assets/globe/materials/meteor.fmat',
  'assets/globe/materials/meteor.fmat',
  'assets/globe/materials/meteor.fmat',
  'assets/globe/materials/border.fmat',
  'assets/globe/materials/border.fmat',
];

/// 路线 C 的 `flutter_scene` 适配层：隔离引擎 API，负责场景构建、材质参数、
/// 时间推进与资源生命周期。`ExploreMapShell` 只通过本类与 `SceneView` 交互。
///
/// B1：地球/太阳/晨昏线 + 色彩管线（ACES 1.06 / 参考调色 / DPR 上限 2）。
/// B2：极光/云/双壳大气参考移植。
/// B3：行星带/尘粒/3 条发丝引导线、4200 星场、4 条流星、NE 50m 国界/海岸。
class GlobeSceneEngine {
  GlobeSceneEngine();

  Scene? _scene;

  /// 场景实例在 [load] 内创建（需要先 `Scene.initializeStaticResources()`；
  /// `flutter test` 等无 GPU 环境会在创建时抛错，由调用方捕获后退化 2D）。
  Scene get scene {
    final Scene? scene = _scene;
    if (scene == null) {
      throw StateError('GlobeSceneEngine.load() 尚未完成，无法访问场景'); // i18n-ignore
    }
    return scene;
  }

  final List<FmatMaterial> _timeMaterials = <FmatMaterial>[];
  final List<FmatMaterial> _sunMaterials = <FmatMaterial>[];
  final List<FmatMaterial> _lightingMaterials = <FmatMaterial>[];
  final List<Node> _auroraNodes = <Node>[];
  final List<Node> _guideNodes = <Node>[];
  final List<_MeteorEntry> _meteors = <_MeteorEntry>[];

  FmatMaterial? _earthMat;
  FmatMaterial? _cloudMat;
  FmatMaterial? _spaceMat;
  FmatMaterial? _starsMat;
  final List<FmatMaterial> _guideMats = <FmatMaterial>[];
  final List<FmatMaterial> _meteorMats = <FmatMaterial>[];
  final Set<String> _missingParameterWarnings = <String>{};

  Node? _spaceNode;
  Node? _cloudNode;
  Node? _ringNode;
  Node? _dustNode;
  Node? _starNode;
  Node? _borderNode;
  Node? _coastNode;
  FmatMaterial? _dustMat;

  bool _loaded = false;
  bool _deferredLoaded = false;
  bool _disposed = false;
  Object? _error;
  GlobeLightingMode _lightingMode = GlobeLightingMode.fusion;
  bool _showClouds = true;
  bool _showAurora = true;
  bool _showRings = true;
  bool _showSpace = true;
  bool _showBloom = true;
  bool _showStars = true;
  bool _showMeteors = true;
  bool _showBorders = true;
  bool _showDust = true;
  double _pixelScale = 0.0008;
  bool _showVignette = true;
  Vec3? _lastSun;

  /// 1.5：热路径零分配复用区。星场/极光/流星每帧都要写变换，`Camera` 每帧
  /// 重算——此前每帧新建 10+ 个 `Matrix4`/`Vector3`/`PerspectiveCamera`，
  /// 这些对象只活一帧就进 GC。
  late final vm.Matrix4 _auroraTilt = _eulerXyz(0.09, 0.0, 0.20);
  final vm.Matrix4 _starTransform = vm.Matrix4.identity();
  final vm.Matrix4 _auroraSpin = vm.Matrix4.identity();
  final vm.Matrix4 _rotationScratch = vm.Matrix4.identity();
  final vm.Vector3 _meteorPosition = vm.Vector3.zero();
  final vm.Vector3 _unitScale = vm.Vector3.all(1.0);
  final List<vm.Matrix4> _auroraNodeTransforms = <vm.Matrix4>[];
  final PerspectiveCamera _reusableCamera = PerspectiveCamera(
    position: vm.Vector3(0, 0, 3.68),
    target: vm.Vector3.zero(),
    up: vm.Vector3(0, 1, 0),
    fovRadiansY: 45 * math.pi / 180.0,
    fovNear: 0.01,
    fovFar: 200,
  );
  double _lastUpdateTime = double.nan;

  /// 核心层已建好（`Scene` 可渲染；`progressiveReveal=false` 时等于全量）。
  bool get loaded => _loaded;

  /// 2.4：首帧后的其余层（极光/行星带/尘粒/星场/流星/国界）也已挂进场景。
  bool get deferredLoaded => _deferredLoaded;
  Object? get error => _error;

  bool get _isNightActive => _lightingMode != GlobeLightingMode.day;

  static vm.Vector3 _linear(String hex) {
    final int v = int.parse(hex.substring(1), radix: 16);
    double srgbToLinear(double c) => c <= 0.04045
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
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

  /// 完整加载（核心层 + 首帧后的其余层一次建完）。
  ///
  /// 产品默认走 2.4 core-first：[loadCore] 先揭幕，[loadDeferred] 在首帧后
  /// 分帧补齐；`progressiveReveal=false`（回退开关）或一次性对拍时用本方法。
  Future<void> load({
    required GlobeTextureTier tier,
    GlobeLightingMode lightingMode = GlobeLightingMode.fusion,
    bool showClouds = true,
    bool showAurora = true,
    bool showRings = true,
    bool showSpace = true,
    bool showBloom = true,
    bool showStars = true,
    bool showMeteors = true,
    bool showBorders = true,
    bool showDust = true,
    GlobeCamera camera = const GlobeCamera(),
    bool useCloudMap = kExploreGlobeCloudMap,
    bool useSpaceMap = kExploreGlobeSpaceMap,
    void Function(String stage, int ms)? onLoadStage,
  }) async {
    await loadCore(
      tier: tier,
      lightingMode: lightingMode,
      showClouds: showClouds,
      showAurora: showAurora,
      showRings: showRings,
      showSpace: showSpace,
      showBloom: showBloom,
      showStars: showStars,
      showMeteors: showMeteors,
      showBorders: showBorders,
      showDust: showDust,
      camera: camera,
      useCloudMap: useCloudMap,
      useSpaceMap: useSpaceMap,
      onLoadStage: onLoadStage,
    );
    // 此时 SceneView 还没开始 warmUp（视图在 loadCore 返回后才建 SceneView），
    // 全量路径交给 SceneView 的 warmUp 一次编译，不在这里 prepare。
    await loadDeferred(preparePipelines: false, onLoadStage: onLoadStage);
  }

  /// 2.4 core-first 第一段：只加载并构建核心层（地球/云/双层大气/深空 +
  /// 5 张地球贴图），`SceneView` 的 warmUp 只编译这批管线就能揭幕。
  ///
  /// 其余层（极光/行星带/尘粒/星场/流星/国界）由 [loadDeferred] 在首帧之后
  /// 分帧补齐，不占揭幕前的等待时间。
  Future<void> loadCore({
    required GlobeTextureTier tier,
    GlobeLightingMode lightingMode = GlobeLightingMode.fusion,
    bool showClouds = true,
    bool showAurora = true,
    bool showRings = true,
    bool showSpace = true,
    bool showBloom = true,
    bool showStars = true,
    bool showMeteors = true,
    bool showBorders = true,
    bool showDust = true,
    GlobeCamera camera = const GlobeCamera(),
    bool useCloudMap = kExploreGlobeCloudMap,
    bool useSpaceMap = kExploreGlobeSpaceMap,
    void Function(String stage, int ms)? onLoadStage,
  }) async {
    _disposed = false;
    _lightingMode = lightingMode;
    _showClouds = showClouds;
    _showAurora = showAurora;
    _showRings = showRings;
    _showSpace = showSpace;
    _showBloom = showBloom;
    _showStars = showStars;
    _showMeteors = showMeteors;
    _showBorders = showBorders;
    _showDust = showDust;
    final Stopwatch loadWatch = Stopwatch()..start();
    void mark(String stage) =>
        onLoadStage?.call(stage, loadWatch.elapsedMilliseconds);
    try {
      await Scene.initializeStaticResources();
      _scene = Scene();
      mark('static-resources');
      final bool tier4k = tier == GlobeTextureTier.high;
      final String dayPath = tier4k
          ? 'assets/globe/earth_day_4k.webp'
          : 'assets/globe/earth_day_2k.webp';
      final String nightPath = tier4k
          ? 'assets/globe/earth_night_4k.jpg'
          : 'assets/globe/earth_night_2k.jpg';
      // B6：辅助贴图（法线/数据/暗部）按档位取 1K/2K。默认球体屏幕半径约
      // 350 px，中等档 1K 足够；高配仍用 2K。这样 Web/移动首屏少传约 2 MB。
      final String normalPath = tier4k
          ? 'assets/globe/earth_normal_2k.png'
          : 'assets/globe/earth_normal_1k.png';
      final String dataPath = tier4k
          ? 'assets/globe/earth_data_2k.png'
          : 'assets/globe/earth_data_1k.png';
      final String darkPath = tier4k
          ? 'assets/globe/earth_dark_2k.jpg'
          : 'assets/globe/earth_dark_1k.jpg';

      // 2.4 core-first：核心层只含 地球/云/双层大气/深空 与 5 张地球贴图。
      // `SceneView` 的 warmUp 只编译这批管线就能揭幕；其余层由 [loadDeferred]
      // 在首帧之后分帧补齐。分阶段 await 只为记录冷启动分段耗时。
      final Future<List<Object>> materialsFuture = Future.wait<Object>([
        for (final String path in globeCoreMaterialAssets(
          cloudMap: useCloudMap,
          spaceMap: useSpaceMap,
        ))
          loadFmatMaterial(path),
      ]);
      final Future<List<Object>> assetsFuture = Future.wait<Object>([
        loadTexture(dayPath), // 5
        loadTexture(nightPath), // 6
        loadTexture(normalPath), // 7
        loadTexture(dataPath), // 8
        loadTexture(darkPath), // 9
        // 2.2：烘焙云场贴图（仅云图路径需要，放最后避免打乱前面下标）。
        if (useCloudMap) loadTexture(kGlobeCloudFieldAsset), // 10
        // 2.1：烘焙深空静态色场（仅烘焙路径需要）。
        if (useSpaceMap) loadTexture(kGlobeSpaceFieldAsset), // 11
      ]);
      final results = <Object>[...await materialsFuture];
      mark('materials');
      results.addAll(await assetsFuture);
      mark('assets');
      final earthMat = results[0] as FmatMaterial;
      final cloudMat = results[1] as FmatMaterial;
      final atmoMat = results[2] as FmatMaterial;
      final atmoInnerMat = results[3] as FmatMaterial;
      final spaceMat = results[4] as FmatMaterial;
      final dayTex = results[5] as TextureSource;
      final nightTex = results[6] as TextureSource;
      final normalTex = results[7] as TextureSource;
      final dataTex = results[8] as TextureSource;
      final darkTex = results[9] as TextureSource;
      final cloudFieldTex = useCloudMap ? results[10] as TextureSource : null;
      final spaceFieldTex = useSpaceMap
          ? results[useCloudMap ? 11 : 10] as TextureSource
          : null;

      _earthMat = earthMat;
      _cloudMat = cloudMat;
      _spaceMat = spaceMat;

      final vm.Vector3 sunDir = _toVm(camera.sunDirection);

      earthMat.parameters
        ..setTextureSource('day_map', dayTex)
        ..setTextureSource('night_map', nightTex)
        ..setTextureSource('normal_map', normalTex)
        ..setTextureSource('data_map', dataTex)
        ..setTextureSource('dark_map', darkTex)
        ..setVec3('sun_dir', sunDir)
        ..setFloat('time', 0)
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
        ..setVec3('sun_dir', sunDir)
        ..setFloat('time', 0)
        ..setFloat('opacity', 0.25)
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

      // 2.2：地球云影与云层共用同一张烘焙云图（程序化回退路径不声明该采样器）。
      if (cloudFieldTex != null) {
        earthMat.parameters.setTextureSource('cloud_map', cloudFieldTex);
        cloudMat.parameters.setTextureSource('cloud_map', cloudFieldTex);
      }

      atmoMat.parameters
        ..setVec3('sun_dir', sunDir)
        ..setVec3('atmo_inner', _linear('#63d6ff'))
        ..setVec3('atmo_outer', _linear('#2d7cd6'))
        ..setVec3('atmo_twilight', _linear('#ea804e'))
        ..setFloat('strength', 0.72);

      atmoInnerMat.parameters
        ..setVec3('sun_dir', sunDir)
        ..setVec3('atmo_inner', _linear('#63d6ff'))
        ..setVec3('atmo_twilight', _linear('#ea804e'))
        ..setVec3('twilight_rose', _linear('#c85b74'))
        ..setFloat('strength', 0.72);

      spaceMat.parameters
        ..setVec3('sun_dir', sunDir)
        ..setVec3('sun_glow_color', _linear('#fff1d4'))
        ..setFloat('sun_glow_strength', 0.65);
      if (spaceFieldTex != null) {
        // 2.1：静态星云/银河色已在烘焙图里（同一组常量），shader 只叠加太阳项。
        spaceMat.parameters.setTextureSource('space_map', spaceFieldTex);
      } else {
        spaceMat.parameters
          ..setFloat('exposure', 1.0)
          ..setVec3('bg', _linear('#040811'))
          ..setVec3('tint_a', _linear('#0b182c'))
          ..setVec3('tint_b', _linear('#081222'))
          ..setVec3('milky_way', _linear('#1a2b44'))
          ..setVec3('milky_way_core', _linear('#3a3028'));
      }

      // 2.4：核心层只登记核心材质；延后层在 [loadDeferred] 里追加到同样的
      // 角色列表（保证 `_applySun/_applyLighting/updateTime` 对它们同样生效）。
      _timeMaterials
        ..clear()
        ..addAll(<FmatMaterial>[earthMat, cloudMat]);
      _sunMaterials
        ..clear()
        ..addAll(<FmatMaterial>[
          earthMat,
          cloudMat,
          atmoMat,
          atmoInnerMat,
          spaceMat,
        ]);
      _lightingMaterials
        ..clear()
        ..addAll(<FmatMaterial>[earthMat, cloudMat, atmoMat, atmoInnerMat]);
      _auroraNodes.clear();
      _auroraNodeTransforms.clear();
      _guideNodes.clear();
      _meteors.clear();

      _spaceNode = Node(
        name: 'space',
        mesh: Mesh(
          SphereGeometry(radius: 68, segments: 40, rings: 28),
          spaceMat,
        ),
      );
      scene.add(_spaceNode!);
      scene.add(
        Node(
          name: 'earth',
          mesh: Mesh(
            SphereGeometry(radius: 1.0, segments: 128, rings: 96),
            earthMat,
          ),
        ),
      );
      _cloudNode = Node(
        name: 'clouds',
        mesh: Mesh(
          SphereGeometry(radius: 1.016, segments: 96, rings: 64),
          cloudMat,
        ),
      );
      scene.add(_cloudNode!);
      scene.add(
        Node(
          name: 'atmosphere_inner',
          mesh: Mesh(
            SphereGeometry(radius: 1.012, segments: 84, rings: 60),
            atmoInnerMat,
          ),
        ),
      );
      scene.add(
        Node(
          name: 'atmosphere',
          mesh: Mesh(
            SphereGeometry(radius: 1.15, segments: 76, rings: 52),
            atmoMat,
          ),
        ),
      );

      _applySun(camera.sunDirection);
      _applyLighting();
      _applyState();
      _applyEnvironment();
      scene.antiAliasingMode = AntiAliasingMode.fxaa;
      mark('scene-build');
      _loaded = true;
    } catch (e) {
      _error = e;
      rethrow;
    }
  }

  /// 2.4 core-first 第二段：首帧之后加载并构建其余层（极光/行星带/尘粒/引导线/
  /// 星场/流星/国界）。
  ///
  /// 先并发加载资源，再用 `Scene.warmUp(includeOffscreen: true)` 按
  /// [sliceBudget] 分片编译管线（在屏幕外预热帧里编译，不把编译摊进可见帧），
  /// 最后整体挂进场景。
  Future<void> loadDeferred({
    Duration sliceBudget = const Duration(milliseconds: 8),
    bool preparePipelines = true,
    void Function(String stage, int ms)? onLoadStage,
  }) async {
    final Scene? scene = _scene;
    if (_deferredLoaded || _disposed || scene == null) return;
    if (!_loaded) {
      throw StateError(
        'GlobeSceneEngine.loadCore() 尚未完成，无法加载其余层', // i18n-ignore
      );
    }
    final Stopwatch loadWatch = Stopwatch()..start();
    void mark(String stage) =>
        onLoadStage?.call('deferred-$stage', loadWatch.elapsedMilliseconds);
    try {
      // 1.3 + 2.4：其余层的材质（含 6 条极光）、星场 JSON、国界 bin 一次并发。
      final Future<List<Object>> materialsFuture = Future.wait<Object>([
        for (final String path in kGlobeDeferredMaterialAssets)
          loadFmatMaterial(path),
      ]);
      final Future<List<Object>> assetsFuture = Future.wait<Object>([
        rootBundle.loadString('assets/globe/starfield.json'), // 18
        rootBundle.load('assets/globe/borders_ne50m.bin'), // 19
      ]);
      final List<Object> results = <Object>[...await materialsFuture];
      mark('materials');
      results.addAll(await assetsFuture);
      mark('assets');
      if (_disposed || !identical(_scene, scene)) return;

      final List<FmatMaterial> auroraMats = <FmatMaterial>[
        for (int i = 0; i < 6; i++) results[i] as FmatMaterial,
      ];
      final FmatMaterial ringMat = results[6] as FmatMaterial;
      final FmatMaterial starsMat = results[7] as FmatMaterial;
      final FmatMaterial dustMat = results[8] as FmatMaterial;
      final List<FmatMaterial> guideMats = <FmatMaterial>[
        results[9] as FmatMaterial,
        results[10] as FmatMaterial,
        results[11] as FmatMaterial,
      ];
      final List<FmatMaterial> meteorMats = <FmatMaterial>[
        results[12] as FmatMaterial,
        results[13] as FmatMaterial,
        results[14] as FmatMaterial,
        results[15] as FmatMaterial,
      ];
      final FmatMaterial borderMat = results[16] as FmatMaterial;
      final FmatMaterial coastMat = results[17] as FmatMaterial;
      final String starfieldJson = results[18] as String;
      final ByteData borderBytes = results[19] as ByteData;

      _starsMat = starsMat;
      _dustMat = dustMat;
      _guideMats
        ..clear()
        ..addAll(guideMats);
      _meteorMats
        ..clear()
        ..addAll(meteorMats);

      // 太阳取当前值（揭幕后用户可能已切换太阳预设）。
      final vm.Vector3 sunDir = _toVm(_lastSun ?? const Vec3(0, 0, 1));

      ringMat.parameters
        ..setVec3('sun_dir', sunDir)
        ..setFloat('time', 0)
        ..setFloat('opacity', 0.22)
        ..setFloat('ring_density', 1.0)
        ..setFloat('layer_fade', 1.0)
        ..setFloat('planet_radius', 1.0)
        ..setVec3('inner_color', _linear('#9ab0c4'))
        ..setVec3('outer_color', _linear('#768ea6'))
        ..setVec3('accent_color', _linear('#e8dcc8'))
        ..setVec3('twilight_warm', _linear('#f29248'));

      starsMat.parameters
        ..setFloat('time', 0)
        ..setFloat('global_opacity', 0.96)
        ..setFloat('spike_boost', 0.92)
        ..setFloat('pixel_scale', _pixelScale);

      dustMat.parameters
        ..setVec3('sun_dir', sunDir)
        ..setFloat('time', 0)
        ..setFloat('pixel_scale', _pixelScale)
        ..setVec3('color_dust', _linear('#c9d7e6'))
        ..setVec3('color_accent', _linear('#e8dcc8'))
        ..setVec3('twilight_warm', _linear('#f29248'))
        ..setFloat('ring_density', 1.0)
        ..setFloat('layer_fade', 1.0);

      const List<List<double>> guideSpecs = <List<double>>[
        <double>[1.23, 0.0030, 0.08, 0.0],
        <double>[1.66, 0.0026, 0.08 * 0.78, 40.0],
        <double>[1.80, 0.0022, 0.08 * 0.42, 0.0],
      ];
      for (int i = 0; i < guideMats.length; i++) {
        final List<double> g = guideSpecs[i];
        guideMats[i].parameters
          ..setVec3('color', _linear('#c2d3e2'))
          ..setVec3('accent', _linear('#e8dcc8'))
          ..setFloat('opacity', g[2])
          ..setFloat('layer_fade', 1.0)
          ..setFloat('ring_density', 1.0)
          ..setFloat('dash_count', g[3])
          ..setVec3('sun_dir', sunDir)
          ..setFloat('planet_radius', 1.0)
          ..setFloat('time', 0);
      }

      borderMat.parameters
        // 参考 vectorBorders：borders #ffffff 0.32 / coasts #dff2ff 0.14，
        // 硬件 1px 线；本实现用带宽四边形，宽度与不透明度按 1px 视觉等效收敛。
        // B4：带宽四边形的覆盖大于 1px 硬件线，B3 实测线亮 96.9 vs 参考 87.5，
        // 这里按亮度比 0.903 下调不透明度（0.30→0.271、0.14→0.126）。
        ..setVec3('color', _linear('#ffffff'))
        ..setFloat('opacity', 0.271);
      coastMat.parameters
        ..setVec3('color', _linear('#dff2ff'))
        ..setFloat('opacity', 0.126);

      _timeMaterials.addAll(<FmatMaterial>[
        ringMat,
        ...guideMats,
        dustMat,
        starsMat,
        ...auroraMats,
      ]);
      _sunMaterials.addAll(<FmatMaterial>[
        ringMat,
        ...guideMats,
        dustMat,
        ...auroraMats,
      ]);
      _lightingMaterials.addAll(<FmatMaterial>[
        ringMat,
        ...guideMats,
        ...auroraMats,
      ]);
      _auroraNodes.clear();
      _auroraNodeTransforms.clear();
      _guideNodes.clear();
      _meteors.clear();

      // 延后层先挂在尚未进场景的容器上：`Scene.warmUp` 的 `extraNodes` 要求
      // 节点不属于任何场景（parent 为 null）。
      final Node deferredRoot = Node(name: 'deferred');

      // B3 行星带：环带 + 720 尘粒 + 3 条发丝引导线共用参考 orbitGroup 朝向。
      final Node orbitGroup = Node(
        name: 'orbit',
        localTransform: _eulerXyz(0.26, 0.14, -0.34),
      );
      deferredRoot.add(orbitGroup);

      _ringNode = Node(
        name: 'ring',
        mesh: Mesh(_buildRingGeometry(1.24, 1.62, 240, 2), ringMat),
      );
      orbitGroup.add(_ringNode!);

      // 参考用 THREE.Points + gl_PointSize 绘制 720 尘粒。B3 的
      // BillboardGeometry 与裸 InstancedMesh 都没有出图；这里改走星场已
      // 验证可绘制的「实例化四边形 + .fmat 顶点广告牌」路径。
      _dustNode = Node(name: 'dust')..frustumCulled = false;
      final InstancedMesh dustMesh = InstancedMesh(
        geometry: _buildBillboardQuad(),
        material: dustMat,
        sortTransparentInstances: false,
      );
      _fillDustInstances(dustMesh);
      _dustNode!.addComponent(InstancedMeshComponent(dustMesh));
      orbitGroup.add(_dustNode!);

      for (int i = 0; i < guideMats.length; i++) {
        final List<double> g = guideSpecs[i];
        final Node guide = Node(
          name: 'guide_$i',
          localTransform: i == 2 ? _eulerXyz(0.14, -0.3, 0.16) : null,
          mesh: Mesh(
            _buildRingGeometry(g[0] - g[1] * 0.5, g[0] + g[1] * 0.5, 220, 1),
            guideMats[i],
          ),
        );
        _guideNodes.add(guide);
        orbitGroup.add(guide);
      }

      const List<List<double>> curtains = <List<double>>[
        <double>[70.0, 0.165, 0.048, 0.4],
        <double>[66.8, 0.135, 0.056, 2.3],
        <double>[63.6, 0.105, 0.042, 4.1],
        <double>[-69.5, 0.155, 0.046, 1.7],
        <double>[-66.0, 0.125, 0.052, 3.6],
        <double>[-63.0, 0.095, 0.038, 5.5],
      ];
      final vm.Matrix4 auroraTilt = _auroraTilt;
      for (int i = 0; i < curtains.length; i++) {
        final List<double> c = curtains[i];
        final FmatMaterial mat = auroraMats[i];
        mat.parameters
          ..setFloat('time', 0)
          ..setFloat('seed', c[3])
          ..setFloat('opacity', 1.12)
          ..setFloat('aurora_boost', 1.0)
          ..setFloat('layer_fade', 1.0)
          ..setVec3('sun_dir', sunDir)
          ..setVec3('color_edge', _linear('#9e54ff'))
          ..setVec3('color_low', _linear('#23f0ad'))
          ..setVec3('color_mid', _linear('#2dc8ff'))
          ..setVec3('color_high', _linear('#e04878'));
        final vm.Matrix4 tilt = vm.Matrix4.identity()..setFrom(auroraTilt);
        final Node node = Node(
          name: 'aurora_$i',
          localTransform: tilt,
          mesh: Mesh(_buildAuroraGeometry(c[0], c[1], c[2], c[3]), mat),
        );
        _auroraNodeTransforms.add(tilt);
        _auroraNodes.add(node);
        deferredRoot.add(node);
      }

      // B3 星场：4200 星实例化（44% 银道聚集 + 65 hero Airy 四芒）。
      _starNode = Node(name: 'stars')..frustumCulled = false;
      final InstancedMesh starsMesh = InstancedMesh(
        geometry: _buildBillboardQuad(),
        material: starsMat,
        sortTransparentInstances: false,
      );
      _fillStarInstances(starsMesh, starfieldJson);
      _starNode!.addComponent(InstancedMeshComponent(starsMesh));
      deferredRoot.add(_starNode!);

      // B3 流星：4 条偶发回收光带。
      const List<List<double>> meteorPresets = <List<double>>[
        <double>[-18, 12, -26, 0.86, -0.45, 0.14, 11.5, 1.5, 19],
        <double>[16, 14, -29, -0.82, -0.51, 0.18, 15.0, 6.2, 22],
        <double>[-12, -6, -24, 0.91, 0.31, -0.10, 18.5, 10.4, 17],
        <double>[20, 4, -27, -0.88, -0.34, 0.22, 21.0, 3.9, 24],
      ];
      final MeshGeometry meteorQuad = _buildMeteorQuad();
      for (int i = 0; i < meteorPresets.length; i++) {
        final List<double> p = meteorPresets[i];
        final vm.Vector3 start = vm.Vector3(p[0], p[1], p[2]);
        final vm.Vector3 dir = vm.Vector3(p[3], p[4], p[5]).normalized();
        final FmatMaterial mat = meteorMats[i];
        mat.parameters
          ..setFloat('alpha', 0.0)
          ..setVec3('color', _linear('#eaf4ff'));
        final Node node = Node(name: 'meteor_$i', mesh: Mesh(meteorQuad, mat));
        node.visible = false;
        deferredRoot.add(node);
        _meteors.add(
          _MeteorEntry(
            node: node,
            mat: mat,
            start: start,
            dir: dir,
            quaternion: vm.Quaternion.fromTwoVectors(vm.Vector3(1, 0, 0), dir),
            period: p[6],
            offset: p[7],
            speed: p[8],
            transform: vm.Matrix4.identity(),
          ),
        );
      }

      // B3 国界/海岸：NE 50m GPU 线段带（台湾仅海岸线，见 bake_globe_borders.py）。
      final _BorderSegments segments = _decodeBorderSegments(borderBytes);
      _coastNode = Node(
        name: 'coastlines',
        mesh: Mesh(
          LineSegmentsGeometry(
            LineSegmentData(positions: segments.coasts),
            width: 0.0018,
          ),
          coastMat,
        ),
      );
      deferredRoot.add(_coastNode!);
      _borderNode = Node(
        name: 'borders',
        mesh: Mesh(
          LineSegmentsGeometry(
            LineSegmentData(positions: segments.borders),
            width: 0.0022,
          ),
          borderMat,
        ),
      );
      deferredRoot.add(_borderNode!);

      _applyLighting();
      _applyState();
      // 时间 uniform 对新增材质强制重写一次（按需渲染静止时下一帧也用上）。
      _lastUpdateTime = double.nan;

      if (preparePipelines) {
        // 已揭幕之后再预编译：分片编译不挡当前画面，失败也不影响核心画面。
        // includeOffscreen：延后层几何（如高纬极光）若落在预热相机视锥外会被
        // 视锥剔除、漏编译管线，所以要求逐项编码；`extraNodes` 让这批节点
        // 只在屏幕外预热帧里出现，不进可见帧。
        try {
          await scene.warmUp(
            <RenderView>[RenderView(camera: _reusableCamera)],
            sliceBudget: sliceBudget,
            includeOffscreen: true,
            extraNodes: <Node>[deferredRoot],
          );
        } catch (e) {
          developer.log('deferred prepare skipped: $e', name: 'globe-material');
        }
        if (_disposed || !identical(_scene, scene)) return;
      }
      scene.add(deferredRoot);
      mark('ready');
      _deferredLoaded = true;
    } catch (e) {
      if (!_disposed) _error ??= e;
      rethrow;
    }
  }

  /// P0/P05 顺序对照（仅 POC/基准诊断用）：覆写深空材质的 `renderOrder`。
  /// 默认 `space.fmat` 声明的 `render_order: 1` 让地球（0）先画；传 `-1`
  /// 可复现「先画全屏深空再被地球覆盖」的旧顺序，用来验证 early-Z 收益。
  void setSpaceRenderOrder(double order) {
    final FmatMaterial? spaceMat = _spaceMat;
    if (spaceMat == null) return;
    spaceMat.renderOrder = order;
  }

  void setVignette(bool enabled) {
    if (_showVignette == enabled) return;
    _showVignette = enabled;
    _applyEnvironment();
  }

  void _applyEnvironment() {
    // 参考口径：ACESFilmicToneMapping + toneMappingExposure 1.06。
    // scene3d 的 ACES 与 Three.js 0.188 同源（shader 内 exposure / 0.6）。
    scene.environmentSettings = EnvironmentSettings(
      toneMapping: ToneMappingMode.aces,
      exposure: 1.06,
      bloomEnabled: _showBloom,
      bloomThreshold: 0.90,
      bloomIntensity: 0.17,
      bloomScatter: 0.58,
      // B6：参考暗角整体只有角落 ~3.4% 压暗。B4 的 beforeTonemap
      // PostEffect 精确但多一个全屏 pass（profile 平均 1.49 ms，直接
      // 把 p95 推到 33 ms）。内置暗角在 ResolvePass 里顺带完成，
      // 把 intensity 标到 0.04 后角落 0.96（参考 0.958）、边缘 0.98
      // （参考 0.983），差异 <0.5%，却省掉整个 pass。
      vignetteEnabled: _showVignette,
      vignetteIntensity: 0.04,
      vignetteRadius: 0.75,
      vignetteSmoothness: 0.5,
    );
    // 参考 UnrealBloomPass 是 5 级 mip；scene3d 默认 6 级（11 个 pass）。
    // 降到 5 级既与参考链长一致，也少一组 downsample/upsample。
    // fireflySuppression 是 scene3d 的额外加权，参考没有；关掉省阈值阶段
    // 的逐 texel 亮度权重。
    scene.postProcess.bloom
      ..levels = 5
      ..fireflySuppression = false;
  }

  void _applySun(Vec3 sun) {
    final Vec3 normalized = sun.normalized();
    final Vec3? last = _lastSun;
    if (last != null &&
        (last.x - normalized.x).abs() < 1e-6 &&
        (last.y - normalized.y).abs() < 1e-6 &&
        (last.z - normalized.z).abs() < 1e-6) {
      return;
    }
    _lastSun = normalized;
    final vm.Vector3 value = _toVm(normalized);
    for (final FmatMaterial m in _sunMaterials) {
      _setVec3IfDeclared(m, 'sun_dir', value);
    }
  }

  void _applyLighting() {
    final double terminator = _lightingMode == GlobeLightingMode.day
        ? 0.0
        : 1.0;
    final double nightWeight = _lightingMode == GlobeLightingMode.night
        ? 1.0
        : 0.0;
    for (final FmatMaterial m in _lightingMaterials) {
      _setFloatIfDeclared(m, 'terminator_enabled', terminator);
      _setFloatIfDeclared(m, 'night_weight', nightWeight);
    }
    final FmatMaterial? spaceMat = _spaceMat;
    if (spaceMat != null) {
      _setFloatIfDeclared(spaceMat, 'night_weight', nightWeight);
    }
    final FmatMaterial? starsMat = _starsMat;
    if (starsMat != null) {
      _setFloatIfDeclared(
        starsMat,
        'global_opacity',
        _isNightActive ? 0.96 : 0.48,
      );
    }
  }

  /// B3 教训：材质列表与 `.fmat` 声明漂移时，直接 `setFloat` 会让整个场景
  /// 加载失败。这里按声明设置，缺失参数只告警一次并跳过，避免单层拖垮首帧。
  void _setFloatIfDeclared(FmatMaterial m, String name, double value) {
    if (!m.parameters.hasParameter(name)) {
      _reportMissingParameter(name);
      return;
    }
    m.parameters.setFloat(name, value);
  }

  void _setVec3IfDeclared(FmatMaterial m, String name, vm.Vector3 value) {
    if (!m.parameters.hasParameter(name)) {
      _reportMissingParameter(name);
      return;
    }
    m.parameters.setVec3(name, value);
  }

  void _reportMissingParameter(String name) {
    if (!_missingParameterWarnings.add(name)) return;
    developer.log(
      'material parameter "$name" is not declared by the target .fmat; skipped',
      name: 'globe-material',
    );
  }

  void _applyState() {
    final FmatMaterial? earthMat = _earthMat;
    if (earthMat != null) {
      earthMat.parameters
        ..setFloat('clouds_enabled', _showClouds ? 1 : 0)
        ..setFloat('aurora_enabled', _showAurora ? 1 : 0);
    }
    _cloudMat?.parameters.setFloat('aurora_enabled', _showAurora ? 1 : 0);
    _cloudNode?.visible = _showClouds;
    _spaceNode?.visible = _showSpace;
    _starNode?.visible = _showStars;
    _ringNode?.visible = _showRings;
    for (final Node n in _guideNodes) {
      n.visible = _showRings;
    }
    _dustNode?.visible = _showDust;
    _borderNode?.visible = _showBorders;
    _coastNode?.visible = _showBorders;
    for (final Node n in _auroraNodes) {
      n.visible = _showAurora;
    }
    _starsMat?.parameters.setFloat(
      'global_opacity',
      _isNightActive ? 0.96 : 0.48,
    );
    if (!_showMeteors) {
      for (final _MeteorEntry e in _meteors) {
        e.node.visible = false;
      }
    }
  }

  void setLightingMode(GlobeLightingMode mode) {
    if (_lightingMode == mode) return;
    _lightingMode = mode;
    // 时间步进被跳过的场景（frozenTime / 按需渲染）：下次 updateTime 必须
    // 重算流星透明度等与时间相关但依赖光照/可见性的量。
    _lastUpdateTime = double.nan;
    _applyLighting();
    _applyState();
  }

  void setBloom(bool enabled) {
    if (_showBloom == enabled) return;
    _showBloom = enabled;
    _applyEnvironment();
  }

  /// 3.3：自适应质量第一档——关抗锯齿（`AntiAliasingMode.none`）；
  /// 恢复时回到默认 `auto`（与未启用自适应前的缺省行为一致）。
  void setAntiAliasing(bool enabled) {
    final Scene? scene = _scene;
    if (scene == null) return;
    final AntiAliasingMode mode = enabled
        ? AntiAliasingMode.auto
        : AntiAliasingMode.none;
    if (scene.antiAliasingMode == mode) return;
    scene.antiAliasingMode = mode;
  }

  void setLayerVisibility({
    bool? clouds,
    bool? aurora,
    bool? rings,
    bool? space,
    bool? stars,
    bool? meteors,
    bool? borders,
    bool? dust,
  }) {
    if (clouds != null) _showClouds = clouds;
    if (aurora != null) _showAurora = aurora;
    if (rings != null) _showRings = rings;
    if (space != null) _showSpace = space;
    if (stars != null) _showStars = stars;
    if (meteors != null) _showMeteors = meteors;
    if (borders != null) _showBorders = borders;
    if (dust != null) _showDust = dust;
    _lastUpdateTime = double.nan;
    _applyState();
  }

  void setSunDirection(Vec3 sun) {
    if (!_loaded) return;
    _applySun(sun);
  }

  void setViewport(Size size, double fovDegrees) {
    if (size.height <= 0) return;
    final double scale =
        2.0 * math.tan(fovDegrees * math.pi / 360.0) / size.height;
    if ((scale - _pixelScale).abs() < 1e-9) return;
    _pixelScale = scale;
    _starsMat?.parameters.setFloat('pixel_scale', scale);
    _dustMat?.parameters.setFloat('pixel_scale', scale);
  }

  /// 每帧推进时间 uniform、星场自转、极光自转与流星位置/透明度。
  ///
  /// 1.5：时间未变化（`frozenTime`/重复帧）直接返回；变换矩阵与临时向量全部
  /// 复用实例字段，稳态每帧不再产生 `Matrix4`/`Vector3` 分配。
  void updateTime(double t) {
    if (t == _lastUpdateTime) return;
    _lastUpdateTime = t;
    for (final FmatMaterial m in _timeMaterials) {
      _setFloatIfDeclared(m, 'time', t);
    }
    if (_starNode != null) {
      _starNode!.localTransform = _starTransform
        ..setIdentity()
        ..rotateY(t * 0.0022);
    }
    if (_auroraNodes.isNotEmpty) {
      final vm.Matrix4 spin = _rotationScratch
        ..setIdentity()
        ..rotateY(t * 0.020);
      final vm.Matrix4 m = _auroraSpin
        ..setFrom(_auroraTilt)
        ..multiply(spin);
      for (int i = 0; i < _auroraNodes.length; i++) {
        while (_auroraNodeTransforms.length <= i) {
          _auroraNodeTransforms.add(vm.Matrix4.identity());
        }
        _auroraNodes[i].localTransform = _auroraNodeTransforms[i]..setFrom(m);
      }
    }
    final double meteorOpacity = _showMeteors
        ? 0.72 * (_isNightActive ? 1.0 : 0.35)
        : 0.0;
    for (final _MeteorEntry e in _meteors) {
      if (meteorOpacity < 0.02) {
        e.node.visible = false;
        continue;
      }
      final double phase = (t + e.offset) % e.period;
      const double activeDur = 1.15;
      if (phase > activeDur) {
        e.node.visible = false;
        continue;
      }
      final double u = phase / activeDur;
      final double env = math.sin(u * math.pi);
      _meteorPosition.setValues(
        e.start.x + e.dir.x * u * e.speed,
        e.start.y + e.dir.y * u * e.speed,
        e.start.z + e.dir.z * u * e.speed,
      );
      e.node.visible = true;
      e.node.localTransform = e.transform
        ..setFromTranslationRotationScale(
          _meteorPosition,
          e.quaternion,
          _unitScale,
        );
      e.mat.parameters.setFloat('alpha', env * env * meteorOpacity * 0.85);
    }
  }

  /// 相机：复用同一个 [PerspectiveCamera] 实例（`SceneView` 每帧调用
  /// `cameraBuilder` 后同步编码，不存在跨帧持有）。
  PerspectiveCamera cameraFor(GlobeCamera camera) {
    final Vec3 forward = camera.forward;
    final double d = camera.distance;
    final PerspectiveCamera cam = _reusableCamera;
    cam.position.setValues(forward.x * d, forward.y * d, forward.z * d);
    cam.target.setValues(0, 0, 0);
    cam.up.setValues(0, 1, 0);
    cam.fovRadiansY = camera.fov * math.pi / 180.0;
    return cam;
  }

  void dispose() {
    _disposed = true;
    _deferredLoaded = false;
    _timeMaterials.clear();
    _sunMaterials.clear();
    _lightingMaterials.clear();
    _auroraNodes.clear();
    _guideNodes.clear();
    _guideMats.clear();
    _meteorMats.clear();
    _meteors.clear();
    _scene?.dispose();
    _scene = null;
  }

  void _fillStarInstances(InstancedMesh mesh, String starfieldJson) {
    final Map<String, dynamic> json =
        jsonDecode(starfieldJson) as Map<String, dynamic>;
    final List<dynamic> rawColors = json['colors'] as List<dynamic>;
    final List<vm.Vector3> colors = <vm.Vector3>[
      for (final dynamic c in rawColors) _linear(c as String),
    ];
    final List<dynamic> stars = json['stars'] as List<dynamic>;
    final vm.Matrix4 identity = vm.Matrix4.identity();
    final Float32List packed = Float32List(7);
    for (int i = 0; i < stars.length; i++) {
      final List<dynamic> s = stars[i] as List<dynamic>;
      final double dx = (s[0] as num).toDouble();
      final double dy = (s[1] as num).toDouble();
      final double dz = (s[2] as num).toDouble();
      final double size = (s[3] as num).toDouble();
      final int colorIndex = (s[4] as num).toInt().clamp(0, colors.length - 1);
      final double phase = (s[5] as num).toDouble();
      final double spike = (s[6] as num).toInt() == 1 ? 1.0 : 0.0;
      final vm.Vector3 color = colors[colorIndex];
      mesh.addInstance(
        identity,
        color: vm.Vector4(color.x, color.y, color.z, 1.0),
      );
      packed[0] = dx * 40.0;
      packed[1] = dy * 40.0;
      packed[2] = dz * 40.0;
      packed[3] = 0.0;
      packed[4] = size;
      packed[5] = phase;
      packed[6] = spike;
      mesh.setInstanceAttributes(i, packed);
    }
  }

  /// 参考 `createKeplerianDustBelt`：720 颗点精灵，开普勒差速、闪烁。
  /// 点尺寸按参考 `gl_PointSize = aSize * 4.6 / depth` 在世界空间换算，
  /// 由 `dust.fmat` 顶点阶段展开成相机朝向四边形。
  ///
  /// B6：实例只上传一次种子（半径/初始角/高度/尺寸），轨道位置由
  /// `dust.fmat` 顶点阶段按 `material_params.time` 复算。此前每帧在 CPU
  /// 重算 720 个中心并逐实例回写，产生 720 次/帧的实例缓冲更新与
  /// `Vector3` 分配，是桌面 p95 66.7 ms 尖峰的主因。
  void _fillDustInstances(InstancedMesh mesh) {
    const int count = 720;
    const double innerRadius = 1.24;
    const double outerRadius = 1.66;
    int s = 419931;
    double rand() {
      s = (s * 16807) % 2147483647;
      return (s - 1) / 2147483646;
    }

    final Float32List packed = Float32List(4);
    for (int i = 0; i < count; i++) {
      double t = rand();
      if (t > 0.59 && t < 0.67) {
        t = t < 0.63 ? 0.54 - rand() * 0.18 : 0.70 + rand() * 0.16;
      }
      final double radius = innerRadius + t * (outerRadius - innerRadius);
      final double angle = rand() * math.pi * 2;
      final double height =
          (rand() - 0.5) * (0.012 + t * 0.022) * (rand() > 0.25 ? 0.6 : 1.0);
      final double size = 0.72 + math.pow(rand(), 4.2) * 1.85;
      final double phase = rand();
      final double tint = rand();
      mesh.addInstance(
        vm.Matrix4.identity(),
        color: vm.Vector4(tint, tint, 0.0, phase),
      );
      packed
        ..[0] = radius
        ..[1] = angle
        ..[2] = height
        ..[3] = size;
      mesh.setInstanceAttributes(i, packed);
    }
  }
}

class _MeteorEntry {
  _MeteorEntry({
    required this.node,
    required this.mat,
    required this.start,
    required this.dir,
    required this.quaternion,
    required this.period,
    required this.offset,
    required this.speed,
    required this.transform,
  });

  final Node node;
  final FmatMaterial mat;
  final vm.Vector3 start;
  final vm.Vector3 dir;
  final vm.Quaternion quaternion;
  final double period;
  final double offset;
  final double speed;

  /// 每条流星独占的局部变换矩阵（复用，不每帧新建）。
  final vm.Matrix4 transform;
}

class _BorderSegments {
  const _BorderSegments(this.borders, this.coasts);
  final Float32List borders;
  final Float32List coasts;
}

_BorderSegments _decodeBorderSegments(ByteData data) {
  final Uint8List bytes = data.buffer.asUint8List(
    data.offsetInBytes,
    data.lengthInBytes,
  );
  final ByteData view = ByteData.sublistView(bytes);
  if (String.fromCharCodes(bytes.sublist(0, 4)) != 'FTB1') {
    throw const FormatException('borders asset: bad magic');
  }
  final int version = view.getUint16(4, Endian.little);
  if (version != 1) {
    throw FormatException('borders asset: unsupported version $version');
  }
  final int borderCount = view.getUint32(8, Endian.little);
  final int coastCount = view.getUint32(12, Endian.little);
  int offset = 16;

  Float32List readSegments(int count, double radius) {
    final List<double> out = <double>[];
    for (int i = 0; i < count; i++) {
      final int points = view.getUint32(offset, Endian.little);
      offset += 4;
      double prevX = 0, prevY = 0, prevZ = 0;
      for (int p = 0; p < points; p++) {
        final int lonQ = view.getUint16(offset, Endian.little);
        final int latQ = view.getUint16(offset + 2, Endian.little);
        offset += 4;
        final double lon = lonQ / 65535.0 * 360.0 - 180.0;
        final double lat = latQ / 65535.0 * 180.0 - 90.0;
        final double phi = (90.0 - lat) * math.pi / 180.0;
        final double theta = (lon + 180.0) * math.pi / 180.0;
        final double x = -radius * math.sin(phi) * math.cos(theta);
        final double y = radius * math.cos(phi);
        final double z = radius * math.sin(phi) * math.sin(theta);
        if (p > 0) {
          out
            ..add(prevX)
            ..add(prevY)
            ..add(prevZ)
            ..add(x)
            ..add(y)
            ..add(z);
        }
        prevX = x;
        prevY = y;
        prevZ = z;
      }
    }
    return Float32List.fromList(out);
  }

  final Float32List borders = readSegments(borderCount, 1.0046);
  final Float32List coasts = readSegments(coastCount, 1.0043);
  return _BorderSegments(borders, coasts);
}

MeshGeometry _buildBillboardQuad() {
  final GeometryBuilder builder = GeometryBuilder();
  builder
    ..addVertex(vm.Vector3(-0.5, -0.5, 0))
    ..addVertex(vm.Vector3(0.5, -0.5, 0))
    ..addVertex(vm.Vector3(0.5, 0.5, 0))
    ..addVertex(vm.Vector3(-0.5, 0.5, 0))
    ..addTriangle(0, 1, 2)
    ..addTriangle(0, 2, 3);
  return builder.build();
}

MeshGeometry _buildMeteorQuad() {
  final GeometryBuilder builder = GeometryBuilder();
  const double halfW = 1.4;
  const double halfH = 0.016;
  builder
    ..texCoord(vm.Vector2(0, 0))
    ..addVertex(vm.Vector3(-halfW, -halfH, 0))
    ..texCoord(vm.Vector2(1, 0))
    ..addVertex(vm.Vector3(halfW, -halfH, 0))
    ..texCoord(vm.Vector2(1, 1))
    ..addVertex(vm.Vector3(halfW, halfH, 0))
    ..texCoord(vm.Vector2(0, 1))
    ..addVertex(vm.Vector3(-halfW, halfH, 0))
    ..addTriangle(0, 1, 2)
    ..addTriangle(0, 2, 3);
  return builder.build();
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
        ..addVertex(
          vm.Vector3(
            rScale * rLat * math.cos(angle),
            rScale * yLat,
            rScale * rLat * math.sin(angle),
          ),
        );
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
      // 参考 RingGeometry 先位于 XY 平面再 rotateX(-π/2)，局部位置 (cos, 0, -sin)，
      // UV.y = atan2(y, x)/(2π)+0.5 = u + 0.5。
      builder
        ..texCoord(vm.Vector2(rT, u + 0.5))
        ..addVertex(vm.Vector3(r * math.cos(angle), 0, -r * math.sin(angle)));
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
