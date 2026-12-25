import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'features/explore/globe/cinematic_tokens.dart';
import 'features/explore/globe/globe_controller.dart';
import 'features/explore/globe/globe_renderer.dart';
import 'features/explore/globe/globe_view.dart';
import 'features/focus_session/audio/ambient_audio_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // B1a 球体 POC 对拍入口（仅 Web 且显式带 ?globePoc=1，不影响正式 App）
  // 测试视角参数：lat/lon/dist/sun/sunLat/lighting=day,fusion,night/clouds/aurora/rings/borders/labels
  if (kIsWeb && Uri.base.queryParameters['globePoc'] == '1') {
    final Map<String, String> q = Uri.base.queryParameters;
    double numArg(String key, double fallback) =>
        double.tryParse(q[key] ?? '') ?? fallback;
    bool flagArg(String key) => q[key] != '0' && q[key] != 'false';
    final GlobeLightingMode lighting = switch (q['lighting']) {
      'day' => GlobeLightingMode.day,
      'night' => GlobeLightingMode.night,
      _ => GlobeLightingMode.fusion,
    };
    final GlobeTextureTier? tier = switch (q['tier']) {
      'high' || '4k' => GlobeTextureTier.high,
      'mid' || '2k' => GlobeTextureTier.medium,
      'low' || '1k' => GlobeTextureTier.low,
      _ => null,
    };
    final GlobeCamera camera = GlobeCamera(
      lat: numArg('lat', CinematicGlobeTokens.cameraLat),
      lon: numArg('lon', CinematicGlobeTokens.cameraLon),
      distance: numArg('dist', CinematicGlobeTokens.cameraDistance),
      sunLat: numArg('sunLat', CinematicGlobeTokens.sunLat),
      sunAngle: numArg('sun', CinematicGlobeTokens.sunAngle),
    );
    final bool frozen = q['frozen'] == '1';
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: GlobePocView(
          frozenTime: frozen ? 0.0 : null,
          camera: camera,
          lightingMode: lighting,
          showClouds: flagArg('clouds'),
          showBorders: flagArg('borders'),
          showLabels: flagArg('labels'),
          showAurora: flagArg('aurora'),
          showRings: flagArg('rings'),
          showBloom: flagArg('bloom'),
          textureTier: tier,
        ),
      ),
    );
    return;
  }
  final ProviderContainer container = ProviderContainer();
  // 空闲时预烘焙 PCM（约数百毫秒后台任务），保证配置页试听无延迟。
  // Web 预览不参与上架，且无音频后端，跳过以免启动卡顿。
  if (!kIsWeb) {
    unawaited(container.read(ambientAudioProvider).warmUp());
  }
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const FocusTrailApp(),
    ),
  );
}
