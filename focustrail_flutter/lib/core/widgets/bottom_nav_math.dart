import 'dart:ui' show lerpDouble;

import 'package:flutter/animation.dart';

import '../theme/motion_tokens.dart';

/// 底部导航选中项相对未选中项的宽度权重（对齐 design-demo `flex-grow:1.4`）。
const double bottomNavActiveWeight = 1.4;

/// 文字揭示相对胶囊的起步延迟（0.18 = 晚 18% 起步）。
const Interval bottomNavRevealInterval = Interval(
  0.18,
  1,
  curve: MotionTokens.easeOutStrong,
);

/// 第 [index] 个槽位在位置 [pos] 的"选中存在感"：相邻槽位线性过渡，
/// 其余为 0。权重之和恒为常数，槽位总宽不会在切换中呼吸。
double bottomNavPresence(int index, double pos) =>
    (1 - (pos - index).abs()).clamp(0.0, 1.0);

/// 文字揭示进度：比胶囊晚 18% 起步，让"胶囊先动、文字跟上"读起来是一次动作。
double bottomNavReveal(double presence) =>
    bottomNavRevealInterval.transform(presence.clamp(0.0, 1.0));

/// 图标不透明度：静息 0.80（交互态 0.92），选中时过渡到 1。
///
/// `docs/design.md` §3.5.3：`glass.regular` 上非激活项须 ≥0.80 不透明度
/// （最坏背景 6.40 / 5.06:1）。
double bottomNavIconOpacity(double presence, {bool interacting = false}) {
  final double rest = interacting ? 0.92 : 0.80;
  return rest + (1 - rest) * presence.clamp(0.0, 1.0);
}

/// 图标随选中存在感放大的比例（最多 +3%）。
double bottomNavIconScale(double presence) =>
    1 + 0.03 * presence.clamp(0.0, 1.0);

/// 槽位内文字可用的最大宽度；空间不足时夹到 0，避免负约束。
double bottomNavLabelMaxWidth(
  double slotWidth, {
  required double iconSize,
  required double itemPaddingH,
  required double labelMaxWidth,
}) => (slotWidth - iconSize - itemPaddingH * 2 - 12).clamp(0.0, labelMaxWidth);

/// 单帧底部导航几何快照：槽位权重/宽度/左偏移、选中胶囊矩形与各槽位存在感。
class BottomNavMetrics {
  const BottomNavMetrics({
    required this.weights,
    required this.widths,
    required this.lefts,
    required this.presences,
    required this.pillLeft,
    required this.pillWidth,
  });

  final List<double> weights;
  final List<double> widths;
  final List<double> lefts;
  final List<double> presences;
  final double pillLeft;
  final double pillWidth;
}

/// 根据当前连续选中位置 [pos] 与可用宽度 [availableWidth]，一次算出整栏几何。
///
/// 槽位权重之和恒为 [count]，因此 [widths] 之和恒等于 [availableWidth]；
/// 胶囊在相邻槽位之间按 [pos] 的小数部分同时插值左偏移与宽度。
BottomNavMetrics computeBottomNavMetrics({
  required int count,
  required double availableWidth,
  required double pos,
  double activeWeight = bottomNavActiveWeight,
}) {
  assert(count > 0);
  final List<double> presences = <double>[
    for (int index = 0; index < count; index++) bottomNavPresence(index, pos),
  ];
  final List<double> weights = <double>[
    for (final double presence in presences) 1 + (activeWeight - 1) * presence,
  ];
  double total = 0;
  for (final double weight in weights) {
    total += weight;
  }
  final List<double> widths = <double>[
    for (final double weight in weights) availableWidth * weight / total,
  ];
  final List<double> lefts = <double>[];
  double offset = 0;
  for (final double width in widths) {
    lefts.add(offset);
    offset += width;
  }

  final int lower = pos.floor().clamp(0, count - 1);
  final int upper = pos.ceil().clamp(0, count - 1);
  final double fraction = pos - lower;
  final double pillLeft = lerpDouble(lefts[lower], lefts[upper], fraction)!;
  final double pillWidth = lerpDouble(widths[lower], widths[upper], fraction)!;

  return BottomNavMetrics(
    weights: List<double>.unmodifiable(weights),
    widths: List<double>.unmodifiable(widths),
    lefts: List<double>.unmodifiable(lefts),
    presences: List<double>.unmodifiable(presences),
    pillLeft: pillLeft,
    pillWidth: pillWidth,
  );
}
