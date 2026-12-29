import 'package:flutter/material.dart';

import '../features/explore/globe/globe_controller.dart';
import '../features/explore/globe/globe_poc_bridge.dart';
import '../features/explore/globe/globe_renderer.dart' show GlobeTextureTier;
import '../features/explore/globe/globe_scene_engine_view.dart';

/// 路线 C（`flutter_scene`）POC 对拍入口：与 `globe_poc_main.dart` 共用同一组
/// 查询参数（lat/lon/dist/sun/sunLat/lighting/clouds/aurora/rings/bloom/space/
/// stars/meteors/borders/dust/tier/frozen/time）。
///
/// B3 起额外暴露 `window.__globePoc.apply({...})`（仅 dev 入口），相机/太阳/
/// 时间/图层切换不 reload 页面；首帧后输出 `[globe-timing] first-frame`。
void main() {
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

  void _onLoaded() {
    if (!mounted) return;
    // ignore: avoid_print
    print(
      '[globe-timing] {"ready":true,"engine":"flutter_scene","tier":"${_tier.name}"}',
    );
  }

  void _onFirstFrame() {
    if (!mounted) return;
    globePocSetReady(true);
    // ignore: avoid_print
    print(
      '[globe-timing] {"event":"first-frame","engine":"flutter_scene","ms":${_stopwatch.elapsedMilliseconds}}',
    );
  }

  void _onFrame(int frames) {
    globePocSetFrames(frames);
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
              onLoaded: _onLoaded,
              onFirstFrame: _onFirstFrame,
              onFrame: _onFrame,
              onError: _onError,
            ),
    );
  }
}
