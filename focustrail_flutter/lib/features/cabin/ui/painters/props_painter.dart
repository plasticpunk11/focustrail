import 'dart:ui';

import '../../../../domain/models/enums.dart';
import '../scene/cabin_layout.dart';
import '../scene/cabin_scene_context.dart';

/// 第 6 层：随奇遇解锁出现的 5 类摆件。
void paintProps(Canvas canvas, CabinSceneContext ctx) {
  for (final CabinPropKey key in CabinLayout.propOrder) {
    if (!ctx.stats.unlockedPropKeys.contains(key)) continue;
    final Offset anchor = CabinLayout.propAnchor(key);
    switch (key) {
      case CabinPropKey.marmotFigurine:
        _marmot(canvas, ctx, anchor);
      case CabinPropKey.craneTotem:
        _crane(canvas, ctx, anchor);
      case CabinPropKey.ibexCarving:
        _ibex(canvas, ctx, anchor);
      case CabinPropKey.alpineCairn:
        _cairn(canvas, ctx, anchor);
      case CabinPropKey.starLantern:
        _lantern(canvas, ctx, anchor);
    }
  }
}

void _plinth(Canvas canvas, CabinSceneContext ctx, Offset base, double width) {
  canvas.drawOval(
    Rect.fromCenter(center: base.translate(0, 1), width: width + 4, height: 5),
    CabinPaint.fill(ctx.palette.woodDark.withValues(alpha: 0.7)),
  );
}

void _marmot(Canvas canvas, CabinSceneContext ctx, Offset base) {
  final palette = ctx.palette;
  _plinth(canvas, ctx, base, 16);
  canvas.drawOval(
    Rect.fromCenter(center: base.translate(0, -9), width: 13, height: 15),
    CabinPaint.fill(palette.woodMain),
  );
  canvas.drawOval(
    Rect.fromCenter(center: base.translate(1, -7), width: 7, height: 10),
    CabinPaint.fill(palette.woodLight),
  );
  canvas.drawCircle(
    base.translate(1, -18),
    5,
    CabinPaint.fill(palette.woodMain),
  );
  for (final double dx in <double>[-2.4, 3]) {
    canvas.drawPath(
      CabinPaint.polygon(<Offset>[
        base.translate(dx, -22),
        base.translate(dx + 2, -26),
        base.translate(dx + 3, -22),
      ]),
      CabinPaint.fill(palette.woodDark),
    );
  }
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      base.translate(-5, -8),
      base.translate(-12, -12),
      base.translate(-6, -3),
    ]),
    CabinPaint.fill(palette.woodLight),
  );
}

void _crane(Canvas canvas, CabinSceneContext ctx, Offset base) {
  final palette = ctx.palette;
  _plinth(canvas, ctx, base, 15);
  canvas.drawLine(
    base,
    base.translate(0, -10),
    CabinPaint.stroke(palette.brass, 1.6),
  );
  canvas.drawOval(
    Rect.fromCenter(center: base.translate(0, -14), width: 12, height: 7),
    CabinPaint.fill(palette.cream),
  );
  canvas.drawLine(
    base.translate(1, -14),
    base.translate(4, -24),
    CabinPaint.stroke(palette.ink, 2),
  );
  canvas.drawCircle(base.translate(4, -25), 3, CabinPaint.fill(palette.ink));
  canvas.drawCircle(
    base.translate(5, -27),
    1.4,
    CabinPaint.fill(palette.coral),
  );
  canvas.drawLine(
    base.translate(5, -24),
    base.translate(9, -24),
    CabinPaint.stroke(palette.yellow, 1.6),
  );
}

void _ibex(Canvas canvas, CabinSceneContext ctx, Offset base) {
  final palette = ctx.palette;
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(base.dx - 11, base.dy - 3, 22, 5),
      const Radius.circular(1.5),
    ),
    CabinPaint.fill(palette.woodDark),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(base.dx - 9, base.dy - 13, 18, 9),
      const Radius.circular(3),
    ),
    CabinPaint.fill(palette.woodMain),
  );
  for (final double dx in <double>[-7, -1, 5]) {
    canvas.drawLine(
      base.translate(dx, -4),
      base.translate(dx, 0),
      CabinPaint.stroke(palette.woodDark, 1.6),
    );
  }
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(base.dx + 8, base.dy - 18, 7, 7),
      const Radius.circular(2),
    ),
    CabinPaint.fill(palette.woodLight),
  );
  for (final double dx in <double>[0, 4]) {
    final Path horn = Path()
      ..moveTo(base.dx + 10 + dx, base.dy - 18)
      ..quadraticBezierTo(
        base.dx + 13 + dx,
        base.dy - 28,
        base.dx + 20 + dx,
        base.dy - 24,
      );
    canvas.drawPath(horn, CabinPaint.stroke(palette.ink, 1.6));
  }
}

void _cairn(Canvas canvas, CabinSceneContext ctx, Offset base) {
  final palette = ctx.palette;
  const List<double> widths = <double>[22, 17, 12, 8];
  double y = base.dy;
  for (int i = 0; i < widths.length; i++) {
    final double h = 8 - i * 1.2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(base.dx - widths[i] / 2, y - h, widths[i], h),
        Radius.circular(h / 2),
      ),
      CabinPaint.fill(i.isEven ? palette.stone : palette.woodLight),
    );
    y -= h;
  }
  canvas.drawLine(
    Offset(base.dx, y),
    Offset(base.dx, y - 16),
    CabinPaint.stroke(palette.ink, 1.2),
  );
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      Offset(base.dx, y - 16),
      Offset(base.dx + 9, y - 13),
      Offset(base.dx, y - 9),
    ]),
    CabinPaint.fill(palette.coral),
  );
}

void _lantern(Canvas canvas, CabinSceneContext ctx, Offset base) {
  final palette = ctx.palette;
  if (palette.isNight) {
    canvas.drawCircle(
      base.translate(0, -9),
      20,
      CabinPaint.glow(palette.yellow.withValues(alpha: 0.45), 12),
    );
  }
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(base.dx - 8, base.dy - 3, 16, 4),
      const Radius.circular(1.6),
    ),
    CabinPaint.fill(palette.ink),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(base.dx - 6, base.dy - 20, 12, 17),
      const Radius.circular(3),
    ),
    CabinPaint.fill(palette.yellow),
  );
  for (final double dx in <double>[-6, 6]) {
    canvas.drawLine(
      base.translate(dx, -19),
      base.translate(dx, -4),
      CabinPaint.stroke(palette.brass, 1.6),
    );
  }
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      base.translate(0, -28),
      base.translate(9, -20),
      base.translate(-9, -20),
    ]),
    CabinPaint.fill(palette.brass),
  );
  canvas.drawCircle(
    base.translate(0, -31),
    2.2,
    CabinPaint.fill(palette.brass),
  );
}
