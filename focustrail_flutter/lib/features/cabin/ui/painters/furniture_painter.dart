import 'dart:math' as math;
import 'dart:ui';

import '../scene/cabin_layout.dart';
import '../scene/cabin_palette.dart';
import '../scene/cabin_scene_context.dart';

/// 第 4 层：七件家具与基地装饰（随数值映射变化）。
void paintFurniture(Canvas canvas, CabinSceneContext ctx) {
  if (ctx.stats.baseTier >= 2) {
    _pennants(canvas, ctx);
  }
  _cabinet(canvas, ctx);
  _photoWall(canvas, ctx);
  _desk(canvas, ctx);
  _sofa(canvas, ctx);
  _fireplace(canvas, ctx);
  _mapTable(canvas, ctx);
  _postcardRack(canvas, ctx);
  if (ctx.stats.baseTier >= 3) {
    _summitFrame(canvas, ctx);
  }
}

void _shadow(Canvas canvas, Offset center, double width, double height) {
  canvas.drawOval(
    Rect.fromCenter(center: center, width: width, height: height),
    CabinPaint.glow(const Color(0x33000000), 9),
  );
}

void _cabinet(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  final double lift = ctx.liftOf(CabinObjectId.cabinet);
  final Offset near = CabinLayout.leftBase(0.06) - Offset(0, lift);
  final Offset far = CabinLayout.leftBase(0.30) - Offset(0, lift);
  const double height = 190;

  final List<Offset> body = <Offset>[
    near,
    far,
    far - const Offset(0, height),
    near - const Offset(0, height),
  ];
  canvas.drawPath(CabinPaint.polygon(body), CabinPaint.fill(palette.woodMain));
  canvas.drawPath(
    CabinPaint.polygon(body),
    CabinPaint.stroke(palette.woodDark, 2),
  );

  // 背板与三层隔板。
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      near + const Offset(-9, 4),
      far + const Offset(6, 4),
      far - const Offset(0, height - 6),
      near - const Offset(0, height - 6),
    ]),
    CabinPaint.fill(palette.woodDark.withValues(alpha: 0.35)),
  );

  for (int shelf = 1; shelf <= 3; shelf++) {
    final double offset = height * shelf / 4;
    canvas.drawLine(
      near - Offset(0, offset),
      far - Offset(0, offset),
      CabinPaint.stroke(palette.woodLight, 4),
    );
  }

  // 陈列件：数量 = min(7, max(2, souvenir+1))。
  const List<int> shapeKinds = <int>[0, 1, 2, 0, 2, 1, 0];
  for (int i = 0; i < ctx.stats.cabinetItems; i++) {
    final int shelfIndex = i % 3;
    final double offset = height * (shelfIndex + 1) / 4;
    final double slot = (i ~/ 3) + 0.5;
    final Offset anchor =
        Offset(
          near.dx + (far.dx - near.dx) * (0.28 + slot * 0.24),
          near.dy + (far.dy - near.dy) * (0.28 + slot * 0.24) - offset,
        ) -
        const Offset(0, 2);
    final Color color = switch (i % 3) {
      0 => palette.yellow,
      1 => palette.teal,
      _ => palette.coral,
    };
    _trinket(canvas, anchor, shapeKinds[i], color, palette);
  }

  // 柜顶小盆栽。
  final Offset plantBase = near.translate(-4, -height - 2);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: plantBase.translate(0, -6),
        width: 14,
        height: 12,
      ),
      const Radius.circular(3),
    ),
    CabinPaint.fill(palette.yellow),
  );
  canvas.drawCircle(
    plantBase.translate(-4, -18),
    7,
    CabinPaint.fill(palette.sage),
  );
  canvas.drawCircle(
    plantBase.translate(4, -22),
    6,
    CabinPaint.fill(palette.sageLight),
  );

  // 玻璃反光。
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      near + const Offset(-4, -6),
      far + const Offset(2, -4),
      far - const Offset(0, height - 12),
      near - const Offset(0, height - 12),
    ]),
    CabinPaint.fill(palette.cream.withValues(alpha: 0.05)),
  );
}

