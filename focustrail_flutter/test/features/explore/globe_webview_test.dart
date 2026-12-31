import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_webview.dart';

void main() {
  group('WebView 消息解析', () {
    test('ready 与 userInteract', () {
      expect(
        decodeGlobeWebViewMessage(
          jsonEncode(<String, Object?>{
            'source': kExploreGlobeWebViewSource,
            'type': 'ready',
          }),
        ),
        isA<GlobeWebViewReady>(),
      );
      expect(
        decodeGlobeWebViewMessage(<String, Object?>{
          'source': kExploreGlobeWebViewSource,
          'type': 'userInteract',
        }),
        isA<GlobeWebViewUserInteractMessage>(),
      );
    });

    test('pose / preload2d / enter2d 携带经纬度与 zoom', () {
      final GlobeWebViewMessage? pose = decodeGlobeWebViewMessage(
        jsonEncode(<String, Object?>{
          'source': kExploreGlobeWebViewSource,
          'type': 'pose',
          'lat': 26.5,
          'lon': 74.25,
          'zoomMl': 3.5,
        }),
      );
      expect(pose, isA<GlobeWebViewPoseMessage>());
      final GlobeWebViewPose p = (pose! as GlobeWebViewPoseMessage).pose;
      expect(p.lat, 26.5);
      expect(p.lon, 74.25);
      expect(p.zoomMl, 3.5);

      final GlobeWebViewMessage? preload = decodeGlobeWebViewMessage(
        jsonEncode(<String, Object?>{
          'source': kExploreGlobeWebViewSource,
          'type': 'preload2d',
          'lat': 35.36,
          'lon': 138.73,
          'zoomMl': 5.2,
        }),
      );
      expect(preload, isA<GlobeWebViewPreload2DMessage>());
      expect(
        (preload! as GlobeWebViewPreload2DMessage).pose.lon,
        closeTo(138.73, 1e-9),
      );

      final GlobeWebViewMessage? enter = decodeGlobeWebViewMessage(
        jsonEncode(<String, Object?>{
          'source': kExploreGlobeWebViewSource,
          'type': 'enter2d',
          'lat': 35.36,
          'lon': 138.73,
          'zoomMl': 7.6,
        }),
      );
      expect(enter, isA<GlobeWebViewEnter2DMessage>());
      expect(
        (enter! as GlobeWebViewEnter2DMessage).pose.zoomMl,
        closeTo(7.6, 1e-9),
      );
    });

    test('error 消息保留文本', () {
      final GlobeWebViewMessage? message =
          decodeGlobeWebViewMessage(<String, Object?>{
            'source': kExploreGlobeWebViewSource,
            'type': 'error',
            'message': 'webgl unavailable',
          });
      expect(message, isA<GlobeWebViewErrorMessage>());
      expect(
        (message! as GlobeWebViewErrorMessage).message,
        'webgl unavailable',
      );
    });

    test('忽略其他来源、非法 JSON 与缺失字段', () {
      expect(
        decodeGlobeWebViewMessage(
          jsonEncode(<String, Object?>{'source': 'other-app', 'type': 'ready'}),
        ),
        isNull,
      );
      expect(decodeGlobeWebViewMessage('not-json'), isNull);
      expect(decodeGlobeWebViewMessage(null), isNull);
      expect(
        decodeGlobeWebViewMessage(<String, Object?>{
          'source': kExploreGlobeWebViewSource,
          'type': 'pose',
          'lat': 26,
        }),
        isNull,
      );
    });
  });

  group('WebView 命令编码', () {
    test('pause / autoRotate / reset / restore 可被 iframe 解析', () {
      Map<String, Object?> decode(String raw) =>
          jsonDecode(raw) as Map<String, Object?>;

      expect(decode(pauseGlobeWebViewCommand(paused: true)), <String, Object?>{
        'source': kExploreGlobeWebViewSource,
        'type': 'pause',
        'paused': true,
      });
      expect(
        decode(setGlobeWebViewAutoRotateCommand(value: false)),
        <String, Object?>{
          'source': kExploreGlobeWebViewSource,
          'type': 'autoRotate',
          'value': false,
        },
      );
      expect(
        decode(resetGlobeWebViewCommand(lat: 26, lon: 74, zoomMl: 2.2)),
        <String, Object?>{
          'source': kExploreGlobeWebViewSource,
          'type': 'reset',
          'lat': 26,
          'lon': 74,
          'zoomMl': 2.2,
        },
      );
      expect(
        decode(
          restoreGlobeWebViewCommand(lat: 35.36, lon: 138.73, zoomMl: 6.5),
        ),
        <String, Object?>{
          'source': kExploreGlobeWebViewSource,
          'type': 'restore',
          'lat': 35.36,
          'lon': 138.73,
          'zoomMl': 6.5,
        },
      );
    });
  });

  group('开关与占位', () {
    test('VM/测试环境不启用 WebView（只在 debug web 启用）', () {
      expect(kExploreGlobeWebViewEnabled, isFalse);
    });

    test('非 Web 占位组件可编译为空壳', () {
      expect(
        const GlobeWebView(
          opacity: 1,
          visible: true,
          paused: false,
          interactive: true,
          autoRotate: true,
          onReady: _noop,
          onPose: _noopPose,
          onPreload2D: _noopPose,
          onEnter2D: _noopPose,
          onUserInteract: _noop,
          onFallback: _noop,
        ),
        isA<Widget>(),
      );
    });
  });
}

void _noop() {}

void _noopPose(GlobeWebViewPose pose) {}
