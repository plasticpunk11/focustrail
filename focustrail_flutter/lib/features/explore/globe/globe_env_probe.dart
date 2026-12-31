/// 3.4：环境探测入口（Web 实现 / 非 Web 空实现按条件导出）。
///
/// 产品壳层在 `ExploreMapShell.initState` 调一次 [probeGlobeEnvironment]，
/// 由 [resolveGlobeEnvFallback] 决定 full / reduced / flat2D。
library;

export 'globe_env_probe_web.dart'
    if (dart.library.io) 'globe_env_probe_stub.dart';
