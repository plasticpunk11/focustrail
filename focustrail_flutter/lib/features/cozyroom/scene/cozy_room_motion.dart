import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// 固定时长动画参数，Golden 与减少动画模式共用。
abstract final class CozyRoomMotion {
  static const Duration idle = Duration(milliseconds: 1400);
  static const Duration bounceUp = Duration(milliseconds: 120);
  static const Duration bounceDown = Duration(milliseconds: 360);
  static const Duration feedback = Duration(milliseconds: 1200);
  static const Duration furniturePageDelay = Duration(milliseconds: 240);

  static double idlePhase(Duration elapsed) =>
      0.5 -
      0.5 *
          math.cos(2 * math.pi * elapsed.inMicroseconds / idle.inMicroseconds);

  static double bounce(Duration elapsed) {
    if (elapsed >= bounceUp + bounceDown) return 0;
    if (elapsed < bounceUp) {
      return Curves.easeOutCubic.transform(
        elapsed.inMicroseconds / bounceUp.inMicroseconds,
      );
    }
    final double t =
        (elapsed - bounceUp).inMicroseconds / bounceDown.inMicroseconds;
    return (1 - t) * (1 - t) * math.cos(t * math.pi * 3);
  }
}
