import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'features/explore/globe/globe_view.dart';
import 'features/focus_session/audio/ambient_audio_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // B1a 球体 POC 对拍入口（仅 Web 且显式带 ?globePoc=1，不影响正式 App）
  if (kIsWeb && Uri.base.queryParameters['globePoc'] == '1') {
    final frozen = Uri.base.queryParameters['frozen'] == '1';
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: GlobePocView(frozenTime: frozen ? 0.0 : null),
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
