import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('window')
external JSObject get _window;

JSObject? _api;

void globePocInstall(void Function(Map<String, Object?>) onApply) {
  try {
    final JSObject api = JSObject();
    api.setProperty(
      'apply'.toJS,
      ((JSObject? params) {
        try {
          final Object? raw = params?.dartify();
          if (raw is Map) {
            final Map<String, Object?> values = <String, Object?>{
              for (final MapEntry<Object?, Object?> e in raw.entries)
                e.key.toString(): e.value,
            };
            onApply(values);
          }
        } catch (_) {
          // 观测/走查入口异常不得影响 POC 渲染。
        }
      }).toJS,
    );
    api.setProperty('ready'.toJS, false.toJS);
    api.setProperty('frames'.toJS, 0.toJS);
    _api = api;
    _window.setProperty('__globePoc'.toJS, api);
  } catch (_) {
    // 非 Web 或环境异常时静默。
  }
}

void globePocSetReady(bool ready) {
  try {
    _api?.setProperty('ready'.toJS, ready.toJS);
  } catch (_) {}
}

void globePocSetFrames(int frames) {
  try {
    _api?.setProperty('frames'.toJS, frames.toJS);
  } catch (_) {}
}
