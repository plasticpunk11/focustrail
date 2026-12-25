/// A7 QA probe（交接文档 §6.1）：把探索页状态机读数暴露给 Web 走查脚本。
///
/// 门控：`flutter build web --dart-define=A7_PROBE=true`；未开启时全部调用是
/// 空实现，不产生 JS 对象、不参与发布包的任何产品逻辑。
///
/// 读数写入 `window.__a7`（快照）与快照内 `events`（最近 40 条状态事件）。
/// 走查脚本只从 probe 取「阶段 / 交接时刻 / onLoaded 毫秒 / 帧间隔」，
/// 像素截图只负责「看起来对不对」，不再用亮度阈值反推状态。
library;

export 'a7_probe_web.dart' if (dart.library.io) 'a7_probe_stub.dart';
