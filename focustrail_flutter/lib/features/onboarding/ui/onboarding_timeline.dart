import 'package:flutter/widgets.dart';

import 'onboarding_theme.dart';

/// 把「毫秒时间轴」换算成安全的归一化区间。
///
/// 时长按毫秒描述（和原型 CSS 的 `--d` 一致），这里统一收口 clamp，
/// 避免某些语言文案更短/更长时算出 `begin == end` 让 `Interval` 除零。
Interval onbInterval(int startMs, int endMs, int timelineMs) {
  final double total = timelineMs <= 0 ? 1 : timelineMs.toDouble();
  double begin = startMs / total;
  double end = endMs / total;
  if (begin < 0) begin = 0;
  if (begin > 0.98) begin = 0.98;
  if (end <= begin) end = begin + 0.02;
  if (end > 1) end = 1;
  return Interval(begin, end);
}

/// 单页时间轴基类。
///
/// 每屏只有一个 `AnimationController` 驱动全部动效，元素通过 [span] 取
/// 「第几毫秒到第几毫秒」的分段进度；另有一个仅供环境循环（呼吸点、光晕）
/// 的 controller，关闭动态时不启动。页面销毁时两者一起释放。
abstract class OnbPageState<T extends StatefulWidget> extends State<T>
    with TickerProviderStateMixin {
  /// 本页时间轴总长（毫秒），需覆盖本页最后一个动效的结束时间。
  int get timelineMs => 2600;

  /// 是否需要环境循环（旅者呼吸、光晕）。
  bool get wantsAmbient => false;

  late final AnimationController timeline = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: timelineMs),
  );

  late final AnimationController ambient = AnimationController(
    vsync: this,
    duration: OnbMotion.breathe,
  );

  final Map<String, Animation<double>> _parts = <String, Animation<double>>{};
  final List<CurvedAnimation> _curves = <CurvedAnimation>[];
  bool _started = false;
  bool _reduceMotion = false;

  /// 系统「减少动态」是否开启：开启后直接停在终态，不播放任何动效。
  bool get reduceMotion => _reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    _reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_reduceMotion) {
      timeline.value = 1;
      return;
    }
    timeline.forward();
    if (wantsAmbient) {
      ambient.repeat();
    }
  }

  /// 取 `[startMs, endMs]` 区间的进度（0→1）。
  Animation<double> span(
    int startMs,
    int endMs, {
    Curve curve = OnbMotion.settleCurve,
  }) {
    final String key = '$startMs-$endMs-${curve.hashCode}';
    final Animation<double>? cached = _parts[key];
    if (cached != null) {
      return cached;
    }
    final Interval window = onbInterval(startMs, endMs, timelineMs);
    final CurvedAnimation created = CurvedAnimation(
      parent: timeline,
      curve: Interval(window.begin, window.end, curve: curve),
    );
    _curves.add(created);
    _parts[key] = created;
    return created;
  }

  /// 「延迟 [delayMs] 后、持续 [durationMs]」的一次性动效。
  Animation<double> enter(
    int delayMs, {
    int durationMs = 720,
    Curve curve = OnbMotion.settleCurve,
  }) => span(delayMs, delayMs + durationMs, curve: curve);

  @override
  void dispose() {
    for (final CurvedAnimation curve in _curves) {
      curve.dispose();
    }
    _curves.clear();
    _parts.clear();
    timeline.dispose();
    ambient.dispose();
    super.dispose();
  }
}
