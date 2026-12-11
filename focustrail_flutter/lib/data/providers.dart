/// 平台无关的 Provider 入口（迁移计划 §4.3）。
///
/// - 移动/桌面（`dart:io`）：真实的 drift 数据库与 repository。
/// - Web：内存态实现，仅用于视觉预览与对拍，**不持久化**（迁移计划附录 A：
///   Web 不列入上架范围）。
///
/// 业务代码只依赖本文件导出的 Provider 名称，不感知底层平台差异。
library;

export 'derived_providers.dart';
export 'providers_web.dart' if (dart.library.io) 'providers_io.dart';
