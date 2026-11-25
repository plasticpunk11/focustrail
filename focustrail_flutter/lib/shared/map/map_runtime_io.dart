import 'dart:io';

/// 非 Web 平台的地图运行时判定。
///
/// `flutter test` 会注入 `FLUTTER_TEST=true`；Widget 测试无法渲染平台视图，
/// 因此直接走离线示意图层，保证测试可确定性运行。
bool get mapRuntimeSupported {
  if (Platform.environment['FLUTTER_TEST'] == 'true') {
    return false;
  }
  return Platform.isAndroid || Platform.isIOS;
}
