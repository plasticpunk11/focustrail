import 'dart:ui';

import '../scene/cabin_layout.dart';
import '../scene/cabin_scene_context.dart';

/// 第 1 层：背景、木纹地板、地毯与窗光投影。
void paintFloor(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  final Rect canvasRect = Offset.zero & CabinLayout.canvasSize;

  canvas.drawRect(
    canvasRect,
    Paint()
      ..shader = Gradient.linear(Offset.zero, const Offset(0, 760), <Color>[
        palette.backgroundTop,
        palette.backgroundBottom,
      ]),
  );

  final List<Offset> floor = <Offset>[
    CabinLayout.backCorner,
    CabinLayout.rightCorner,
    CabinLayout.frontCorner,
    CabinLayout.leftCorner,
  ];

  // 地板底板（略外扩，形成厚实的地台）。
  final Path plinth = CabinPaint.polygon(
    floor
        .map(
          (Offset o) => Offset(
            o.dx + (o.dx - CabinLayout.backCorner.dx) * 0.035,
            o.dy + (o.dy - CabinLayout.backCorner.dy) * 0.035,
          ),
        )
        .toList(growable: false),
  );
  canvas.drawPath(plinth, CabinPaint.fill(palette.plinth));

  final Path floorPath = CabinPaint.polygon(floor);
  canvas.drawPath(floorPath, CabinPaint.fill(palette.floorBase));

  canvas.save();
  canvas.clipPath(floorPath);

  // 木纹：沿左墙方向铺板。
  final Offset boardDirection = CabinLayout.leftCorner - CabinLayout.backCorner;
  final Offset spanDirection = CabinLayout.rightCorner - CabinLayout.backCorner;
  for (int i = 0; i <= 9; i++) {
    final double t = i / 9;
    final Offset start = CabinLayout.backCorner + spanDirection * t;
    final Paint seam = CabinPaint.stroke(
      i.isEven
          ? palette.floorGroove
          : palette.floorGroove.withValues(alpha: 0.18),
      i.isEven ? 1.6 : 1,
    );
    canvas.drawLine(start, start + boardDirection, seam);
  }

  // 板缝（横向短缝，错位排布）。
  for (int row = 0; row < 6; row++) {
    final double t = (row + 0.5) / 6;
    final Offset base = CabinLayout.backCorner + spanDirection * t;
    final Offset offset = boardDirection * (row.isEven ? 0.34 : 0.62);
    canvas.drawLine(
      base + offset,
      base + offset + spanDirection * 0.16,
      CabinPaint.stroke(palette.floorGroove.withValues(alpha: 0.5), 1),
    );
  }

  // 窗光在地板上的投影。
  canvas.drawPath(
    CabinPaint.polygon(const <Offset>[
      Offset(246, 468),
      Offset(372, 502),
      Offset(330, 566),
      Offset(204, 532),
    ]),
    CabinPaint.fill(palette.windowGlow),
  );
  canvas.restore();

  // 地毯：微微旋转的圆角矩形，铺在地图桌与角色脚下。
  canvas.save();
  canvas.translate(215, 512);
  canvas.rotate(-0.045);
  final Rect rug = Rect.fromCenter(center: Offset.zero, width: 214, height: 92);
  final RRect rugShape = RRect.fromRectAndRadius(
    rug,
    const Radius.circular(14),
  );
  canvas.drawRRect(rugShape, CabinPaint.fill(palette.rugBase));
  canvas.drawRRect(
    rugShape,
    CabinPaint.stroke(palette.rugAccent.withValues(alpha: 0.9), 5),
  );
  for (int i = 0; i < 4; i++) {
    final double y = rug.top + 18 + i * 18.0;
    final Path wave = Path()..moveTo(rug.left + 12, y);
    for (int step = 0; step < 5; step++) {
      wave.quadraticBezierTo(
        rug.left + 28 + step * 44,
        y + (step.isEven ? 7 : -7),
        rug.left + 50 + step * 40,
        y,
      );
    }
    canvas.drawPath(
      wave,
      CabinPaint.stroke(palette.rugAccent.withValues(alpha: 0.55), 2),
    );
  }
  canvas.restore();

  // 地台前沿高光，增强 2.5D 厚度。
  canvas.drawLine(
    CabinLayout.leftCorner + const Offset(0, 7),
    CabinLayout.frontCorner + const Offset(0, 7),
    CabinPaint.stroke(palette.trim.withValues(alpha: 0.55), 3),
  );
  canvas.drawLine(
    CabinLayout.frontCorner + const Offset(0, 7),
    CabinLayout.rightCorner + const Offset(0, 7),
    CabinPaint.stroke(palette.trim.withValues(alpha: 0.4), 3),
  );
}
