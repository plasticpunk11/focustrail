import 'package:flutter/foundation.dart';

/// 3.3 自适应质量开关：默认开；`--dart-define=EXPLORE_GLOBE_ADAPTIVE_QUALITY=false`
/// 回退到固定质量（与 Phase 2 行为一致）。
const bool kExploreGlobeAdaptiveQuality = bool.fromEnvironment(
  'EXPLORE_GLOBE_ADAPTIVE_QUALITY',
  defaultValue: true,
);

/// 3.3：自适应降 renderScale 档的比例（与 3.2 交互期比例同值，但属独立档位）。
const double kGlobeAdaptiveRenderScale = 0.75;

/// 3.3 质量档位：按固定顺序逐级降级（`full → noFxaa → scaled → reducedLayers
/// → lowTier`），恢复按逆序逐级回升；纹理档 `lowTier` 由壳层重建引擎，
/// 是本次会话的最后一档（不回自动回升，避免重建抖动）。
enum GlobeQualityStage {
  /// 全质量：默认抗锯齿（`AntiAliasingMode.auto`）、renderScale 1、全部层可见。
  full,

  /// 关闭抗锯齿（`AntiAliasingMode.none`）。
  noFxaa,

  /// 内部渲染比例乘 [kGlobeAdaptiveRenderScale]。
  scaled,

  /// 隐藏非核心层（极光/行星带/尘粒/星场/流星/国界）。
  reducedLayers,

  /// 纹理档降到 low（壳层重建引擎；到达本档后不再自动回升）。
  lowTier,
}

/// 3.3：质量事件类型。
enum GlobeQualityEventKind {
  /// 降一级。
  degrade,

  /// 升一级（恢复）。
  upgrade,

  /// 已在最低档仍持续低帧率：请求壳层退化 2D（3.4 极低帧率兜底）。
  fallback,
}

/// 3.3：一次质量档变化事件（记录降级/恢复，便于排查）。
@immutable
class GlobeQualityEvent {
  const GlobeQualityEvent({
    required this.at,
    required this.kind,
    required this.from,
    required this.to,
    required this.frameMs,
  });

  /// 事件时刻（与 [GlobeAdaptiveQuality.recordFrame] 的 `now` 同基准）。
  final Duration at;
  final GlobeQualityEventKind kind;
  final GlobeQualityStage from;
  final GlobeQualityStage to;

  /// 触发窗口内的平均帧时间（ms）。
  final double frameMs;

  @override
  String toString() =>
      'GlobeQualityEvent(${kind.name}: ${from.name}->${to.name}, '
      '${frameMs.toStringAsFixed(1)} ms @${at.inMilliseconds} ms)';
}

/// 3.3 自适应质量控制器（纯输入：每帧时长 + 单调时钟，无内部定时器，便于 L0 测试）。
///
/// - **降级判据**：最近 [window] 内样本数 ≥ [minSamples]，且「慢帧」（> [slowFrameMs]）
///   占比 ≥ [degradeRatio]；一次只降一级，清空窗口后重新观察。
/// - **恢复判据（迟滞）**：非最低档时，[upgradeWindow]（更长）内「快帧」
///   （≤ [fastFrameMs]）占比 ≥ [upgradeRatio]（更高）；一次只升一级。
/// - **防抖动**：任意两次档位变化至少间隔 [minDwell]。
/// - **极低帧率兜底**：已在 [maxStage] 仍满足降级判据 → 触发一次
///   [GlobeQualityEventKind.fallback]（壳层据此退化 2D），之后不再出决策。
/// - 离群样本（≤0、非有限、> [outlierMs]，如按需渲染睡眠后首帧）不计入窗口。
class GlobeAdaptiveQuality {
  GlobeAdaptiveQuality({
    this.window = const Duration(milliseconds: 1500),
    this.upgradeWindow = const Duration(milliseconds: 4000),
    this.slowFrameMs = 22.0,
    this.fastFrameMs = 15.0,
    this.degradeRatio = 0.6,
    this.upgradeRatio = 0.85,
    this.minSamples = 12,
    this.minDwell = const Duration(milliseconds: 2000),
    this.outlierMs = 250.0,
    this.maxStage = GlobeQualityStage.lowTier,
    this.allowFlatFallback = true,
    this.onEvent,
  });

  final Duration window;
  final Duration upgradeWindow;
  final double slowFrameMs;
  final double fastFrameMs;
  final double degradeRatio;
  final double upgradeRatio;
  final int minSamples;
  final Duration minDwell;
  final double outlierMs;
  final GlobeQualityStage maxStage;
  final bool allowFlatFallback;
  final ValueChanged<GlobeQualityEvent>? onEvent;

