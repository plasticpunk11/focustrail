import 'dart:ui';

import '../scene/cabin_layout.dart';
import '../scene/cabin_scene_context.dart';

/// 第 2 层：两面墙、踢脚线与顶帽。
void paintWalls(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;

  final List<Offset> leftWall = CabinLayout.wallQuad(
    right: false,
    u0: 0,
    u1: 1,
  );
  final List<Offset> rightWall = CabinLayout.wallQuad(
    right: true,
    u0: 0,
    u1: 1,
  );

  const Rect bounds = Rect.fromLTRB(22, 156, 408, 470);

  // 左墙（背光面稍暗）。
  canvas.drawPath(
    CabinPaint.polygon(leftWall),
    Paint()
      ..shader = Gradient.linear(
        Offset(CabinLayout.backCorner.dx, CabinLayout.backCorner.dy),
        Offset(CabinLayout.leftCorner.dx, CabinLayout.leftCorner.dy),
        <Color>[palette.wallShade, palette.wall],
      ),
  );

  // 右墙（受光面）。
  canvas.drawPath(
    CabinPaint.polygon(rightWall),
    Paint()
      ..shader = Gradient.linear(
        Offset(CabinLayout.backCorner.dx, CabinLayout.backCorner.dy),
        Offset(CabinLayout.rightCorner.dx, CabinLayout.rightCorner.dy),
        <Color>[palette.wallShade, palette.wall],
      ),
  );

  // 墙面细纹理（竖向壁纸条纹）。
  canvas.save();
  canvas.clipPath(CabinPaint.polygon(leftWall));
  for (int i = 0; i < 14; i++) {
    final double u = (i + 0.5) / 14;
    final Offset base = CabinLayout.leftBase(u);
    canvas.drawLine(
      base,
      base - const Offset(0, CabinLayout.wallHeight),
      CabinPaint.stroke(palette.wallShade.withValues(alpha: 0.35), 1),
    );
  }
  canvas.restore();

  canvas.save();
  canvas.clipPath(CabinPaint.polygon(rightWall));
  for (int i = 0; i < 14; i++) {
    final double u = (i + 0.5) / 14;
    final Offset base = CabinLayout.rightBase(u);
    canvas.drawLine(
      base,
      base - const Offset(0, CabinLayout.wallHeight),
      CabinPaint.stroke(palette.wallShade.withValues(alpha: 0.35), 1),
    );
  }
  canvas.restore();

  // 墙角阴影。
  canvas.drawRect(
    Rect.fromLTWH(
      CabinLayout.backCorner.dx - 18,
      CabinLayout.backCorner.dy - CabinLayout.wallHeight,
      36,
      CabinLayout.wallHeight + 40,
    ),
    Paint()
      ..shader = Gradient.linear(
        const Offset(0, 0),
        const Offset(36, 0),
        <Color>[
          palette.wallShade.withValues(alpha: 0.28),
          palette.wallShade.withValues(alpha: 0),
        ],
        <double>[0, 1],
        TileMode.clamp,
      ),
  );

  // 顶帽。
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      CabinLayout.backCorner - const Offset(0, CabinLayout.wallHeight),
      CabinLayout.leftCorner - const Offset(0, CabinLayout.wallHeight),
      CabinLayout.leftCorner - const Offset(0, CabinLayout.wallHeight - 12),
      CabinLayout.backCorner - const Offset(0, CabinLayout.wallHeight - 12),
    ]),
    CabinPaint.fill(palette.trim),
  );
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      CabinLayout.backCorner - const Offset(0, CabinLayout.wallHeight),
      CabinLayout.rightCorner - const Offset(0, CabinLayout.wallHeight),
      CabinLayout.rightCorner - const Offset(0, CabinLayout.wallHeight - 12),
      CabinLayout.backCorner - const Offset(0, CabinLayout.wallHeight - 12),
    ]),
    CabinPaint.fill(palette.trim),
  );

  // 踢脚线。
  canvas.drawLine(
    CabinLayout.backCorner,
    CabinLayout.leftCorner,
    CabinPaint.stroke(palette.trim, 9),
  );
  canvas.drawLine(
    CabinLayout.backCorner,
    CabinLayout.rightCorner,
    CabinPaint.stroke(palette.trim, 9),
  );
  canvas.drawLine(
    CabinLayout.backCorner + const Offset(0, -6),
    CabinLayout.leftCorner + const Offset(0, -6),
    CabinPaint.stroke(palette.wallShade.withValues(alpha: 0.55), 1.6),
  );
  canvas.drawLine(
    CabinLayout.backCorner + const Offset(0, -6),
    CabinLayout.rightCorner + const Offset(0, -6),
    CabinPaint.stroke(palette.wallShade.withValues(alpha: 0.55), 1.6),
  );

  // 外侧边缘的柔和暗角，避免画布边缘生硬。
  canvas.drawRect(
    Rect.fromLTWH(bounds.left, bounds.top, bounds.width, 8),
    CabinPaint.fill(palette.wallShade.withValues(alpha: 0.2)),
  );
}
