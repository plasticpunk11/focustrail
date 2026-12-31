/// 探索页地球 WebView 预览开关（仅开发期 Flutter Web）。
///
/// 生产/移动端仍走 Flutter 原生地球（`GlobeSceneEngineView`）；
/// `kDebugMode` + `kIsWeb` 同时成立时，壳层改用 iframe 嵌入参考地球
/// （`tools/globe-webview` → `focustrail_flutter/web/globe_webview/`），
/// 方便在 Web 预览里对照真实观感。`--dart-define=EXPLORE_GLOBE_WEBVIEW=false`
/// 可关闭，回到原生地球。
library;

import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;

export 'globe_webview_protocol.dart';
export 'globe_webview_web.dart' if (dart.library.io) 'globe_webview_stub.dart';

const bool kExploreGlobeWebViewSwitch = bool.fromEnvironment(
  'EXPLORE_GLOBE_WEBVIEW',
  defaultValue: true,
);

/// 仅 Flutter Web 的 debug 构建启用；release/profile/移动端/测试恒为 false。
bool get kExploreGlobeWebViewEnabled =>
    kIsWeb && kDebugMode && kExploreGlobeWebViewSwitch;
