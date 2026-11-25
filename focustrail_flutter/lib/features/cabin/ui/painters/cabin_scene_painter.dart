import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../../controller/cabin_controller.dart';
import '../scene/cabin_layout.dart';
import '../scene/cabin_palette.dart';
import '../scene/cabin_scene_context.dart';
import '../scene/cabin_scene_motion.dart';
import 'character_painter.dart';
import 'floor_painter.dart';
import 'furniture_painter.dart';
import 'particles_painter.dart';
import 'props_painter.dart';
import 'wall_painter.dart';
import 'window_painter.dart';

/// 基地场景总画笔：固定逻辑画布 + 等比适配，按 7 层顺序绘制。
///
/// 分层顺序（与迁移计划 Phase 6 一致）：
/// 地板 → 墙/踢脚 → 窗景 → 家具 → 角色 → 摆件 → 光效/粒子。
class CabinScenePainter extends CustomPainter {
  CabinScenePainter({
    required this.palette,
    required this.stats,
    required this.motion,
  }) : super(repaint: motion);

  final CabinPalette palette;
  final CabinStats stats;
  final CabinSceneMotion motion;

  @override
  void paint(Canvas canvas, Size size) {
    // 画布外区域（等比适配留白）用背景渐变填满。
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          <Color>[palette.backgroundTop, palette.backgroundBottom],
        ),
    );

    final ({double scale, Offset origin}) fit = CabinLayout.fit(size);
    final CabinSceneContext ctx = CabinSceneContext(
      palette: palette,
      stats: stats,
      elapsed: motion.animate ? motion.elapsed : 0,
      lift: motion.lift,
      animate: motion.animate,
    );

    canvas.save();
    canvas.translate(fit.origin.dx, fit.origin.dy);
    canvas.scale(fit.scale);
    canvas.clipRect(Offset.zero & CabinLayout.canvasSize);

    paintFloor(canvas, ctx);
    paintWalls(canvas, ctx);
    paintWindow(canvas, ctx);
    paintFurniture(canvas, ctx);
    paintCharacter(canvas, ctx);
    paintProps(canvas, ctx);
    paintParticles(canvas, ctx);

    canvas.restore();
  }

  /// 点击 → 逻辑画布坐标（用于命中测试）。
  static Offset toCanvas(Offset local, Size size) {
    final ({double scale, Offset origin}) fit = CabinLayout.fit(size);
    return (local - fit.origin) / fit.scale;
  }

  /// 逻辑画布坐标 → 屏幕坐标（用于跟随标签）。
  static Offset toScreen(Offset canvasPoint, Size size) {
    final ({double scale, Offset origin}) fit = CabinLayout.fit(size);
    return fit.origin + canvasPoint * fit.scale;
  }

  /// 场景缩放比（标签/降级提示的可读性参考）。
  static double scaleFor(Size size) => CabinLayout.fit(size).scale;

  @override
  bool shouldRepaint(CabinScenePainter oldDelegate) =>
      oldDelegate.palette != palette ||
      oldDelegate.stats != stats ||
      oldDelegate.motion != motion;
}
