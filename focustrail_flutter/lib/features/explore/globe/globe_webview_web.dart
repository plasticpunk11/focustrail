/// Flutter Web 开发预览实现：用 iframe 承载参考地球（`tools/globe-webview`）。
///
/// 仅在 `kIsWeb && kDebugMode` 时由壳层挂载；非 Web 走 `globe_webview_stub.dart`。
/// iframe 与壳层通过 [GlobeWebViewProtocol] 的 JSON postMessage 通信，
/// 相机位姿回传给 `GlobeController`，让 Flutter 的标签/Pin/2D 交接保持同步。
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';

import 'globe_webview_protocol.dart';

@JS('window')
external JSObject get _window;

@JS('document')
external JSObject get _document;

const String _viewType = 'focustrail-globe-webview-preview';
const Duration _readyTimeout = Duration(seconds: 10);

bool _factoryRegistered = false;
final Map<int, JSObject> _iframes = <int, JSObject>{};

String _resolveUrl(String? override) {
  final String configured = (override ?? '').trim();
  if (configured.isNotEmpty) return configured;
  if (kExploreGlobeWebViewUrlOverride.trim().isNotEmpty) {
    return kExploreGlobeWebViewUrlOverride.trim();
  }
  return Uri.base.resolve('globe_webview/index.html').toString();
}

void _ensureViewFactory() {
  if (_factoryRegistered) return;
  _factoryRegistered = true;
  ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
    final JSObject iframe = _document.callMethod<JSObject>(
      'createElement'.toJS,
      'iframe'.toJS,
    );
    iframe.setProperty('title'.toJS, 'Explore globe preview'.toJS);
    final JSObject style = iframe.getProperty<JSObject>('style'.toJS);
    style.setProperty('border'.toJS, '0'.toJS);
    style.setProperty('width'.toJS, '100%'.toJS);
    style.setProperty('height'.toJS, '100%'.toJS);
    style.setProperty('display'.toJS, 'block'.toJS);
    style.setProperty('background-color'.toJS, '#040811'.toJS);
    style.setProperty('visibility'.toJS, 'hidden'.toJS);
    style.setProperty('opacity'.toJS, '0'.toJS);
    style.setProperty('pointer-events'.toJS, 'none'.toJS);
    _iframes[viewId] = iframe;
    return iframe;
  });
}

/// 开发期 Web 预览：参考地球 iframe（仅在 Flutter Web debug 构建中可用）。
class GlobeWebView extends StatefulWidget {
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

  /// 自定义 iframe 地址（默认 `globe_webview/index.html`，与 Flutter Web 同源）。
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
  State<GlobeWebView> createState() => _GlobeWebViewState();
}

class _GlobeWebViewState extends State<GlobeWebView> {
  JSObject? _iframe;
  JSFunction? _messageListener;
  int? _viewId;
  bool _ready = false;
  bool _fallbackNotified = false;
  int? _sentRestoreToken;
  int? _sentResetToken;
  Timer? _fallbackTimer;

  @override
  void initState() {
    super.initState();
    _ensureViewFactory();
    _messageListener = _handleJsMessage.toJS;
    try {
      _window.callMethod<JSAny?>(
        'addEventListener'.toJS,
        'message'.toJS,
        _messageListener!,
      );
    } catch (_) {
      // 监听失败时走超时回退原生地球。
    }
    _fallbackTimer = Timer(_readyTimeout, _handleReadyTimeout);
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    final JSFunction? listener = _messageListener;
    if (listener != null) {
      try {
        _window.callMethod<JSAny?>(
          'removeEventListener'.toJS,
          'message'.toJS,
          listener,
        );
      } catch (_) {}
    }
    final int? viewId = _viewId;
    if (viewId != null) _iframes.remove(viewId);
    super.dispose();
  }

