import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// B0 性能基线：用 Timeline 事件包住各层 paint，便于在 DevTools / tracing 中
/// 查看每层耗时占比。未开启 tracing 时为空操作。
///
/// 1.2：`developer.Timeline.startSync/finishSync` 只在 debug 构建或显式
/// `--dart-define=GLOBE_TIMELINE=true` 时调用；release/profile 直接短路，
/// 避免每帧两次未订阅的 timeline 事件进入热路径（P12）。
const bool _kGlobeTimelineEnabled =
    kDebugMode || bool.fromEnvironment('GLOBE_TIMELINE');

void globeTimelineStart(String name) {
  if (GlobeTimingProbe.enabled) {
    _names.add(name);
    _watches.add(Stopwatch()..start());
  }
  if (_kGlobeTimelineEnabled) developer.Timeline.startSync(name);
}

void globeTimelineFinish() {
  if (_kGlobeTimelineEnabled) developer.Timeline.finishSync();
  if (GlobeTimingProbe.enabled && _watches.isNotEmpty) {
    final Stopwatch watch = _watches.removeLast();
    final String name = _names.removeLast();
    GlobeTimingProbe.record(name, watch.elapsedMicroseconds);
  }
}

final List<String> _names = <String>[];
final List<Stopwatch> _watches = <Stopwatch>[];

/// 轻量每层耗时探针：POC `?timing=1` 开启，每 120 帧通过 `debugPrint`
/// 输出一次 JSON 汇总（Web 控制台可被 puppeteer 采集）。
class GlobeTimingProbe {
  static bool enabled = false;
  static final Map<String, int> _totalUs = <String, int>{};
  static final Map<String, int> _counts = <String, int>{};
  static int _frames = 0;

  static void record(String name, int elapsedUs) {
    _totalUs[name] = (_totalUs[name] ?? 0) + elapsedUs;
    _counts[name] = (_counts[name] ?? 0) + 1;
  }

  static void frame() {
    if (!enabled) return;
    _frames++;
    if (_frames % 120 != 0) return;
    final Map<String, Object> layers = <String, Object>{};
    for (final String name in _totalUs.keys) {
      final int count = _counts[name] ?? 1;
      layers[name] = <String, Object>{
        'avgUs': _totalUs[name]! / count,
        'count': count,
      };
    }
    debugPrint(
      '[globe-timing] ${jsonEncode(<String, Object>{'frames': _frames, 'layers': layers})}',
    );
  }
}

/// B0 帧时间探针：采集 Flutter `FrameTiming`（build/raster/total），每 120 帧
/// 输出一次 JSON 汇总。Web 用 `?benchmark=1`，桌面用 `--dart-define=GLOBE_BENCHMARK=true`。
class GlobeFrameBenchmark {
  static bool enabled = false;
  static final List<FrameTiming> _timings = <FrameTiming>[];
  static int _frames = 0;

  static void install() {
    if (!enabled) return;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  static void _onTimings(List<FrameTiming> timings) {
    _timings.addAll(timings);
    _frames += timings.length;
    if (_frames < 120) return;
    final List<double> build =
        _timings
            .map((FrameTiming t) => t.buildDuration.inMicroseconds / 1000.0)
            .toList()
          ..sort();
    final List<double> raster =
        _timings
            .map((FrameTiming t) => t.rasterDuration.inMicroseconds / 1000.0)
            .toList()
          ..sort();
    final List<double> total =
        _timings
            .map((FrameTiming t) => t.totalSpan.inMicroseconds / 1000.0)
            .toList()
          ..sort();
    double avg(List<double> v) =>
        v.isEmpty ? 0 : v.reduce((double a, double b) => a + b) / v.length;
    double pct(List<double> v, double p) =>
        v.isEmpty ? 0 : v[((v.length - 1) * p).round()];
    debugPrint(
      '[globe-frame-timing] ${jsonEncode(<String, Object>{'frames': _frames, 'buildAvgMs': avg(build), 'buildP95Ms': pct(build, 0.95), 'rasterAvgMs': avg(raster), 'rasterP95Ms': pct(raster, 0.95), 'totalAvgMs': avg(total), 'totalP95Ms': pct(total, 0.95)})}',
    );
    _timings.clear();
    _frames = 0;
  }
}