void _trinket(
  Canvas canvas,
  Offset anchor,
  int kind,
  Color color,
  CabinPalette palette,
) {
  switch (kind) {
    case 0:
      // 八面体 → 菱形。
      canvas.drawPath(
        CabinPaint.polygon(<Offset>[
          anchor.translate(0, -9),
          anchor.translate(6, 0),
          anchor.translate(0, 9),
          anchor.translate(-6, 0),
        ]),
        CabinPaint.fill(color),
      );
    case 1:
      // 圆锥。
      canvas.drawPath(
        CabinPaint.polygon(<Offset>[
          anchor.translate(0, -11),
          anchor.translate(6, 8),
          anchor.translate(-6, 8),
        ]),
        CabinPaint.fill(color),
      );
    default:
      // 圆球 / 方盒。
      canvas.drawCircle(anchor, 7, CabinPaint.fill(color));
      canvas.drawCircle(
        anchor.translate(-2, -2),
        3,
        CabinPaint.fill(palette.cream.withValues(alpha: 0.35)),
      );
  }
}

void _photoWall(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  final double lift = ctx.liftOf(CabinObjectId.photos);
  const List<double> us = <double>[0.405, 0.475, 0.545, 0.615];

  for (int i = 0; i < us.length; i++) {
    final Offset anchor =
        CabinLayout.wallPoint(right: false, u: us[i], v: 0.75) -
        Offset(0, lift);
    final Rect frame = Rect.fromCenter(center: anchor, width: 27, height: 32);
    canvas.drawRRect(
      RRect.fromRectAndRadius(frame.inflate(3), const Radius.circular(2.5)),
      CabinPaint.fill(palette.woodDark),
    );
    final Color sky = palette.photoSky[i % palette.photoSky.length];
    final Rect art = frame.deflate(3);
    canvas.drawRect(
      art,
      Paint()
        ..shader = Gradient.linear(art.topCenter, art.bottomCenter, <Color>[
          sky,
          palette.cream,
        ]),
    );
    canvas.drawPath(
      CabinPaint.polygon(<Offset>[
        art.bottomLeft,
        Offset(art.left + art.width * 0.34, art.top + art.height * 0.38),
        Offset(art.left + art.width * 0.62, art.top + art.height * 0.66),
        Offset(art.left + art.width * 0.82, art.top + art.height * 0.45),
        art.bottomRight,
      ]),
      CabinPaint.fill(palette.peakMid),
    );
    canvas.drawCircle(
      art.topRight.translate(-6, 6),
      3,
      CabinPaint.fill(palette.yellow),
    );
  }

  // 照片墙下方的窄木搁板。
  final Offset ledgeA =
      CabinLayout.wallPoint(right: false, u: 0.36, v: 0.36) - Offset(0, lift);
  final Offset ledgeB =
      CabinLayout.wallPoint(right: false, u: 0.68, v: 0.36) - Offset(0, lift);
  canvas.drawLine(ledgeA, ledgeB, CabinPaint.stroke(palette.woodLight, 6));
  canvas.drawLine(
    ledgeA + const Offset(0, 4),
    ledgeB + const Offset(0, 4),
    CabinPaint.stroke(palette.woodDark.withValues(alpha: 0.3), 1.4),
  );
}

