/// 专注页 WebView 真 3D 地图的条件导出：
/// - Android / iOS 原生（`dart.library.io`）→ 真实 `webview_flutter` 实现；
/// - Web / 其它 → 无依赖的桩（Web 端始终走 `TrailMap` 原生地图）。
library;

export 'focus_terrain_webview_stub.dart'
    if (dart.library.io) 'focus_terrain_webview_io.dart';
