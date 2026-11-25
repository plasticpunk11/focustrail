/// 地图运行时可用性探测（条件导出，避免 `dart:io` 进入 Web 构建）。
///
/// - Android / iOS：允许挂载 `MapLibreMap`；
/// - Web：允许（仅作预览与对拍，迁移计划附录 A）；
/// - 桌面 / 单元测试：不挂载平台视图，改用离线示意图层。
library;

export 'map_runtime_web.dart' if (dart.library.io) 'map_runtime_io.dart';