  GlobeQualityStage _stage = GlobeQualityStage.full;
  final List<_FrameSample> _degradeWindow = <_FrameSample>[];
  final List<_FrameSample> _upgradeWindow = <_FrameSample>[];
  Duration? _lastChangeAt;
  bool _fallbackFired = false;
  final List<GlobeQualityEvent> _events = <GlobeQualityEvent>[];

  GlobeQualityStage get stage => _stage;

  /// 是否已请求极低帧率兜底（退化 2D）。
  bool get fallbackRequested => _fallbackFired;

  /// 历史事件（最多保留最近 [kGlobeQualityEventLimit] 条）。
  List<GlobeQualityEvent> get events =>
      List<GlobeQualityEvent>.unmodifiable(_events);

  static const int kGlobeQualityEventLimit = 32;

  /// 重新开始观察（换纹理档/重建引擎后调用）：档位回到 [stage]（不超过 [maxStage]）。
  void reset({
    GlobeQualityStage stage = GlobeQualityStage.full,
    bool keepEvents = true,
  }) {
    _stage = stage.index <= maxStage.index ? stage : maxStage;
    _degradeWindow.clear();
    _upgradeWindow.clear();
    _lastChangeAt = null;
    _fallbackFired = false;
    if (!keepEvents) _events.clear();
  }

  /// 记录一帧的实际帧间隔（ms）与单调时刻 [now]。
  void recordFrame(double frameMs, Duration now) {
    if (_fallbackFired) return;
    if (!frameMs.isFinite || frameMs <= 0 || frameMs > outlierMs) return;
    _degradeWindow.add(_FrameSample(now, frameMs));
    _upgradeWindow.add(_FrameSample(now, frameMs));
    _prune(_degradeWindow, now - window);
    _prune(_upgradeWindow, now - upgradeWindow);
    final Duration? last = _lastChangeAt;
    if (last != null && now - last < minDwell) return;

    if (_degradeWindow.length >= minSamples &&
        _ratio(_degradeWindow, slow: true) >= degradeRatio) {
      _degrade(now, _average(_degradeWindow));
      return;
    }
    if (_stage != GlobeQualityStage.full &&
        _upgradeWindow.length >= minSamples &&
        _ratio(_upgradeWindow, slow: false) >= upgradeRatio) {
      final GlobeQualityStage next = GlobeQualityStage.values[_stage.index - 1];
      _emit(
        GlobeQualityEvent(
          at: now,
          kind: GlobeQualityEventKind.upgrade,
          from: _stage,
          to: next,
          frameMs: _average(_upgradeWindow),
        ),
      );
      _stage = next;
      _afterChange(now);
    }
  }

  void _degrade(Duration now, double avgMs) {
    if (_stage.index < maxStage.index) {
      final GlobeQualityStage next = GlobeQualityStage.values[_stage.index + 1];
      _emit(
        GlobeQualityEvent(
          at: now,
          kind: GlobeQualityEventKind.degrade,
          from: _stage,
          to: next,
          frameMs: avgMs,
        ),
      );
      _stage = next;
      _afterChange(now);
      return;
    }
    if (!allowFlatFallback || _fallbackFired) return;
    _fallbackFired = true;
    _emit(
      GlobeQualityEvent(
        at: now,
        kind: GlobeQualityEventKind.fallback,
        from: _stage,
        to: _stage,
        frameMs: avgMs,
      ),
    );
    _afterChange(now);
  }

  void _afterChange(Duration now) {
    _lastChangeAt = now;
    _degradeWindow.clear();
    _upgradeWindow.clear();
  }

  void _emit(GlobeQualityEvent event) {
    _events.add(event);
    if (_events.length > kGlobeQualityEventLimit) _events.removeAt(0);
    onEvent?.call(event);
  }

  static void _prune(List<_FrameSample> samples, Duration cutoff) {
    int drop = 0;
    while (drop < samples.length && samples[drop].at < cutoff) {
      drop++;
    }
    if (drop > 0) samples.removeRange(0, drop);
  }

  double _ratio(List<_FrameSample> samples, {required bool slow}) {
    int hits = 0;
    for (final _FrameSample s in samples) {
      if (slow ? s.ms > slowFrameMs : s.ms <= fastFrameMs) hits++;
    }
    return hits / samples.length;
  }

  static double _average(List<_FrameSample> samples) {
    double sum = 0;
    for (final _FrameSample s in samples) {
      sum += s.ms;
    }
    return sum / samples.length;
  }
}

class _FrameSample {
  const _FrameSample(this.at, this.ms);
  final Duration at;
  final double ms;
}
