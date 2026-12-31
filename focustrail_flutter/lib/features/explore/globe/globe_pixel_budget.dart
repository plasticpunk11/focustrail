import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';

/// 3.1 物理像素预算（P06）：以「物理像素 = 逻辑尺寸 × pixelRatio²」计，
/// 超出预算才按 `min(1, sqrt(budget / physicalPixels))` 降采样。
///
/// 预算依据 Phase 0 基线（`docs/globe-baseline/b7/report.md`）：
/// - 1440×900@DPR1 ≈ 1.30 MP 是已知可承受档，默认预算取它的 2 倍（≈2.6 MP）；
/// - 1440×900@DPR2 ≈ 5.18 MP（壳层拖动 p95 50.2 ms）→ scale ≈0.708；
/// - 1920×1080@DPR1.5 ≈ 4.67 MP → scale ≈0.747；4K@DPR1 ≈ 8.29 MP → 0.560；
/// - 390×844@DPR3 经 DPR 上限 2 后 ≈ 1.32 MP，不降；
/// - 普通 1440×900@DPR1 不降（DPR1 无画质变化）。
///
/// `--dart-define=EXPLORE_GLOBE_PIXEL_BUDGET=0`（或任何 ≤0 的值）关闭预算。
const int kExploreGlobePixelBudgetPixels = int.fromEnvironment(
  'EXPLORE_GLOBE_PIXEL_BUDGET',
  defaultValue: 2600000,
);

/// [kExploreGlobePixelBudgetPixels] 的 double 形式（像素个数）。
const double kExploreGlobePixelBudget = kExploreGlobePixelBudgetPixels * 1.0;

/// 设备像素比上限（参考口径 2；环境探测判定软件渲染时壳层压到 [kGlobeReducedDprCap]）。
const double kGlobeMaxDpr = 2.0;

/// 3.4：软件渲染/弱机回退档的 DPR 上限。
const double kGlobeReducedDprCap = 1.0;

/// 3.2 交互期动态分辨率开关：默认开（计划 §9 默认允许交互瞬时降级）；
/// `--dart-define=EXPLORE_GLOBE_INTERACTION_SCALE=false` 回退。
const bool kExploreGlobeInteractionScale = bool.fromEnvironment(
  'EXPLORE_GLOBE_INTERACTION_SCALE',
  defaultValue: true,
);

/// 3.2：交互期（拖动/缩放/滚轮）内部渲染比例。
const double kGlobeInteractionRenderScale = 0.75;

/// 3.2：停手后恢复稳态分辨率的延迟（计划 150–250 ms）。
const Duration kGlobeInteractionRestoreDelay = Duration(milliseconds: 200);

/// 3.1：有效 DPR——`min(devicePixelRatio, dprCap)`，非法输入按 1 处理。
double globeEffectiveDpr(
  double devicePixelRatio, {
  double dprCap = kGlobeMaxDpr,
}) {
  final double dpr = devicePixelRatio.isFinite && devicePixelRatio > 0
      ? devicePixelRatio
      : 1.0;
  final double cap = dprCap.isFinite && dprCap > 0 ? dprCap : kGlobeMaxDpr;
  return math.min(dpr, cap);
}

/// 3.1：物理像素预算下的渲染缩放 `min(1, sqrt(pixelBudget / physicalPixels))`。
///
/// [pixelRatio] 是已乘过 DPR 上限的有效像素比（[globeEffectiveDpr]）。
/// 预算 ≤0 表示关闭；物理像素不超预算时返回 1.0（不降采样）。
double globeBudgetRenderScale({
  required Size logicalSize,
  required double pixelRatio,
  double pixelBudget = kExploreGlobePixelBudget,
}) {
  if (!(pixelBudget > 0)) return 1.0;
  final double w = math.max(0.0, logicalSize.width);
  final double h = math.max(0.0, logicalSize.height);
  final double pr = pixelRatio.isFinite && pixelRatio > 0 ? pixelRatio : 1.0;
  final double physical = w * h * pr * pr;
  if (physical <= 0 || physical <= pixelBudget) return 1.0;
  return math.sqrt(pixelBudget / physical);
}

/// 3.1 + 3.2 + 3.3：交给 `SceneView` 的最终像素比：
/// `min(dpr, dprCap) × budgetScale × qualityScale × interactionScale`。
///
/// 只影响 3D 场景内部渲染目标大小；标签/Pin 卡等 Flutter 覆盖层仍按设备
/// 原始 DPR 绘制（交互/降级期不会让文字变糊）。
double globeRenderPixelRatio({
  required Size logicalSize,
  required double devicePixelRatio,
  double dprCap = kGlobeMaxDpr,
  double pixelBudget = kExploreGlobePixelBudget,
  double qualityScale = 1.0,
  double interactionScale = 1.0,
}) {
  final double pr = globeEffectiveDpr(devicePixelRatio, dprCap: dprCap);
  final double budgetScale = globeBudgetRenderScale(
    logicalSize: logicalSize,
    pixelRatio: pr,
    pixelBudget: pixelBudget,
  );
  final double q = qualityScale.isFinite ? qualityScale.clamp(0.0, 1.0) : 1.0;
  final double i = interactionScale.isFinite
      ? interactionScale.clamp(0.0, 1.0)
      : 1.0;
  return pr * budgetScale * q * i;
}

/// 3.2：交互期动态分辨率控制器。
///
/// 交互输入（拖动/缩放/滚轮）到达时进入交互期（`scale`），每次输入续期；
/// 停手 [restoreDelay] 后回到 1.0（稳态视觉不变）。`onChanged` 只在
/// 「非交互期 ↔ 交互期」切换时触发一次，不随指针移动逐次通知。
class GlobeInteractionScale {
  GlobeInteractionScale({
    this.scale = kGlobeInteractionRenderScale,
    this.restoreDelay = kGlobeInteractionRestoreDelay,
    required this.onChanged,
  });

  final double scale;
  final Duration restoreDelay;
  final VoidCallback onChanged;

  bool _active = false;
  Timer? _restoreTimer;

  /// 是否处于交互期（含停手后的恢复窗口）。
  bool get active => _active;

  /// 当前应乘到 renderScale 上的交互比例。
  double get currentScale => _active ? scale : 1.0;

  /// 交互输入到达：进入交互期或续期恢复计时。
  void noteInteraction() {
    _restoreTimer?.cancel();
    _restoreTimer = Timer(restoreDelay, _restore);
    if (_active) return;
    _active = true;
    onChanged();
  }

  void _restore() {
    _restoreTimer = null;
    if (!_active) return;
    _active = false;
    onChanged();
  }

  void dispose() {
    _restoreTimer?.cancel();
    _restoreTimer = null;
  }
}
