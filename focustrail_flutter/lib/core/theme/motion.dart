import 'package:flutter/animation.dart';

/// 动效常量：对应 Web 端 `index.css` 的 keyframes 与 Tailwind 时长。
abstract final class FtMotion {
  /// `duration-300`
  static const Duration standard = Duration(milliseconds: 300);

  /// `duration-500`
  static const Duration emphasized = Duration(milliseconds: 500);

  /// 瞬时交互（覆盖层挂载/关闭）
  static const Duration instant = Duration(milliseconds: 120);

  /// 徒步者脉冲环：`hikerPulse 2.4s cubic-bezier(0.16, 1, 0.3, 1)`
  static const Duration hikerPulse = Duration(milliseconds: 2400);
  static const Curve hikerPulseCurve = Cubic(0.16, 1, 0.3, 1);
  static const double hikerPulseScale = 1.7;
  static const double hikerPulseStartOpacity = 0.45;

  /// 火焰闪烁：`flameFlicker 1.8s ease-in-out`
  static const Duration flameFlicker = Duration(milliseconds: 1800);
  static const Curve flameFlickerCurve = Curves.easeInOut;
  static const double flameFlickerScaleY = 1.08;
  static const double flameFlickerScaleX = 0.95;

  /// 覆盖层/弹层统一曲线，与 Web 的 `cubic-bezier(0.16, 1, 0.3, 1)` 一致。
  static const Curve enter = Cubic(0.16, 1, 0.3, 1);
  static const Curve exit = Curves.easeIn;
}