void _desk(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  final double lift = ctx.liftOf(CabinObjectId.desk);

  canvas.save();
  canvas.translate(0, -lift);
  _shadow(canvas, const Offset(96, 494), 108, 20);

  // 抽屉柜。
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(58, 452, 84, 42),
      const Radius.circular(4),
    ),
    CabinPaint.fill(palette.teal),
  );
  for (int i = 0; i < 2; i++) {
    final Rect drawer = Rect.fromLTWH(62, 456 + i * 19, 76, 15);
    canvas.drawRRect(
      RRect.fromRectAndRadius(drawer, const Radius.circular(3)),
      CabinPaint.stroke(palette.ink.withValues(alpha: 0.22), 1.2),
    );
    canvas.drawCircle(drawer.center, 1.8, CabinPaint.fill(palette.brass));
  }

  // 桌腿。
  for (final double x in <double>[52, 132]) {
    canvas.drawRect(
      Rect.fromLTWH(x, 418, 5, 74),
      CabinPaint.fill(palette.woodDark),
    );
  }

  // 桌面（薄平行四边形 + 前缘）。
  canvas.drawPath(
    CabinPaint.polygon(const <Offset>[
      Offset(46, 412),
      Offset(146, 412),
      Offset(152, 424),
      Offset(52, 424),
    ]),
    CabinPaint.fill(palette.woodLight),
  );
  canvas.drawPath(
    CabinPaint.polygon(const <Offset>[
      Offset(52, 424),
      Offset(152, 424),
      Offset(152, 429),
      Offset(52, 429),
    ]),
    CabinPaint.fill(palette.woodDark.withValues(alpha: 0.5)),
  );

  // 摊开的日记本。
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(66, 396, 34, 17),
      const Radius.circular(2),
    ),
    CabinPaint.fill(palette.coral),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(69, 397, 14, 14),
      const Radius.circular(1),
    ),
    CabinPaint.fill(palette.cream),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(84, 397, 14, 14),
      const Radius.circular(1),
    ),
    CabinPaint.fill(palette.cream),
  );
  canvas.drawLine(
    const Offset(69, 401),
    const Offset(97, 401),
    CabinPaint.stroke(palette.ink.withValues(alpha: 0.18), 1),
  );
  canvas.drawLine(
    const Offset(84, 395),
    const Offset(84, 410),
    CabinPaint.stroke(palette.woodDark.withValues(alpha: 0.35), 1.4),
  );

  // 书堆与杯子。
  canvas.drawRect(
    const Rect.fromLTWH(108, 400, 26, 6),
    CabinPaint.fill(palette.yellow),
  );
  canvas.drawRect(
    const Rect.fromLTWH(110, 394, 23, 6),
    CabinPaint.fill(palette.sage),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(136, 392, 7, 10),
      const Radius.circular(2),
    ),
    CabinPaint.fill(palette.cream),
  );

  // 台灯（灯罩 + 暖光）。
  canvas.drawLine(
    const Offset(56, 412),
    const Offset(58, 384),
    CabinPaint.stroke(palette.brass, 2.6),
  );
  canvas.drawPath(
    CabinPaint.polygon(const <Offset>[
      Offset(58, 372),
      Offset(66, 386),
      Offset(50, 386),
    ]),
    CabinPaint.fill(palette.yellow),
  );
  canvas.drawCircle(
    const Offset(58, 382),
    26,
    CabinPaint.glow(palette.lampGlow, 14),
  );

  // 椅子（在书桌右侧）。
  canvas.drawRect(
    const Rect.fromLTWH(154, 444, 22, 6),
    CabinPaint.fill(palette.coral),
  );
  canvas.drawRect(
    const Rect.fromLTWH(168, 420, 6, 26),
    CabinPaint.fill(palette.coral),
  );
  for (final double x in <double>[156, 170]) {
    canvas.drawRect(
      Rect.fromLTWH(x, 450, 3, 40),
      CabinPaint.fill(palette.woodDark),
    );
  }
  canvas.restore();
}

void _sofa(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  final double lift = ctx.liftOf(CabinObjectId.sofa);
  canvas.save();
  canvas.translate(0, -lift);
  _shadow(canvas, const Offset(298, 492), 104, 18);

  // 木框与扶手。
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(256, 476, 88, 15),
      const Radius.circular(4),
    ),
    CabinPaint.fill(palette.woodMain),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(250, 452, 10, 40),
      const Radius.circular(4),
    ),
    CabinPaint.fill(palette.woodMain),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(340, 452, 10, 40),
      const Radius.circular(4),
    ),
    CabinPaint.fill(palette.woodMain),
  );

  // 靠背（三块鼠尾草靠垫）。
  for (int i = 0; i < 3; i++) {
    final Rect cushion = Rect.fromLTWH(260 + i * 26, 440, 26, 30);
    canvas.drawRRect(
      RRect.fromRectAndRadius(cushion, const Radius.circular(6)),
      CabinPaint.fill(palette.sageLight),
    );
  }

  // 坐垫。
  for (int i = 0; i < 3; i++) {
    final Rect seat = Rect.fromLTWH(260 + i * 26, 466, 26, 16);
    canvas.drawRRect(
      RRect.fromRectAndRadius(seat, const Radius.circular(5)),
      CabinPaint.fill(palette.cream),
    );
  }

  // 珊瑚色毯子与黄色抱枕。
  canvas.drawPath(
    CabinPaint.polygon(const <Offset>[
      Offset(268, 462),
      Offset(298, 462),
      Offset(294, 488),
      Offset(262, 486),
    ]),
    CabinPaint.fill(palette.coral),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(324, 450, 16, 14),
      const Radius.circular(4),
    ),
    CabinPaint.fill(palette.yellow),
  );
  canvas.restore();
}

