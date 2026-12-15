// Web 平台专注页真 3D：用 iframe 复用移动端同一份 assets/webview/focus_map.html（W-3）。
//
// 与 iOS/Android 的 webview_flutter 实现共享同一个 HTML/JS 真源，只是宿主不同：
// - Dart → JS：同源直调 iframe.contentWindow.__focus.apply(msg)（无需 postMessage）；
// - JS → Dart：iframe 内 FocusMap.postMessage 影子到 parent.postMessage，
//   Dart 侧监听 window.message，用 __focustrail3d: 前缀区分 Flutter 自身的 platform channel。
//
// 本实现只在 Web 构建参与条件导出；移动端代码不受影响。3D 不可用时上层
// FocusSessionView 通过 onUnavailable 回退原生 TrailMap(mode: focus)。

import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' hide Route;
import 'package:web/web.dart' as web;

import '../../domain/models/enums.dart';
import '../../domain/models/landmark.dart';
import '../../domain/models/milestone.dart';
import '../../domain/models/route.dart';
import 'focus_extras.dart';
import 'trail_layers.dart';

const String _viewType = 'focustrail-focus-terrain-3d';
const String _msgPrefix = '__focustrail3d:';
const String _htmlAsset = 'assets/webview/focus_map.html';
const String _libertyStyleUrl = 'https://tiles.openfreemap.org/styles/liberty';
const String _darkStyle = 'assets/mapstyles/gomap_dark.json';

bool _registered = false;

/// iframe 内注入的通道影子：把 HTML 既有的 FocusMap.postMessage 转发给父页面。
/// HTML 本体零改动——移动端 parent === window，这段注入在原生 webview 里不存在。
const String _bridgeScript = r'''
(function () {
  if (window.FocusMap && window.FocusMap.postMessage) return;
  window.FocusMap = {
    postMessage: function (s) { window.parent.postMessage('__focustrail3d:' + s, '*'); }
  };
  setTimeout(function () {
    window.__focus && window.__focus.apply && window.dispatchEvent(new Event('focusready'));
  }, 0);
})();
''';

@JS('window')
external web.Window get _window;

class FocusTerrainWebView extends StatefulWidget {
  const FocusTerrainWebView({
    super.key,
    required this.route,
    required this.walkedMeters,
    required this.paused,
    required this.theme,
    required this.quality,
    this.landmarks = const <TrailLandmark>[],
    this.teammates = const <TrailTeammate>[],
    this.onReady,
    this.onUnavailable,
    this.onTap,
  });

  final Route route;
  final double walkedMeters;
  final bool paused;
  final AppThemeMode theme;
  final AnimationQuality quality;
  final List<TrailLandmark> landmarks;
  final List<TrailTeammate> teammates;
  final VoidCallback? onReady;
  final ValueChanged<String>? onUnavailable;
  final VoidCallback? onTap;

  @override
  State<FocusTerrainWebView> createState() => _FocusTerrainWebViewState();
}

class _FocusTerrainWebViewState extends State<FocusTerrainWebView> {
  web.HTMLIFrameElement? _iframe;
  JSFunction? _listener;
  String? _styleJson;
  bool _pageReady = false;
  bool _initSent = false;

  bool get _useLiberty => widget.theme != AppThemeMode.dark;

  @override
  void initState() {
    super.initState();
    if (!_registered) {
      ui_web.platformViewRegistry.registerViewFactory(_viewType, (
        int viewId, {
        Object? params,
      }) {
        final web.HTMLIFrameElement iframe = web.HTMLIFrameElement()
          ..src = ui_web.assetManager.getAssetUrl(_htmlAsset)
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.border = '0'
          ..setAttribute('allow', 'fullscreen');
        void onLoad(web.Event event) {
          _injectBridge(iframe);
        }

        iframe.addEventListener('load', onLoad.toJS);
        return iframe;
      });
      _registered = true;
    }
    _listener = _onDomMessage.toJS;
    _window.addEventListener('message', _listener);
  }

  /// 同源可直写 iframe 的 contentWindow；注入 FocusMap 影子后触发一次 init。
  void _injectBridge(web.HTMLIFrameElement iframe) {
    _iframe = iframe;
    final web.Window? contentWindow = iframe.contentWindow;
    if (contentWindow == null) {
      widget.onUnavailable?.call('iframe contentWindow 为空');
      return;
    }
    contentWindow.callMethod('eval'.toJS, _bridgeScript.toJS);
    _pageReady = true;
    _loadStyleForTheme();
  }

