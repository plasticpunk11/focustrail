import 'dart:js_interop';

import 'package:flutter/material.dart';

import '../features/explore/globe/globe_adaptive_quality.dart';
import '../features/explore/globe/globe_controller.dart';
import '../features/explore/globe/globe_pixel_budget.dart';
import '../features/explore/globe/globe_poc_bridge.dart';
import '../features/explore/globe/globe_scene_engine_view.dart';
import '../features/explore/globe/globe_texture_tier.dart'
    show GlobeTextureTier;

/// 3D 地球（`flutter_scene`）POC 对拍入口，查询参数：
/// (lat/lon/dist/sun/sunLat/lighting/clouds/aurora/rings/bloom/space/
/// stars/meteors/borders/dust/tier/frozen/time/progressive/cloudmap/
/// spacemap/spacefirst/pixelbudget/dprcap/adapt/interact）。
///
/// B3 起额外暴露 `window.__globePoc.apply({...})`（仅 dev 入口），相机/太阳/
/// 时间/图层切换不 reload 页面；首帧后输出 `[globe-timing] first-frame`。
@JS('performance.now')
external double _performanceNow();

void main() {
  // 冷启动分段：navigationStart → Dart main。其余阶段由引擎/视图打点。
  // ignore: avoid_print
  print(
    '[globe-timing] {"event":"stage","stage":"nav-to-main",'
    '"ms":${_performanceNow().round()}}',
  );
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GlobeScenePocPage(),
    ),
  );
}

class GlobeScenePocPage extends StatefulWidget {
  const GlobeScenePocPage({super.key});

  @override
  State<GlobeScenePocPage> createState() => _GlobeScenePocPageState();
}

class _GlobeScenePocPageState extends State<GlobeScenePocPage> {
  late final Map<String, String> _q;
  late final GlobeController _controller;
  late final GlobeTextureTier _tier;
  late final Stopwatch _stopwatch;

  GlobeLightingMode _lighting = GlobeLightingMode.fusion;
  bool _showClouds = true;
  bool _showAurora = true;
  bool _showRings = true;
  bool _showBloom = true;
  bool _showVignette = true;
  bool _showSpace = true;
  bool _showStars = true;
  bool _showMeteors = true;
  bool _showBorders = true;
  bool _showDust = true;
  bool _progressive = true;
  bool _useCloudMap = true;
  bool _useSpaceMap = true;
  bool _spaceFirst = false;
  double _pixelBudget = kExploreGlobePixelBudget;
  double _dprCap = kGlobeMaxDpr;
  bool _adaptive = false;
  bool _interactionScale = true;
  double? _frozenTime;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
    _q = Uri.base.queryParameters;
    double numArg(String key, double fallback) =>
        double.tryParse(_q[key] ?? '') ?? fallback;
    bool flagArg(String key, bool fallback) {
      final String? v = _q[key];
      if (v == null) return fallback;
      return v != '0' && v != 'false';
    }