void _fireplace(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  final double lift = ctx.liftOf(CabinObjectId.fireplace);
  final Offset baseNear = CabinLayout.rightBase(0.78);
  final Offset baseFar = CabinLayout.rightBase(1);

  canvas.save();
  canvas.translate(0, -lift);
  _shadow(canvas, baseNear.translate(22, 18), 70, 16);

  // 石砌炉膛。
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(baseNear.dx - 12, baseNear.dy + 8, 56, 10),
      const Radius.circular(3),
    ),
    CabinPaint.fill(palette.stone),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(baseNear.dx - 8, baseNear.dy - 42, 10, 50),
      const Radius.circular(3),
    ),
    CabinPaint.fill(palette.stone),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(baseFar.dx - 14, baseFar.dy - 40, 10, 48),
      const Radius.circular(3),
    ),
    CabinPaint.fill(palette.stone),
  );
  final Rect hearth = Rect.fromLTWH(baseNear.dx - 2, baseNear.dy - 40, 30, 46);
  canvas.drawRect(
    hearth,
    CabinPaint.fill(
      palette.ink.withValues(alpha: palette.isNight ? 0.55 : 0.32),
    ),
  );

  // 烟囱与炉罩。
  final double topY = baseNear.dy - 158;
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      Offset(baseNear.dx - 10, baseNear.dy - 88),
      Offset(baseFar.dx - 6, baseFar.dy - 86),
      Offset(baseFar.dx - 14, topY),
      Offset(baseNear.dx + 2, topY),
    ]),
    CabinPaint.fill(palette.stone.withValues(alpha: 0.94)),
  );
  canvas.drawRect(
    Rect.fromLTWH(baseNear.dx + 8, topY - 26, 14, 30),
    CabinPaint.fill(palette.stone),
  );

  // 壁炉台。
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(baseNear.dx - 14, baseNear.dy - 96, 58, 7),
      const Radius.circular(2),
    ),
    CabinPaint.fill(palette.woodMain),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(baseNear.dx - 14, baseNear.dy - 89, 58, 3),
      const Radius.circular(2),
    ),
    CabinPaint.fill(palette.woodDark.withValues(alpha: 0.5)),
  );

  // 柴火。
  for (int i = 0; i < 2; i++) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(baseNear.dx + 2, baseNear.dy - 14 + i * 8, 24, 5),
        const Radius.circular(2.5),
      ),
      CabinPaint.fill(palette.woodDark),
    );
  }

  // 火焰：高度与宽度随 fireLevel 变化，高画质时闪烁。
  final double flameScale = 0.78 + ctx.stats.fireLevel * 0.18;
  final double flicker = ctx.animate
      ? 1 + math.sin(ctx.elapsed * (5.2 + ctx.stats.fireLevel)) * 0.08
      : 1;
  final Offset flameBase = Offset(baseNear.dx + 13, baseNear.dy - 16);
  canvas.drawCircle(
    flameBase.translate(0, -12),
    30,
    CabinPaint.glow(palette.fireGlow, 16),
  );
  _flame(
    canvas,
    flameBase,
    15 * flameScale * flicker,
    38 * flameScale * flicker,
    palette.coral,
  );
  _flame(
    canvas,
    flameBase.translate(1, -2),
    7.5 * flameScale,
    24 * flameScale * flicker,
    palette.yellow,
  );

  // 壁炉台上的小奖杯。
  canvas.drawRect(
    Rect.fromLTWH(baseNear.dx - 2, baseNear.dy - 112, 10, 10),
    CabinPaint.fill(palette.brass),
  );
  canvas.drawRect(
    Rect.fromLTWH(baseNear.dx + 1, baseNear.dy - 116, 4, 6),
    CabinPaint.fill(palette.brass),
  );
  canvas.restore();
}

