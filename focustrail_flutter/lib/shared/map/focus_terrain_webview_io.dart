import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:webview_flutter/webview_flutter.dart';

import '../../domain/models/enums.dart';
import '../../domain/models/landmark.dart';
import '../../domain/models/milestone.dart';
import '../../domain/models/route.dart';
import 'focus_extras.dart';
import 'trail_layers.dart';

/// 专注页 WebView 真 3D 地图（方案 B）——仅 Android/iOS 原生实现。
///
/// 用 `webview_flutter` 承载本地 `assets/webview/focus_map.html`，页面内跑
/// MapLibre GL JS + AWS DEM + `setTerrain` 渲染真地形。地图、轨迹、徒步者、
/// 队友、地标、相机跟随全部在 JS 内完成；Flutter 只通过 [JavaScriptChannel] 以
/// **1Hz** 低频推送里程/暂停/队友/画质，帧级插值在 JS 内做。
///
/// 底图：浅色走 OpenFreeMap Liberty（与外部 3D demo 同步），深色保留本地
/// GoMap 暗色（Liberty 无原生暗色版）。DEM 统一为 AWS terrarium。
///
/// 仅在 Android / iOS 原生运行时使用；Web / 测试 / 初始化失败由上层回退到
/// `TrailMap(mode: focus)` 原生伪 3D（保证「一定有山体」）。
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

  /// 地图首帧就绪。
  final VoidCallback? onReady;

  /// 初始化 / WebGL / DEM 失败：上层应回退原生专注地图。
  final ValueChanged<String>? onUnavailable;

  /// 用户点地图（可用于暂停/继续）。
  final VoidCallback? onTap;

  @override
  State<FocusTerrainWebView> createState() => _FocusTerrainWebViewState();
}

class _FocusTerrainWebViewState extends State<FocusTerrainWebView> {
  late final WebViewController _controller;
  String? _styleJson;
  bool _pageReady = false;
  bool _initSent = false;

  static const String _htmlAsset = 'assets/webview/focus_map.html';

  /// 浅色专注页底图改用 OpenFreeMap Liberty（与外部 3D demo 同步）；
  /// 深色模式保留本地 GoMap 暗色（Liberty 无原生暗色版）。
  static const String _libertyStyleUrl =
      'https://tiles.openfreemap.org/styles/liberty';
  static const String _darkStyle = 'assets/mapstyles/gomap_dark.json';

  bool get _useLiberty => widget.theme != AppThemeMode.dark;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0B0D0F))
      ..addJavaScriptChannel('FocusMap', onMessageReceived: _onJsMessage)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            _pageReady = true;
            _sendInit();
          },
          onWebResourceError: (WebResourceError error) {
            if (error.isForMainFrame ?? true) {
              widget.onUnavailable?.call(error.description);
            }
          },
        ),
      );
    _load();
  }

  Future<void> _load() async {
    try {
      await _loadStyleForTheme();
      await _controller.loadFlutterAsset(_htmlAsset);
    } catch (error) {
      // i18n-ignore: 内部回退原因，仅进调试日志
      widget.onUnavailable?.call('加载 WebView 资源失败: $error');
    }
  }

  /// 浅色走 Liberty（styleUrl，无需本地 json）；深色读本地 GoMap 暗色 json。
  Future<void> _loadStyleForTheme() async {
    _styleJson = _useLiberty ? null : await rootBundle.loadString(_darkStyle);
  }

  @override
  void didUpdateWidget(covariant FocusTerrainWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_initSent) return;
    if (oldWidget.theme != widget.theme) {
      unawaited(_reinitForTheme());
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

  Future<void> _reinitForTheme() async {
    try {
      await _loadStyleForTheme();
    } catch (error) {
      // i18n-ignore: 内部回退原因，仅进调试日志
      widget.onUnavailable?.call('切换主题样式失败: $error');
      return;
    }
    if (!mounted) return;
    _sendInit();
    _sendRoute();
    _sendProgress();
    _sendTeammates();
  }

  void _onJsMessage(JavaScriptMessage message) {
    try {
      final Object? decoded = jsonDecode(message.message);
      if (decoded is Map) {
        final String? type = decoded['type'] as String?;
        if (type == 'ready') {
          widget.onReady?.call();
        } else if (type == 'error') {
          // i18n-ignore: 内部回退原因，仅进调试日志
          widget.onUnavailable?.call('${decoded['message'] ?? '未知错误'}');
        } else if (type == 'tap') {
          widget.onTap?.call();
        }
      }
    } catch (_) {
      // 忽略非 JSON 调试信息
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
    final String json = jsonEncode(message);
    _controller.runJavaScript('window.__focus && window.__focus.apply($json);');
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: _controller);
  }
}
