part of 'journal_element_views.dart';

class _Tape extends StatelessWidget {
  const _Tape({
    required this.style,
    required this.width,
    required this.height,
    required this.angle,
    this.opacity = 1,
  });

  final JournalTapeStyle style;
  final double width;
  final double height;
  final double angle;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Transform.rotate(
        angle: angle * math.pi / 180,
        child: CustomPaint(
          size: Size(width, height),
          painter: _TapePainter(style),
        ),
      ),
    );
  }
}

class _TapePainter extends CustomPainter {
  const _TapePainter(this.style);

  final JournalTapeStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final Color base = JournalCanvasPalette.tapeBase(style);
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final Paint white = Paint()..color = const Color(0xD9FFFFFF);

    switch (style) {
      case JournalTapeStyle.yellowDots:
        for (double y = 5; y < size.height; y += 10) {
          for (double x = 5; x < size.width; x += 10) {
            canvas.drawCircle(Offset(x, y), 2, white);
          }
        }
        break;
      case JournalTapeStyle.blueStripes:
        canvas.save();
        canvas.translate(size.width / 2, size.height / 2);
        canvas.rotate(-45 * math.pi / 180);
        for (double x = -size.height * 2; x < size.width * 2; x += 8) {
          canvas.drawRect(
            Rect.fromLTWH(x, -size.height, 4, size.height * 4),
            white,
          );
        }
        canvas.restore();
        break;
      case JournalTapeStyle.sageKraft:
        for (double x = 0; x < size.width; x += 6) {
          canvas.drawRect(
            Rect.fromLTWH(x, 0, 2, size.height),
            (Paint()..color = const Color(0x2EFFFFFF)),
          );
        }
        break;
      case JournalTapeStyle.crimsonGingham:
        for (double x = 0; x < size.width; x += 8) {
          canvas.drawRect(
            Rect.fromLTWH(x, 0, 4, size.height),
            (Paint()..color = const Color(0x42FFFFFF)),
          );
        }
        for (double y = 0; y < size.height; y += 8) {
          canvas.drawRect(
            Rect.fromLTWH(0, y, size.width, 4),
            (Paint()..color = const Color(0x42FFFFFF)),
          );
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _TapePainter oldDelegate) =>
      oldDelegate.style != style;
}

/// AIR MAIL 邮戳小标（postcard 右上角）。
class _AirMailMark extends StatelessWidget {
  const _AirMailMark();