void _flame(
  Canvas canvas,
  Offset base,
  double halfWidth,
  double height,
  Color color,
) {
  final Path path = Path()
    ..moveTo(base.dx, base.dy)
    ..cubicTo(
      base.dx - halfWidth,
      base.dy - height * 0.35,
      base.dx - halfWidth * 0.55,
      base.dy - height * 0.78,
      base.dx,
      base.dy - height,
    )
    ..cubicTo(
      base.dx + halfWidth * 0.55,
      base.dy - height * 0.78,
      base.dx + halfWidth,
      base.dy - height * 0.35,
      base.dx,
      base.dy,
    )
    ..close();
  canvas.drawPath(path, CabinPaint.fill(color));
}

void _mapTable(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  final double lift = ctx.liftOf(CabinObjectId.maptable);
  canvas.save();
  canvas.translate(0, -lift);
  _shadow(canvas, const Offset(211, 554), 100, 18);

  // 桌腿。
  for (final Offset leg in <Offset>[
    const Offset(168, 524),
    const Offset(246, 524),
    const Offset(172, 546),
    const Offset(244, 546),
  ]) {
    canvas.drawRect(
      Rect.fromLTWH(leg.dx, leg.dy, 4, 30),
      CabinPaint.fill(palette.woodDark),
    );
  }
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(160, 514, 102, 14),
      const Radius.circular(4),
    ),
    CabinPaint.fill(palette.woodLight),
  );

  // 地图纸。
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(166, 496, 90, 22),
      const Radius.circular(2),
    ),
    CabinPaint.fill(const Color(0xFFF6EEDC)),
  );
  for (int i = 0; i < 3; i++) {
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(211, 507),
        width: 30 + i * 24,
        height: 12 + i * 7,
      ),
      CabinPaint.stroke(const Color(0x66826C4E), 1),
    );
  }
  final Path route = Path()
    ..moveTo(176, 512)
    ..lineTo(196, 504)
    ..lineTo(220, 508)
    ..lineTo(246, 499);
  canvas.drawPath(route, CabinPaint.stroke(palette.coral, 2.4));

  // 旗帜：min(5, max(2, completed+1))。
  for (int i = 0; i < ctx.stats.flagCount; i++) {
    final double x = 176 + i * 15.0;
    final double y = 500 + (i.isEven ? 0 : 3);
    canvas.drawLine(
      Offset(x, y),
      Offset(x, y - 13),
      CabinPaint.stroke(palette.ink, 1.4),
    );
    canvas.drawPath(
      CabinPaint.polygon(<Offset>[
        Offset(x, y - 13),
        Offset(x + 8, y - 10),
        Offset(x, y - 7),
      ]),
      CabinPaint.fill(palette.coral),
    );
  }

  // 罗盘。
  canvas.drawCircle(const Offset(244, 501), 6, CabinPaint.fill(palette.brass));
  canvas.drawCircle(
    const Offset(244, 501),
    4,
    CabinPaint.stroke(palette.ink.withValues(alpha: 0.45), 1),
  );
  canvas.restore();
}

