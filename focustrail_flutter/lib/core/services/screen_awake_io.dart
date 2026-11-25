import 'dart:io';

import 'package:wakelock_plus/wakelock_plus.dart';

/// 专注时屏幕常亮（仅 Android / iOS 实际调用）。
abstract final class ScreenAwake {
  static bool get _supported => Platform.isAndroid || Platform.isIOS;

  static Future<void> enable() async {
    if (!_supported) return;
    try {
      await WakelockPlus.enable().timeout(const Duration(milliseconds: 300));
    } on Object {
      // 插件实现缺失时忽略。
    }
  }

  static Future<void> disable() async {
    if (!_supported) return;
    try {
      await WakelockPlus.disable().timeout(const Duration(milliseconds: 300));
    } on Object {
      // 插件实现缺失时忽略。
    }
  }
}
