/// A7 QA probe 的 Web 实现：把快照写到 `window.__a7`。
///
/// 只在 `--dart-define=A7_PROBE=true` 的构建里生效；任何异常都吞掉，
/// 不允许观测代码影响产品路径。
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('window')
external JSObject get _window;

const bool kA7ProbeEnabled = bool.fromEnvironment('A7_PROBE');

void a7ProbePublish(Map<String, Object?> snapshot) {
  if (!kA7ProbeEnabled) return;
  try {
    _window.setProperty('__a7'.toJS, snapshot.jsify());
  } catch (_) {
    // 观测失败不得影响产品。
  }
}

void a7ProbeEvent(Map<String, Object?> snapshot, String name) {
  if (!kA7ProbeEnabled) return;
  final Map<String, Object?> withEvent = Map<String, Object?>.of(snapshot)
    ..['event'] = name;
  a7ProbePublish(withEvent);
}

/// 交接窗口的应用内逐帧时间线（覆盖写，只保留最近一次）。
void a7ProbeTimeline(List<Map<String, Object?>> timeline) {
  if (!kA7ProbeEnabled) return;
  try {
    _window.setProperty('__a7Timeline'.toJS, timeline.jsify());
  } catch (_) {
    // 观测失败不得影响产品。
  }
}