  @override
  Widget build(BuildContext context) {
    final Color mark = JournalCanvasPalette.remapDecorative(
      const Color(0xFF9E3A33),
    );
    return Opacity(
      opacity: 0.7,
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 34,
            height: 20,
            child: CustomPaint(painter: _WavyPostmarkPainter(mark)),
          ),
          Container(
            width: 28,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(
                color: mark.withValues(alpha: 0.7),
                style: BorderStyle.solid,
              ),
              color: const Color(0xFFF6ECE3),
            ),
            child: Text(
              'AIR\nMAIL',
              textAlign: TextAlign.center,
              style: _journalTextStyle(
                fontSize: 7,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                height: 1.4,
                color: mark,
                fontFamily: 'PlusJakartaSans',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WavyPostmarkPainter extends CustomPainter {
  const _WavyPostmarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    for (final double y in const <double>[5, 11, 17]) {
      final Path path = Path()
        ..moveTo(2, y)
        ..quadraticBezierTo(9, y - 4, 16, y)
        ..quadraticBezierTo(23, y + 4, 30, y);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WavyPostmarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// 金属圆夹（round-clip 顶部别针）。
class _BinderClipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Color gold = JournalCanvasPalette.remapDecorative(
      const Color(0xFFD6B26B),
    );
    final Color goldDark = JournalCanvasPalette.remapDecorative(
      const Color(0xFFB59148),
    );
    final Paint paint = Paint()..color = gold;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5, 7, 24, 11),
        const Radius.circular(2),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5, 7, 24, 11),
        const Radius.circular(2),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = goldDark,
    );
    final Path hook = Path()
      ..moveTo(12, 8)
      ..lineTo(12, 3.5)
      ..arcToPoint(
        const Offset(14, 1.5),
        radius: const Radius.circular(2),
        clockwise: true,
      )
      ..lineTo(20, 1.5)
      ..arcToPoint(
        const Offset(22, 3.5),
        radius: const Radius.circular(2),
        clockwise: true,
      )
      ..lineTo(22, 8);
    canvas.drawPath(
      hook,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = goldDark,
    );
  }

  @override
  bool shouldRepaint(covariant _BinderClipPainter oldDelegate) => false;
}

/// die-cut 剪纸轮廓（源 clip-path polygon 直译）。
class _DieCutClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const List<Offset> rel = <Offset>[
      Offset(0.02, 0.18),
      Offset(0.14, 0.14),
      Offset(0.25, 0.04),
      Offset(0.38, 0.12),
      Offset(0.49, 0.02),
      Offset(0.62, 0.11),
      Offset(0.74, 0.03),
      Offset(0.88, 0.16),
      Offset(0.98, 0.24),
      Offset(0.99, 0.88),
      Offset(0.85, 0.96),
      Offset(0.68, 0.93),
      Offset(0.52, 0.98),
      Offset(0.35, 0.93),
      Offset(0.17, 0.97),
      Offset(0.02, 0.89),
    ];
    final Path path = Path()
      ..moveTo(rel.first.dx * size.width, rel.first.dy * size.height);
    for (int i = 1; i < rel.length; i++) {
      path.lineTo(rel[i].dx * size.width, rel[i].dy * size.height);
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _DieCutClipper oldClipper) => false;
}

/// 撕纸边（torn-note-edge clip-path polygon 直译，作为前景底色遮罩）。
class _TornEdgePainter extends CustomPainter {
  static const List<Offset> _kPolygon = <Offset>[
    Offset(0.00, 0.06),
    Offset(0.04, 0.00),
    Offset(0.09, 0.07),
    Offset(0.15, 0.01),
    Offset(0.21, 0.06),
    Offset(0.27, 0.00),
    Offset(0.34, 0.05),
    Offset(0.41, 0.01),
    Offset(0.48, 0.06),
    Offset(0.55, 0.00),
    Offset(0.62, 0.05),
    Offset(0.69, 0.01),
    Offset(0.76, 0.06),
    Offset(0.83, 0.00),
    Offset(0.90, 0.05),
    Offset(0.95, 0.01),
    Offset(1.00, 0.06),
    Offset(0.98, 0.22),
    Offset(1.00, 0.38),
    Offset(0.97, 0.55),
    Offset(1.00, 0.72),
    Offset(0.98, 0.92),
    Offset(0.94, 0.99),
    Offset(0.87, 0.94),
    Offset(0.80, 1.00),
    Offset(0.72, 0.95),
    Offset(0.65, 0.99),
    Offset(0.57, 0.94),
    Offset(0.49, 1.00),
    Offset(0.41, 0.95),
    Offset(0.34, 0.99),
    Offset(0.26, 0.94),
    Offset(0.18, 1.00),
    Offset(0.10, 0.95),
    Offset(0.03, 0.99),
    Offset(0.00, 0.93),
    Offset(0.02, 0.76),
    Offset(0.00, 0.58),
    Offset(0.02, 0.40),
    Offset(0.00, 0.22),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..moveTo(
        _kPolygon.first.dx * size.width,
        _kPolygon.first.dy * size.height,
      );
    for (int i = 1; i < _kPolygon.length; i++) {
      path.lineTo(_kPolygon[i].dx * size.width, _kPolygon[i].dy * size.height);
    }
    path.close();
    // 底色由 child Container 提供整块，撕纸缺口通过反向填充页底色实现：
    // 用 clear blend 抠掉多边形外的区域（画布隔离在元素层）。
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFCFBF7),
    );
    canvas.drawPath(
      path,
      Paint()
        ..blendMode = BlendMode.clear
        ..color = const Color(0x00000000),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TornEdgePainter oldDelegate) => false;
}

/// RouteMapCard.tsx 直译（等高线/白线/城镇/虚线路线/编号站/里程注记）。
class _RouteMapPainter extends CustomPainter {
  const _RouteMapPainter(this.element, this.trip);

  final JournalMapElement element;
  final TripData trip;

  @override
  void paint(Canvas canvas, Size size) {
    final double sx = size.width / 380;
    final double sy = size.height / 210;
    final List<JournalRouteStop> stops = trip.routeStops;
    final List<JournalMapTown> towns = trip.mapTowns;

    Color tone(String hex) => JournalCanvasPalette.remapDecorative(
      JournalCanvasPalette.parseHex(hex),
    );

    final Color bgTone = tone(switch (trip.mapTerrain) {
      TripMapTerrain.alpine => '#E7E4D8',
      TripMapTerrain.riverHills => '#ECE6DA',
      TripMapTerrain.coastalCliffs => '#E2E7EA',
    });
    final Color ridge = tone(switch (trip.mapTerrain) {
      TripMapTerrain.alpine => '#D6D2C3',
      TripMapTerrain.riverHills => '#D8D4C5',
      TripMapTerrain.coastalCliffs => '#CDD6DC',
    });

    canvas.drawRect(Offset.zero & size, Paint()..color = bgTone);

    // 等高线两条。
    final Path ridge1 = Path()
      ..moveTo(-10 * sx, 55 * sy)
      ..quadraticBezierTo(65 * sx, 25 * sy, 140 * sx, 62 * sy)
      ..quadraticBezierTo(215 * sx, 35 * sy, 290 * sx, 48 * sy)
      ..quadraticBezierTo(345 * sx, 62 * sy, 395 * sx, 72 * sy)
      ..lineTo(395 * sx, 215 * sy)
      ..lineTo(-10 * sx, 215 * sy)
      ..close();
    canvas.drawPath(ridge1, Paint()..color = ridge.withValues(alpha: 0.45));
    final Path ridge2 = Path()
      ..moveTo(-10 * sx, 120 * sy)
      ..quadraticBezierTo(95 * sx, 88 * sy, 180 * sx, 126 * sy)
      ..quadraticBezierTo(290 * sx, 160 * sy, 395 * sx, 110 * sy)
      ..lineTo(395 * sx, 215 * sy)
      ..lineTo(-10 * sx, 215 * sy)
      ..close();
    canvas.drawPath(ridge2, Paint()..color = ridge.withValues(alpha: 0.35));

    // 公路/河流白线。
    final Paint whiteLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xA6FFFFFF);
    canvas.drawPath(
      Path()
        ..moveTo(15 * sx, 165 * sy)
        ..cubicTo(85 * sx, 130 * sy, 145 * sx, 145 * sy, 225 * sx, 118 * sy)
        ..cubicTo(280 * sx, 98 * sy, 325 * sx, 128 * sy, 370 * sx, 112 * sy),
      whiteLine,
    );
    final Paint whiteLine2 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = const Color(0x8CFFFFFF);
    canvas.drawPath(
      Path()
        ..moveTo(48 * sx, 18 * sy)
        ..cubicTo(68 * sx, 72 * sy, 112 * sx, 110 * sy, 145 * sx, 190 * sy),
      whiteLine2,
    );

