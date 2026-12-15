/// 专注页 WebView 真 3D 地图的条件导出：
/// - Android / iOS 原生（`dart.library.io`）→ `webview_flutter` 实现；
/// - Web（`dart.library.js_interop`）→ iframe 复用同一份 focus_map.html（W-3）；
/// - 其余 → 无依赖的桩。
///
/// 三端共用 assets/webview/focus_map.html 作为 3D 单一真源。
library;

export 'focus_terrain_webview_stub.dart'
    if (dart.library.js_interop) 'focus_terrain_webview_web.dart'
    if (dart.library.io) 'focus_terrain_webview_io.dart';
