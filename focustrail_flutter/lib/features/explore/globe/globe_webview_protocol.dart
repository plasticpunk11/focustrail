/// 探索页地球 WebView（iframe）预览的消息协议（纯 Dart，便于单测）。
///
/// iframe 侧是 `tools/globe-webview`（参考项目的 3D 地球子集），
/// 通过 `postMessage(JSON 字符串)` 与 Flutter 壳层双向通信。
library;

import 'dart:convert';

/// 消息来源标识，避免误吃页面上其他 postMessage。
const String kExploreGlobeWebViewSource = 'focustrail-globe-webview';

/// 覆盖 iframe 地址（例如指向 `tools/globe-webview` 的 Vite dev server）：
/// `--dart-define=EXPLORE_GLOBE_WEBVIEW_URL=http://127.0.0.1:3110/`。
const String kExploreGlobeWebViewUrlOverride = String.fromEnvironment(
  'EXPLORE_GLOBE_WEBVIEW_URL',
  defaultValue: '',
);

/// 相机位姿：与参考 `ViewPose` / `GlobeTransitionModel` 同口径。
class GlobeWebViewPose {
  const GlobeWebViewPose({
    required this.lat,
    required this.lon,
    required this.zoomMl,
  });

  final double lat;
  final double lon;

  /// MapLibre 512px 基准 zoom（`GlobeTransitionModel.zoomForDistance` 同式）。
  final double zoomMl;
}

/// 回到地球态时要恢复到的位姿（`token` 变化即触发一次恢复）。
class GlobeWebViewRestore {
  const GlobeWebViewRestore({
    required this.lat,
    required this.lon,
    required this.zoomMl,
    required this.token,
  });

  final double lat;
  final double lon;
  final double zoomMl;
  final int token;
}

/// 复位到全球态的目标位姿（`token` 变化即触发一次平滑飞回）。
class GlobeWebViewReset {
  const GlobeWebViewReset({
    required this.lat,
    required this.lon,
    required this.zoomMl,
    required this.token,
  });

  final double lat;
  final double lon;
  final double zoomMl;
  final int token;
}

/// iframe → Flutter 的消息。
sealed class GlobeWebViewMessage {
  const GlobeWebViewMessage();
}

class GlobeWebViewReady extends GlobeWebViewMessage {
  const GlobeWebViewReady();
}

class GlobeWebViewPoseMessage extends GlobeWebViewMessage {
  const GlobeWebViewPoseMessage(this.pose);
  final GlobeWebViewPose pose;
}

class GlobeWebViewPreload2DMessage extends GlobeWebViewMessage {
  const GlobeWebViewPreload2DMessage(this.pose);
  final GlobeWebViewPose pose;
}

class GlobeWebViewEnter2DMessage extends GlobeWebViewMessage {
  const GlobeWebViewEnter2DMessage(this.pose);
  final GlobeWebViewPose pose;
}

class GlobeWebViewUserInteractMessage extends GlobeWebViewMessage {
  const GlobeWebViewUserInteractMessage();
}

class GlobeWebViewErrorMessage extends GlobeWebViewMessage {
  const GlobeWebViewErrorMessage(this.message);
  final String message;
}

double? _finiteNumber(Object? value) =>
    value is num && value.isFinite ? value.toDouble() : null;

GlobeWebViewPose? _parsePose(Map<String, Object?> map) {
  final double? lat = _finiteNumber(map['lat']);
  final double? lon = _finiteNumber(map['lon']);
  final double? zoomMl = _finiteNumber(map['zoomMl']);
  if (lat == null || lon == null || zoomMl == null) return null;
  return GlobeWebViewPose(lat: lat, lon: lon, zoomMl: zoomMl);
}

/// 解析 iframe 发来的消息（接受 JSON 字符串或已解码的 Map）；无法识别时返回 null。
GlobeWebViewMessage? decodeGlobeWebViewMessage(Object? raw) {
  Object? decoded = raw;
  if (decoded is String) {
    try {
      decoded = jsonDecode(decoded);
    } catch (_) {
      return null;
    }
  }
  if (decoded is! Map) return null;
  final Map<String, Object?> map = <String, Object?>{
    for (final MapEntry<Object?, Object?> entry in decoded.entries)
      if (entry.key is String) entry.key! as String: entry.value,
  };
  if (map['source'] != kExploreGlobeWebViewSource) return null;
  switch (map['type']) {
    case 'ready':
      return const GlobeWebViewReady();
    case 'pose':
      final GlobeWebViewPose? pose = _parsePose(map);
      return pose == null ? null : GlobeWebViewPoseMessage(pose);
    case 'preload2d':
      final GlobeWebViewPose? pose = _parsePose(map);
      return pose == null ? null : GlobeWebViewPreload2DMessage(pose);
    case 'enter2d':
      final GlobeWebViewPose? pose = _parsePose(map);
      return pose == null ? null : GlobeWebViewEnter2DMessage(pose);
    case 'userInteract':
      return const GlobeWebViewUserInteractMessage();
    case 'error':
      final Object? message = map['message'];
      return GlobeWebViewErrorMessage(message is String ? message : 'error');
    default:
      return null;
  }
}

/// Flutter → iframe 的命令编码。
String encodeGlobeWebViewCommand(
  String type, [
  Map<String, Object?> fields = const <String, Object?>{},
]) => jsonEncode(<String, Object?>{
  'source': kExploreGlobeWebViewSource,
  'type': type,
  ...fields,
});

String pauseGlobeWebViewCommand({required bool paused}) =>
    encodeGlobeWebViewCommand('pause', <String, Object?>{'paused': paused});

String setGlobeWebViewAutoRotateCommand({required bool value}) =>
    encodeGlobeWebViewCommand('autoRotate', <String, Object?>{'value': value});

String resetGlobeWebViewCommand({
  required double lat,
  required double lon,
  required double zoomMl,
}) => encodeGlobeWebViewCommand('reset', <String, Object?>{
  'lat': lat,
  'lon': lon,
  'zoomMl': zoomMl,
});

String restoreGlobeWebViewCommand({
  required double lat,
  required double lon,
  required double zoomMl,
}) => encodeGlobeWebViewCommand('restore', <String, Object?>{
  'lat': lat,
  'lon': lon,
  'zoomMl': zoomMl,
});
