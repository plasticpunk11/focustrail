/// 3.4 环境探测的 Web 实现：探测 WebGL2 上下文是否可获得，以及渲染器是否
/// 软件实现（SwiftShader / llvmpipe 等）。任何异常都按正常环境处理，
/// 交给引擎加载失败的既有退化路径兜底，不让探测本身影响产品。
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'globe_env_profile.dart';

@JS('window')
external JSObject get _window;

/// `UNMASKED_RENDERER_WEBGL`（`WEBGL_debug_renderer_info` 扩展）。
const int _kUnmaskedRendererParameter = 0x9246;

/// `GL_RENDERER`（扩展不可用时的兜底参数）。
const int _kRendererParameter = 0x1F01;

GlobeEnvironmentProfile probeGlobeEnvironment() {
  try {
    final JSObject document = _window.getProperty<JSObject>('document'.toJS);
    final JSObject canvas = document.callMethod<JSObject>(
      'createElement'.toJS,
      'canvas'.toJS,
    );
    final JSObject? gl = canvas.callMethod<JSObject?>(
      'getContext'.toJS,
      'webgl2'.toJS,
    );
    if (gl == null) {
      return const GlobeEnvironmentProfile(webgl2: false);
    }
    String renderer = '';
    final JSObject? info = gl.callMethod<JSObject?>(
      'getExtension'.toJS,
      'WEBGL_debug_renderer_info'.toJS,
    );
    if (info != null) {
      final Object? raw = gl
          .callMethod<JSAny?>(
            'getParameter'.toJS,
            _kUnmaskedRendererParameter.toJS,
          )
          ?.dartify();
      if (raw is String) renderer = raw;
    }
    if (renderer.isEmpty) {
      final Object? raw = gl
          .callMethod<JSAny?>('getParameter'.toJS, _kRendererParameter.toJS)
          ?.dartify();
      if (raw is String) renderer = raw;
    }
    return GlobeEnvironmentProfile(
      webgl2: true,
      softwareRenderer: looksLikeSoftwareRenderer(renderer),
      renderer: renderer,
    );
  } catch (_) {
    return const GlobeEnvironmentProfile();
  }
}