  void _handleJsMessage(JSObject event) {
    if (!mounted) return;
    try {
      final JSAny? data = event.getProperty<JSAny?>('data'.toJS);
      final GlobeWebViewMessage? message = decodeGlobeWebViewMessage(
        data?.dartify(),
      );
      if (message == null) return;
      switch (message) {
        case GlobeWebViewReady():
          _handleReady();
        case GlobeWebViewPoseMessage(:final GlobeWebViewPose pose):
          widget.onPose(pose);
        case GlobeWebViewPreload2DMessage(:final GlobeWebViewPose pose):
          widget.onPreload2D(pose);
        case GlobeWebViewEnter2DMessage(:final GlobeWebViewPose pose):
          widget.onEnter2D(pose);
        case GlobeWebViewUserInteractMessage():
          widget.onUserInteract();
        case GlobeWebViewErrorMessage():
          _notifyFallback();
      }
    } catch (_) {
      // 非法消息不得影响预览壳层。
    }
  }

  void _handleReady() {
    if (!mounted || _ready) return;
    _ready = true;
    _fallbackTimer?.cancel();
    _post(pauseGlobeWebViewCommand(paused: widget.paused));
    _post(setGlobeWebViewAutoRotateCommand(value: widget.autoRotate));
    _syncReset();
    _syncRestore();
    widget.onReady();
  }

  void _handleReadyTimeout() {
    if (!mounted || _ready) return;
    _notifyFallback();
  }

  void _notifyFallback() {
    if (!mounted || _ready || _fallbackNotified) return;
    _fallbackNotified = true;
    _fallbackTimer?.cancel();
    widget.onFallback();
  }

  void _syncRestore() {
    final GlobeWebViewRestore? restore = widget.restorePose;
    if (restore == null || restore.token == _sentRestoreToken) return;
    _sentRestoreToken = restore.token;
    _post(
      restoreGlobeWebViewCommand(
        lat: restore.lat,
        lon: restore.lon,
        zoomMl: restore.zoomMl,
      ),
    );
  }

  void _syncReset() {
    final GlobeWebViewReset? reset = widget.reset;
    if (reset == null || reset.token == _sentResetToken) return;
    _sentResetToken = reset.token;
    _post(
      resetGlobeWebViewCommand(
        lat: reset.lat,
        lon: reset.lon,
        zoomMl: reset.zoomMl,
      ),
    );
  }

  void _post(String command) {
    try {
      final JSObject? contentWindow = _iframe?.getProperty<JSObject?>(
        'contentWindow'.toJS,
      );
      contentWindow?.callMethod<JSAny?>(
        'postMessage'.toJS,
        command.toJS,
        '*'.toJS,
      );
    } catch (_) {
      // iframe 尚未挂载/已销毁时忽略。
    }
  }

  void _handleViewCreated(int viewId) {
    _viewId = viewId;
    _iframe = _iframes[viewId];
    final JSObject? iframe = _iframe;
    if (iframe == null) return;
    try {
      iframe.setProperty('src'.toJS, _resolveUrl(widget.url).toJS);
    } catch (_) {}
    _applyStyle();
  }

  void _applyStyle() {
    final JSObject? iframe = _iframe;
    if (iframe == null) return;
    try {
      final JSObject style = iframe.getProperty<JSObject>('style'.toJS);
      final bool visible = widget.visible && widget.opacity > 0.001;
      final double opacity = visible ? widget.opacity.clamp(0.0, 1.0) : 0.0;
      style.setProperty(
        'visibility'.toJS,
        (visible ? 'visible' : 'hidden').toJS,
      );
      style.setProperty('opacity'.toJS, opacity.toStringAsFixed(3).toJS);
      style.setProperty(
        'pointer-events'.toJS,
        (visible && widget.interactive ? 'auto' : 'none').toJS,
      );
    } catch (_) {}
  }

  @override
  void didUpdateWidget(GlobeWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      final JSObject? iframe = _iframe;
      if (iframe != null) {
        try {
          iframe.setProperty('src'.toJS, _resolveUrl(widget.url).toJS);
        } catch (_) {}
      }
    }
    _applyStyle();
    if (!_ready) return;
    if (oldWidget.paused != widget.paused) {
      _post(pauseGlobeWebViewCommand(paused: widget.paused));
    }
    if (oldWidget.autoRotate != widget.autoRotate) {
      _post(setGlobeWebViewAutoRotateCommand(value: widget.autoRotate));
    }
    _syncReset();
    _syncRestore();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(
      key: const ValueKey<String>('explore-globe-webview'),
      viewType: _viewType,
      onPlatformViewCreated: _handleViewCreated,
    );
  }
}
