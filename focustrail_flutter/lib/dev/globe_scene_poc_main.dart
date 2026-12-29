import 'package:flutter/material.dart';

import '../features/explore/globe/globe_controller.dart';
import '../features/explore/globe/globe_renderer.dart' show GlobeTextureTier;
import '../features/explore/globe/globe_scene_engine_view.dart';

/// 路线 C（`flutter_scene`）B1 对拍入口：与 `globe_poc_main.dart` 共用同一组
/// 查询参数（lat/lon/dist/sun/sunLat/lighting/clouds/aurora/rings/bloom/space/tier/frozen）。
/// 仅 dev 使用，不进入产品路由。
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
  late final GlobeLightingMode _lighting;
  late final GlobeTextureTier _tier;
  late final bool _showClouds;
  late final bool _showAurora;
  late final bool _showRings;
  late final bool _showBloom;
  late final bool _showSpace;
  late final double? _frozenTime;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _q = Uri.base.queryParameters;
    double numArg(String key, double fallback) =>
        double.tryParse(_q[key] ?? '') ?? fallback;
    bool flagArg(String key, bool fallback) {
      final String? v = _q[key];
      if (v == null) return fallback;
      return v != '0' && v != 'false';
    }

    _lighting = switch (_q['lighting']) {
      'day' => GlobeLightingMode.day,
      'night' => GlobeLightingMode.night,
      _ => GlobeLightingMode.fusion,
    };
    _tier = (_q['tier'] == '4k' || _q['tier'] == 'high')
        ? GlobeTextureTier.high
        : GlobeTextureTier.medium;
    _showClouds = flagArg('clouds', true);
    _showAurora = flagArg('aurora', true);
    _showRings = flagArg('rings', true);
    _showBloom = flagArg('bloom', true);
    _showSpace = flagArg('space', true);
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
  }

  void _onLoaded() {
    if (!mounted) return;
    // ignore: avoid_print
    print('[globe-timing] {"ready":true,"engine":"flutter_scene","tier":"${_tier.name}"}');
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
              onLoaded: _onLoaded,
              onError: _onError,
            ),
    );
  }
}
