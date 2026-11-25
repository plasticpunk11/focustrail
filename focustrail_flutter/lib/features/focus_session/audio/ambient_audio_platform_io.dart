import 'dart:io';

/// `flutter test` 会设置 `FLUTTER_TEST=true`；此时默认不触碰原生音频引擎，
/// 避免测试进程加载 SoLoud 动态库。单元测试可显式注入假后端。
bool get isFlutterTestEnvironment =>
    Platform.environment['FLUTTER_TEST'] == 'true';
