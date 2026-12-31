/// 非 Web 平台的占位实现：壳层只在 [kExploreGlobeWebViewEnabled] 为 true 时
/// 才挂载 [GlobeWebView]，因此这里只需要可编译的空壳。
library;

import 'package:flutter/widgets.dart';

import 'globe_webview_protocol.dart';

class GlobeWebView extends StatelessWidget {
  const GlobeWebView({
    super.key,
    this.url,
    required this.opacity,
    required this.visible,
    required this.paused,
    required this.interactive,
    required this.autoRotate,
    this.reset,
    this.restorePose,
    required this.onReady,
    required this.onPose,
    required this.onPreload2D,
    required this.onEnter2D,
    required this.onUserInteract,
    required this.onFallback,
  });

  final String? url;
  final double opacity;
  final bool visible;
  final bool paused;
  final bool interactive;
  final bool autoRotate;
  final GlobeWebViewReset? reset;
  final GlobeWebViewRestore? restorePose;
  final VoidCallback onReady;
  final ValueChanged<GlobeWebViewPose> onPose;
  final ValueChanged<GlobeWebViewPose> onPreload2D;
  final ValueChanged<GlobeWebViewPose> onEnter2D;
  final VoidCallback onUserInteract;
  final VoidCallback onFallback;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