  /// 与 io 实现一致：浅色走 Liberty styleUrl，深色读本地 GoMap 暗色样式。
  Future<void> _loadStyleForTheme() async {
    String? styleJson;
    if (!_useLiberty) {
      try {
        styleJson = await rootBundle.loadString(_darkStyle);
      } catch (error) {
        widget.onUnavailable?.call('切换主题样式失败: $error');
        return;
      }
    }
    if (!mounted) return;
    _styleJson = styleJson;
    _sendInit();
  }

  void _onDomMessage(web.MessageEvent event) {
    final Object? data = event.data.dartify();
    if (data == null) return;
    final String raw = data.toString();
    if (!raw.startsWith(_msgPrefix)) return;
    final String json = raw.substring(_msgPrefix.length);
    try {
      final Object? decoded = jsonDecode(json);
      if (decoded is! Map) return;
      final String? type = decoded['type'] as String?;
      if (type == 'ready') {
        widget.onReady?.call();
      } else if (type == 'error') {
        widget.onUnavailable?.call('${decoded['message'] ?? '未知错误'}');
      } else if (type == 'tap') {
        widget.onTap?.call();
      }
    } catch (_) {
      // 忽略非本通道的调试消息
    }
  }

  @override
  void didUpdateWidget(covariant FocusTerrainWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_initSent) return;
    if (oldWidget.theme != widget.theme) {
      _loadStyleForTheme().then((_) {
        if (!mounted) return;
        _sendRoute();
        _sendProgress();
        _sendTeammates();
      });
    } else if (oldWidget.route.id != widget.route.id) {
      _sendRoute();
      _sendProgress();
      _sendTeammates();
    } else {
      if (oldWidget.walkedMeters != widget.walkedMeters ||
          oldWidget.paused != widget.paused) {
        _sendProgress();
      }
      if (oldWidget.teammates != widget.teammates) {
        _sendTeammates();
      }
    }
    if (oldWidget.quality != widget.quality) {
      _post(<String, Object?>{
        'type': 'quality',
        'low': widget.quality == AnimationQuality.low,
      });
    }
  }

  void _sendInit() {
    if (!_pageReady) return;
    if (!_useLiberty && _styleJson == null) return;
    _initSent = true;
    final Map<String, Object?> message = <String, Object?>{
      'type': 'init',
      'pitch': FocusCamera.webviewPitch,
      'zoom': FocusCamera.zoomForRoute(widget.route),
      'qualityLow': widget.quality == AnimationQuality.low,
    };
    if (_useLiberty) {
      message['styleUrl'] = _libertyStyleUrl;
    } else {
      message['styleJson'] = _styleJson;
    }
    _post(message);
    _sendRoute();
    _sendProgress();
    _sendTeammates();
  }

  void _sendRoute() {
    final List<List<double>> coords = widget.route.coordinates
        .map((LatLngPoint p) => <double>[p.lng, p.lat])
        .toList(growable: false);
    final List<Map<String, Object?>> milestones = <Map<String, Object?>>[
      for (final Milestone m in widget.route.milestones)
        <String, Object?>{'km': m.km, 'name': m.name},
    ];
    final List<Map<String, Object?>> landmarks = <Map<String, Object?>>[
      for (final TrailLandmark lm in widget.landmarks)
        <String, Object?>{
          'lat': lm.lat,
          'lng': lm.lng,
          'name': lm.name,
          'ele': lm.eleM,
          'kind': lm.kind.name,
        },
    ];
    _post(<String, Object?>{
      'type': 'route',
      'coords': coords,
      'totalMeters': widget.route.totalMeters,
      'milestones': milestones,
      'landmarks': landmarks,
    });
  }

  void _sendProgress() {
    _post(<String, Object?>{
      'type': 'progress',
      'walkedMeters': widget.walkedMeters,
      'paused': widget.paused,
    });
  }

  void _sendTeammates() {
    _post(<String, Object?>{
      'type': 'teammates',
      'members': <Map<String, Object?>>[
        for (final TrailTeammate t in widget.teammates)
          <String, Object?>{
            'id': t.memberId,
            'name': t.nickname,
            'avatarId': t.avatarId,
            'runWalkedMeters': t.runWalkedMeters,
            'status': t.status.name,
            'isSelf': t.isSelf,
          },
      ],
    });
  }

  void _post(Map<String, Object?> message) {
    if (!_initSent && message['type'] != 'init') return;
    final web.Window? contentWindow = _iframe?.contentWindow;
    if (contentWindow == null) return;
    final String json = jsonEncode(message);
    contentWindow.callMethod(
      'eval'.toJS,
      'window.__focus && window.__focus.apply($json);'.toJS,
    );
  }

  @override
  void dispose() {
    if (_listener != null) {
      _window.removeEventListener('message', _listener);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      const HtmlElementView(viewType: _viewType);
}
