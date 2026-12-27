/// 平台无关的 Provider 入口（迁移计划 §4.3）。
///
/// 业务代码只依赖本文件导出的 Provider 名称，不感知底层平台差异。
library;

export 'derived_providers.dart';
export 'providers_platform.dart';
export 'roam_journal_request.dart';