    _lighting = _parseLighting(_q['lighting']) ?? GlobeLightingMode.fusion;
    _tier = (_q['tier'] == '4k' || _q['tier'] == 'high')
        ? GlobeTextureTier.high
        : GlobeTextureTier.medium;
    _showClouds = flagArg('clouds', true);
    _showAurora = flagArg('aurora', true);
    _showRings = flagArg('rings', true);
    _showBloom = flagArg('bloom', true);
    _showVignette = flagArg('vignette', true);
    _showSpace = flagArg('space', true);
    _showStars = flagArg('stars', true);
    _showMeteors = flagArg('meteors', true);
    _showBorders = flagArg('borders', true);
    _showDust = flagArg('dust', true);
    _progressive = flagArg('progressive', true);
    _useCloudMap = flagArg('cloudmap', true);
    _useSpaceMap = flagArg('spacemap', true);
    _spaceFirst = flagArg('spacefirst', false);
    // Phase 3 对拍参数：`pixelbudget=0` 关闭预算；`dprcap=1` 模拟环境降级；
    // `adapt=1` 开自适应质量（默认关，保持既有截图/基准与 Phase 2 可比）。
    _pixelBudget = numArg('pixelbudget', kExploreGlobePixelBudget);
    _dprCap = numArg('dprcap', kGlobeMaxDpr);
    _adaptive = flagArg('adapt', false);
    _interactionScale = flagArg('interact', true);
    _frozenTime = _q['frozen'] == '1' || _q['time'] != null
        ? (double.tryParse(_q['time'] ?? '') ?? 0)
        : null;
    _controller = GlobeController(
      autoRotate: false,
      camera: GlobeCamera(
        lat: numArg('lat', 26),
        lon: numArg('lon', 74),
        distance: numArg('dist', 3.68),
        sunAngle: numArg('sun', 34),
        sunLat: numArg('sunLat', 16),
      ),
    );
    globePocInstall(_applyFromJs);
  }

  static GlobeLightingMode? _parseLighting(Object? raw) {
    return switch (raw) {
      'day' => GlobeLightingMode.day,
      'night' => GlobeLightingMode.night,
      'fusion' => GlobeLightingMode.fusion,
      _ => null,
    };
  }

  static double? _number(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static bool _flag(Object? value, bool fallback) {
    if (value == null) return fallback;
    if (value is bool) return value;
    if (value is num) return value != 0;
    final String s = value.toString().toLowerCase();
    return s != '0' && s != 'false';
  }

  void _applyFromJs(Map<String, Object?> values) {
    if (!mounted) return;
    final double? lat = _number(values['lat']);
    final double? lon = _number(values['lon']);
    final double? dist = _number(values['dist']);
    if (lat != null || lon != null || dist != null) {
      _controller.setPose(lat: lat, lon: lon, distance: dist);
    }
    final double? sun = _number(values['sun']);
    final double? sunLat = _number(values['sunLat']);
    if (sun != null || sunLat != null) {
      _controller.setSun(sunAngle: sun, sunLat: sunLat);
    }
    final GlobeLightingMode? lighting = _parseLighting(values['lighting']);
    final bool clouds = _flag(values['clouds'], _showClouds);
    final bool aurora = _flag(values['aurora'], _showAurora);
    final bool rings = _flag(values['rings'], _showRings);
    final bool bloom = _flag(values['bloom'], _showBloom);
    final bool vignette = _flag(values['vignette'], _showVignette);
    final bool space = _flag(values['space'], _showSpace);
    final bool stars = _flag(values['stars'], _showStars);
    final bool meteors = _flag(values['meteors'], _showMeteors);
    final bool borders = _flag(values['borders'], _showBorders);
    final bool dust = _flag(values['dust'], _showDust);
    double? frozenTime = _frozenTime;
    if (values.containsKey('frozen') || values.containsKey('time')) {
      final bool frozen = _flag(values['frozen'], true);
      frozenTime = frozen ? (_number(values['time']) ?? 0.0) : null;
    }
    setState(() {
      if (lighting != null) _lighting = lighting;
      _showClouds = clouds;
      _showAurora = aurora;
      _showRings = rings;
      _showBloom = bloom;
      _showVignette = vignette;
      _showSpace = space;
      _showStars = stars;
      _showMeteors = meteors;
      _showBorders = borders;
      _showDust = dust;
      _frozenTime = frozenTime;
    });
  }

  void _onFirstFrame() {
    if (!mounted) return;
    // ignore: avoid_print
    print(
      '[globe-timing] {"event":"first-frame","engine":"flutter_scene","ms":${_stopwatch.elapsedMilliseconds}}',
    );
    // 2.4：core-first 时首帧只保证核心层可见，等 `onLayersReady` 再置 ready，
    // 避免截图/基准在其余层补齐前抓帧；回退路径（progressive=0）保持旧时序。
    if (!_progressive) globePocSetReady(true);
  }

  /// 2.4：延后层阶段结束（全层就绪；回退路径加载完成即触发）。
  void _onLayersReady() {
    if (!mounted) return;
    // ignore: avoid_print
    print(
      '[globe-timing] {"ready":true,"engine":"flutter_scene","tier":"${_tier.name}","progressive":$_progressive}',
    );
    // ignore: avoid_print
    print(
      '[globe-timing] {"event":"stage","stage":"layers-ready","ms":${_stopwatch.elapsedMilliseconds},"totalMs":${_stopwatch.elapsedMilliseconds}}',
    );
    globePocSetReady(true);
  }

  void _onLoadStage(String stage, int ms) {
    if (!mounted) return;
    // ignore: avoid_print
    print(
      '[globe-timing] {"event":"stage","stage":"$stage","ms":$ms,'
      '"totalMs":${_stopwatch.elapsedMilliseconds}}',
    );
  }

  void _onFrame(int frames) {
    globePocSetFrames(frames);
  }

  void _onQualityEvent(GlobeQualityEvent event) {
    // ignore: avoid_print
    print(
      '[globe-quality] ${event.kind.name} ${event.from.name}->${event.to.name}'
      ' ms=${event.frameMs.toStringAsFixed(1)}',
    );
  }

  void _onError(Object error) {
    if (!mounted) return;
    setState(() => _error = error);
    // ignore: avoid_print
    print('[globe-timing] setup error: $error');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF040811),
      body: _error != null
          ? Center(
              child: Text(
                'error: $_error',
                style: const TextStyle(color: Colors.white),
              ),
            )
          : GlobeSceneEngineView(
              controller: _controller,
              lightingMode: _lighting,
              textureTier: _tier,
              animate: true,
              frozenTime: _frozenTime,
              showClouds: _showClouds,
              showAurora: _showAurora,
              showRings: _showRings,
              showSpace: _showSpace,
              showBloom: _showBloom,
              showVignette: _showVignette,
              showStars: _showStars,
              showMeteors: _showMeteors,
              showBorders: _showBorders,
              showDust: _showDust,
              progressiveReveal: _progressive,
              useCloudMap: _useCloudMap,
              useSpaceMap: _useSpaceMap,
              debugSpaceFirst: _spaceFirst,
              pixelBudget: _pixelBudget,
              dprCap: _dprCap,
              adaptiveQuality: _adaptive,
              dynamicInteractionScale: _interactionScale,
              onQualityEvent: _onQualityEvent,
              onFirstFrame: _onFirstFrame,
              onLayersReady: _onLayersReady,
              onFrame: _onFrame,
              onLoadStage: _onLoadStage,
              onError: _onError,
            ),
    );
  }
}
