import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/focus_session/audio/ambient_audio_service.dart';

/// App 组合根启动预热：非 Web 预烘焙 PCM（约数百毫秒后台任务），
/// 保证配置页试听无延迟；Web 预览无音频后端，跳过以免启动卡顿。
void warmUpApp(ProviderContainer container) {
  if (kIsWeb) return;
  unawaited(container.read(ambientAudioProvider).warmUp());
}