void _postcardRack(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  final double lift = ctx.liftOf(CabinObjectId.postcardrack);
  canvas.save();
  canvas.translate(0, -lift);
  _shadow(canvas, const Offset(351, 584), 66, 14);

  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(324, 572, 54, 8),
      const Radius.circular(3),
    ),
    CabinPaint.fill(palette.woodDark),
  );
  for (final double x in <double>[328, 370]) {
    canvas.drawRect(
      Rect.fromLTWH(x, 500, 5, 76),
      CabinPaint.fill(palette.woodMain),
    );
  }
  for (int i = 0; i < 3; i++) {
    final double y = 512 + i * 22.0;
    canvas.drawLine(
      Offset(326, y),
      Offset(374, y),
      CabinPaint.stroke(palette.woodLight, 3.4),
    );
  }

  // 明信片：min(4, max(1, encounter))，逐张错位叠放。
  const List<Offset> slots = <Offset>[
    Offset(332, 514),
    Offset(354, 514),
    Offset(332, 538),
    Offset(354, 538),
  ];
  for (int i = 0; i < ctx.stats.postcardCount; i++) {
    final Offset slot = slots[i];
    canvas.save();
    canvas.translate(slot.dx, slot.dy);
    canvas.rotate(-0.14);
    const Rect card = Rect.fromLTWH(-9, -13, 18, 26);
    final Color sky = palette.photoSky[i % palette.photoSky.length];
    canvas.drawRRect(
      RRect.fromRectAndRadius(card, const Radius.circular(1.5)),
      CabinPaint.fill(palette.cream),
    );
    canvas.drawRect(
      card.deflate(2),
      Paint()
        ..shader = Gradient.linear(card.topCenter, card.bottomCenter, <Color>[
          sky,
          palette.cream,
        ]),
    );
    canvas.drawPath(
      CabinPaint.polygon(<Offset>[
        Offset(card.left + 2, card.bottom - 2),
        Offset(card.center.dx - 2, card.top + 9),
        Offset(card.center.dx + 3, card.bottom - 6),
      ]),
      CabinPaint.fill(palette.peakMid),
    );
    canvas.restore();
  }
  canvas.restore();
}

/// Lv.2 起：墙面三角旗（baseTier 视觉反馈）。
void _pennants(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  final List<Offset> anchors = <Offset>[
    CabinLayout.wallPoint(right: false, u: 0.7, v: 0.97),
    CabinLayout.wallPoint(right: true, u: 0.22, v: 0.97),
    CabinLayout.wallPoint(right: true, u: 0.46, v: 0.97),
  ];
  final Offset cordStart = CabinLayout.wallPoint(
    right: false,
    u: 0.62,
    v: 0.99,
  );
  final Offset cordEnd = CabinLayout.wallPoint(right: true, u: 0.52, v: 0.99);
  final Path cord = Path()
    ..moveTo(cordStart.dx, cordStart.dy)
    ..quadraticBezierTo(
      CabinLayout.backCorner.dx,
      CabinLayout.backCorner.dy - CabinLayout.wallHeight,
      cordEnd.dx,
      cordEnd.dy,
    );
  canvas.drawPath(
    cord,
    CabinPaint.stroke(palette.ink.withValues(alpha: 0.28), 1.4),
  );
  for (int i = 0; i < anchors.length; i++) {
    final Offset anchor = anchors[i];
    final Color color = <Color>[
      palette.coral,
      palette.sage,
      palette.yellow,
    ][i % 3];
    canvas.drawPath(
      CabinPaint.polygon(<Offset>[
        anchor,
        anchor + const Offset(9, 2),
        anchor + const Offset(4, 13),
      ]),
      CabinPaint.fill(color.withValues(alpha: 0.92)),
    );
  }
}

/// Lv.3：墙上多一幅「登顶图」。
void _summitFrame(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  final Offset anchor = CabinLayout.wallPoint(right: true, u: 0.9, v: 0.62);
  final Rect frame = Rect.fromCenter(center: anchor, width: 26, height: 30);
  canvas.drawRRect(
    RRect.fromRectAndRadius(frame.inflate(3), const Radius.circular(2)),
    CabinPaint.fill(palette.woodDark),
  );
  canvas.drawRect(frame.deflate(3), CabinPaint.fill(palette.cream));
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      frame.bottomLeft + const Offset(2, -2),
      frame.center.translate(-1, -2),
      frame.bottomRight + const Offset(-2, -2),
    ]),
    CabinPaint.fill(palette.peakBack),
  );
  canvas.drawCircle(
    frame.topRight.translate(-6, 6),
    2.5,
    CabinPaint.fill(palette.brass),
  );
}
