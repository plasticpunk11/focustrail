import 'dart:math' as math;
import 'dart:ui';

import '../scene/cabin_scene_context.dart';

/// 第 5 层：迷你登山者角色（idle 浮动 / 呼吸 / 转身）。
void paintCharacter(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  const Color skin = Color(0xFF9C623B);
  final double bob = ctx.animate ? math.sin(ctx.elapsed * 2.1) * 2.0 : 0;
  final double sway = ctx.animate ? math.sin(ctx.elapsed * 0.85) * 0.07 : 0;

  canvas.drawOval(
    Rect.fromCenter(center: const Offset(286, 554), width: 34, height: 9),
    CabinPaint.glow(const Color(0x2E000000), 6),
  );

  canvas.save();
  canvas.translate(286, 550 + bob);
  canvas.rotate(sway);

  // 双腿与登山靴。
  for (final double dx in <double>[-5, 5]) {
    canvas.drawRect(
      Rect.fromLTWH(dx - 3, -14, 6, 14),
      CabinPaint.fill(palette.ink),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(dx - 5, -4, 10, 5),
        const Radius.circular(2),
      ),
      CabinPaint.fill(palette.yellow),
    );
  }

  // 躯干与背包。
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-11, -40, 22, 27),
      const Radius.circular(7),
    ),
    CabinPaint.fill(palette.yellow),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-13, -37, 8, 17),
      const Radius.circular(3),
    ),
    CabinPaint.fill(palette.coral),
  );
  canvas.drawLine(
    const Offset(-6, -38),
    const Offset(6, -24),
    CabinPaint.stroke(palette.woodDark.withValues(alpha: 0.45), 1.2),
  );

  // 头部与眼睛。
  canvas.drawCircle(const Offset(0, -46), 8.4, CabinPaint.fill(skin));
  canvas.drawCircle(const Offset(-2.6, -47), 1.1, CabinPaint.fill(palette.ink));
  canvas.drawCircle(const Offset(3, -47), 1.1, CabinPaint.fill(palette.ink));

  // 宽檐帽。
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(0, -52), width: 24, height: 7),
    CabinPaint.fill(palette.yellow),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(-6, -59, 12, 7),
      const Radius.circular(2.6),
    ),
    CabinPaint.fill(palette.yellow),
  );
  canvas.restore();
}