    // 城镇点。
    for (final JournalMapTown town in towns) {
      final Offset pos = Offset(town.x * 3.8 * sx, town.y * 2.1 * sy);
      canvas.drawCircle(pos, 1.8, Paint()..color = const Color(0xB38D8B82));
      _label(
        canvas,
        town.name,
        pos + const Offset(5, 3),
        9,
        FontWeight.w400,
        const Color(0xFF7A786E),
        anchorStart: true,
      );
    }

    // 虚线路线（stops>=3 时按源公式）。
    if (stops.length >= 3) {
      final Path route = Path()
        ..moveTo(stops[0].x * 3.8 * sx, stops[0].y * 2.1 * sy)
        ..quadraticBezierTo(
          (stops[0].x + stops[1].x) / 2 * 3.8 * sx,
          (stops[0].y + 10) * 2.1 * sy,
          stops[1].x * 3.8 * sx,
          stops[1].y * 2.1 * sy,
        )
        ..moveTo(stops[0].x * 3.8 * sx, stops[0].y * 2.1 * sy)
        ..quadraticBezierTo(
          stops[2].x * 0.65 * 3.8 * sx,
          (stops[0].y - 4) * 2.1 * sy,
          stops[2].x * 3.8 * sx,
          stops[2].y * 2.1 * sy,
        );
      canvas.drawPath(
        route,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = const Color(0xFF3A3A38)
          ..strokeCap = StrokeCap.round,
      );
    }

    // 黑色方向箭头。
    final Paint arrowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF272724);
    canvas.drawPath(
      Path()
        ..moveTo(294 * sx, 86 * sy)
        ..quadraticBezierTo(312 * sx, 72 * sy, 332 * sx, 88 * sy),
      arrowPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(326 * sx, 89 * sy)
        ..lineTo(333 * sx, 89 * sy)
        ..lineTo(331 * sx, 82 * sy),
      arrowPaint,
    );

    // 编号站。
    for (final JournalRouteStop stop in stops) {
      final Offset pos = Offset(stop.x * 3.8 * sx, stop.y * 2.1 * sy);
      canvas.drawCircle(pos, 8.5, Paint()..color = const Color(0xFF3A3A38));
      canvas.drawCircle(
        pos,
        8.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0xFFFFFFFF),
      );
      _label(
        canvas,
        '${stop.num}',
        pos + const Offset(0, 3.5),
        9.5,
        FontWeight.w700,
        const Color(0xFFFFFFFF),
        anchorStart: false,
      );
      final bool right = stop.x > 75;
      final bool left = stop.x < 26;
      final double labelY = stop.labelSide == 'top' ? pos.dy - 14 : pos.dy + 19;
      final Offset labelPos = Offset(
        right ? pos.dx + 8 : (left ? pos.dx - 6 : pos.dx),
        labelY,
      );
      _label(
        canvas,
        stop.name,
        labelPos,
        10.5,
        FontWeight.w600,
        const Color(0xFF222522),
        anchorStart: left,
        anchorCenter: !right && !left,
      );
    }

    // 左下里程注记。
    _label(
      canvas,
      trip.routeDistance,
      Offset(18 * sx, 194 * sy),
      8.5,
      FontWeight.w400,
      const Color(0xFF8A887F),
      anchorStart: true,
    );
  }

  void _label(
    Canvas canvas,
    String text,
    Offset pos,
    double fontSize,
    FontWeight weight,
    Color color, {
    bool anchorStart = false,
    bool anchorCenter = false,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: _journalTextStyle(
          fontSize: fontSize,
          fontWeight: weight,
          color: color,
          fontFamily: 'PlusJakartaSans',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    painter.layout();
    double dx = pos.dx;
    if (anchorCenter) {
      dx -= painter.width / 2;
    } else if (!anchorStart) {
      dx -= painter.width / 2;
    }
    painter.paint(canvas, Offset(dx, pos.dy - painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _RouteMapPainter oldDelegate) =>
      oldDelegate.element != element || oldDelegate.trip != trip;
}
