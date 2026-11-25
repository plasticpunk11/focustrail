import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/services/notification_service.dart';
import 'features/focus_session/audio/ambient_audio_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await createNotificationService().initialize();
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
