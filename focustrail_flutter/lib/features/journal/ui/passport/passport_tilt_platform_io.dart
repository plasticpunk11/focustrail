import 'dart:io';

/// `flutter test` 会注入 `FLUTTER_TEST=true`；此时不订阅原生传感器流，
/// 避免测试进程触发未注册的 EventChannel 异常。单测可显式注入假数据源。
bool get isFlutterTestEnvironment =>
    Platform.environment['FLUTTER_TEST'] == 'true';
