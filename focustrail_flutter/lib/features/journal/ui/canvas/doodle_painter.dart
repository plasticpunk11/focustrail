import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import '../../../../domain/models/journal_models.dart';
import 'journal_canvas_palette.dart';

/// DoodleAndStamp.tsx 的 SVG → Path 逐段直译（涂鸦/邮戳/蜡封/登机牌）。
/// 装饰色统一经 [JournalCanvasPalette.remapDecorative] 灰化。
class JournalDoodleGraphic extends StatelessWidget {
  const JournalDoodleGraphic({
    super.key,
    required this.kind,
    required this.color,
    required this.size,
  });

  final JournalDoodleKind kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (double w, double h) = _viewBoxOf(kind);
    return SizedBox(
      width: size,
      height: size * h / w,
      child: CustomPaint(
        painter: _DoodlePainter(kind: kind, color: color, viewBox: (w, h)),
      ),
    );
  }
}

(double, double) _viewBoxOf(JournalDoodleKind kind) => switch (kind) {
  JournalDoodleKind.boardingPass => (92, 60),
  JournalDoodleKind.daisy => (56, 56),
  JournalDoodleKind.waxSeal ||
  JournalDoodleKind.postPigeon ||
  JournalDoodleKind.starOrbit => (64, 64),
  JournalDoodleKind.arrow => (56, 36),
  _ => (48, 48),
};

class _DoodlePainter extends CustomPainter {
  const _DoodlePainter({
    required this.kind,
    required this.color,
    required this.viewBox,
  });

  final JournalDoodleKind kind;
  final Color color;
  final (double, double) viewBox;

  Color get _c => JournalCanvasPalette.remapDecorative(color);

  Color get _paperTone =>
      JournalCanvasPalette.remapDecorative(const Color(0xFFF8E7D2));

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / viewBox.$1;
    canvas.save();
    canvas.scale(scale);

    switch (kind) {
      case JournalDoodleKind.heart:
        _paintHeart(canvas);
        break;
      case JournalDoodleKind.star:
        _paintStar(canvas);
        break;
      case JournalDoodleKind.arrow:
        _paintArrow(canvas);
        break;
      case JournalDoodleKind.compass:
        _paintCompass(canvas);
        break;
      case JournalDoodleKind.spark:
        _paintSpark(canvas);
        break;
      case JournalDoodleKind.pin:
        _paintPin(canvas);
        break;
      case JournalDoodleKind.waxSeal:
        _paintWaxSeal(canvas);
        break;
      case JournalDoodleKind.boardingPass:
        _paintBoardingPass(canvas);
        break;
      case JournalDoodleKind.daisy:
        _paintDaisy(canvas);
        break;
      case JournalDoodleKind.postPigeon:
        _paintPostPigeon(canvas);
        break;
      case JournalDoodleKind.starOrbit:
        _paintStarOrbit(canvas);
        break;
    }

    canvas.restore();
  }

  void _stroke(
    Canvas canvas,
    Path path,
    double width, {
    double alpha = 1,
    bool round = true,
  }) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = _c.withValues(alpha: alpha)
      ..strokeCap = round ? StrokeCap.round : StrokeCap.butt
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  void _fill(Canvas canvas, Path path, double alpha, [Color? color]) {
    canvas.drawPath(
      path,
      Paint()..color = (color ?? _c).withValues(alpha: alpha),
    );
  }

  void _circle(
    Canvas canvas,
    double cx,
    double cy,
    double r, {
    double width = 0,
    double alpha = 1,
    Color? color,
    List<double>? dash,
  }) {
    if (width > 0) {
      final Paint paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = (color ?? _c).withValues(alpha: alpha);
      if (dash != null) {
        final Path circle = Path()
          ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
        canvas.drawPath(_dashPath(circle, dash), paint);
      } else {
        canvas.drawCircle(Offset(cx, cy), r, paint);
      }
    } else {
      canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()..color = (color ?? _c).withValues(alpha: alpha),
      );
    }
  }

  /// Canvas dashed path（JS dasharray 语义的简化直译）。
  Path _dashPath(Path source, List<double> dash) {
    final Path dest = Path();
    for (final PathMetric metric in source.computeMetrics()) {
      double dist = 0;
      bool draw = true;
      int i = 0;
      while (dist < metric.length) {
        final double len = dash[i % dash.length];
        if (draw) {
          dest.addPath(metric.extractPath(dist, dist + len), Offset.zero);
        }
        dist += len;
        draw = !draw;
        i++;
      }
    }
    return dest;
  }

  void _paintHeart(Canvas canvas) {
    final Path path = Path()
      ..moveTo(24, 41)
      ..cubicTo(24, 41, 7, 29.5, 7, 17.5)
      ..cubicTo(7, 11.8, 11.4, 7.5, 16.8, 7.5)
      ..cubicTo(20.3, 7.5, 23, 9.4, 24, 12.2)
      ..cubicTo(25, 9.4, 27.7, 7.5, 31.2, 7.5)
      ..cubicTo(36.6, 7.5, 41, 11.8, 41, 17.5)
      ..cubicTo(41, 29.5, 24, 41, 24, 41)
      ..close();
    _stroke(canvas, path, 2.8);
  }

  void _paintStar(Canvas canvas) {
    final Path path = Path()
      ..moveTo(24, 6)
      ..lineTo(29.2, 17.8)
      ..lineTo(42, 19.2)
      ..lineTo(32.4, 27.8)
      ..lineTo(35, 40.5)
      ..lineTo(24, 34)
      ..lineTo(13, 40.5)
      ..lineTo(15.6, 27.8)
      ..lineTo(6, 19.2)
      ..lineTo(18.8, 17.8)
      ..close();
    _stroke(canvas, path, 2.6);
  }

  void _paintArrow(Canvas canvas) {
    final Path body = Path()
      ..moveTo(4, 22)
      ..quadraticBezierTo(18, 6, 30, 18)
      // T = 上一控制点 (18,6) 对终点 (30,18) 的反射 → (42,30)
      ..quadraticBezierTo(42, 30, 50, 14);
    _stroke(canvas, body, 2.6);
    final Path head = Path()
      ..moveTo(43, 8)
      ..lineTo(51, 14)
      ..lineTo(44, 21);
    _stroke(canvas, head, 2.6);
  }

  void _paintCompass(Canvas canvas) {
    _circle(canvas, 24, 24, 18, width: 2.2, dash: const <double>[3, 2]);
    _fill(
      canvas,
      _polygon(const <Offset>[
        Offset(24, 10),
        Offset(28, 24),
        Offset(24, 21),
        Offset(20, 24),
      ]),
      1,
    );
    _stroke(
      canvas,
      _polygon(const <Offset>[
        Offset(24, 38),
        Offset(28, 24),
        Offset(24, 27),
        Offset(20, 24),
      ]),
      1.8,
    );
  }

  void _paintSpark(Canvas canvas) {
    final Path path = Path()
      ..moveTo(24, 5)
      ..quadraticBezierTo(24, 24, 43, 24)
      ..quadraticBezierTo(24, 24, 24, 43)
      ..quadraticBezierTo(24, 24, 5, 24)
      ..quadraticBezierTo(24, 24, 24, 5)
      ..close();
    _stroke(canvas, path, 2.4);
  }

  void _paintPin(Canvas canvas) {
    final Path path = Path()
      ..moveTo(24, 42)
      ..cubicTo(24, 42, 36, 29, 36, 19)
      ..arcToPoint(
        const Offset(12, 19),
        radius: const Radius.circular(12),
        largeArc: true,
        clockwise: false,
      )
      ..cubicTo(12, 29, 24, 42, 24, 42)
      ..close();
    _stroke(canvas, path, 2.5);
    _circle(canvas, 24, 19, 4);
  }

  void _paintWaxSeal(Canvas canvas) {
    final Path blob = Path()
      ..moveTo(32, 6)
      ..cubicTo(38, 6, 43, 9, 47, 12)
      ..cubicTo(52, 15, 57, 20, 57, 27)
      ..cubicTo(57, 34, 55, 40, 51, 46)
      ..cubicTo(47, 52, 40, 57, 32, 57)
      ..cubicTo(24, 57, 17, 53, 12, 47)
      ..cubicTo(8, 41, 7, 34, 8, 27)
      ..cubicTo(9, 19, 13, 14, 19, 10)
      ..cubicTo(23, 7, 27, 6, 32, 6)
      ..close();
    _fill(canvas, blob, 0.92);
    _circle(canvas, 32, 32, 18, width: 1.6, alpha: 0.85, color: _paperTone);
    _circle(
      canvas,
      32,
      32,
      14,
      width: 0.9,
      alpha: 0.7,
      color: _paperTone,
      dash: const <double>[2, 2],
    );
    final Path star = Path()
      ..moveTo(32, 21)
      ..lineTo(34.6, 28.2)
      ..lineTo(42.2, 28.6)
      ..lineTo(36.3, 33.4)
      ..lineTo(38.2, 40.8)
      ..lineTo(32, 36.6)
      ..lineTo(25.8, 40.8)
      ..lineTo(27.7, 33.4)
      ..lineTo(21.8, 28.6)
      ..lineTo(29.4, 28.2)
      ..close();
    _fill(canvas, star, 1, _paperTone);
  }

  void _paintBoardingPass(Canvas canvas) {
    final Color paper = JournalCanvasPalette.remapDecorative(
      const Color(0xFFFBF5EA),
    );
    final Color dark = JournalCanvasPalette.remapDecorative(
      const Color(0xFF7A7469),
    );
    final Path card = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(2, 4, 88, 52),
          const Radius.circular(5),
        ),
      );
    _fill(canvas, card, 1, paper);
    _stroke(canvas, card, 2);
    final Path divider = Path()
      ..moveTo(62, 6)
      ..lineTo(62, 54);
    _stroke(canvas, _dashPath(divider, const <double>[3, 3]), 1.4);
    final Path band = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(2, 4, 88, 12),
          const Radius.circular(3),
        ),
      );
    _fill(canvas, band, 1);
    _text(
      canvas,
      'BOARDING PASS',
      const Offset(10, 12.5),
      6.5,
      FontWeight.w700,
      1.2,
      paper.withValues(alpha: 0.9),
    );
    _text(
      canvas,
      'WND ✈ 2026',
      const Offset(10, 31),
      11,
      FontWeight.w800,
      1,
      _c,
    );
    _text(
      canvas,
      'SEAT 14A · WINDOW',
      const Offset(10, 45),
      6.5,
      FontWeight.w600,
      0,
      dark,
    );
    _text(
      canvas,
      'GATE',
      const Offset(77, 34),
      7.5,
      FontWeight.w700,
      0,
      _c,
      alignCenter: true,
    );
    _text(
      canvas,
      '08',
      const Offset(77, 45),
      10,
      FontWeight.w800,
      0,
      _c,
      alignCenter: true,
    );
  }

  void _paintDaisy(Canvas canvas) {
    final Color petal = JournalCanvasPalette.remapDecorative(
      const Color(0xFFFFFDF7),
    );
    final Color outline = JournalCanvasPalette.remapDecorative(
      const Color(0xFF5A5D54),
    );
    canvas.save();
    canvas.translate(28, 28);
    for (final double deg in const <double>[
      0,
      45,
      90,
      135,
      180,
      225,
      270,
      315,
    ]) {
      canvas.save();
      canvas.rotate(deg * math.pi / 180);
      final Rect rect = Rect.fromCenter(
        center: const Offset(0, -14),
        width: 9.2,
        height: 20,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..color = petal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = outline,
      );
      canvas.restore();
    }
    canvas.restore();
    _circle(canvas, 28, 28, 7.5, width: 1.4, color: outline);
    _circle(canvas, 28, 28, 7.5, color: _c);
    _circle(
      canvas,
      26,
      26,
      1.3,
      color: JournalCanvasPalette.remapDecorative(const Color(0xFFFFF3C4)),
    );
  }

  void _paintPostPigeon(Canvas canvas) {
    _circle(canvas, 32, 32, 26, width: 1.8, dash: const <double>[4, 2.5]);
    final Path bird = Path()
      ..moveTo(18, 36)
      ..cubicTo(21, 28, 28, 24, 34, 25)
      ..cubicTo(37, 22, 41, 18, 45, 19)
      ..cubicTo(44, 23, 45, 25, 48, 26)
      ..cubicTo(44, 28, 42, 32, 39, 36)
      ..cubicTo(35, 42, 26, 44, 18, 42)
      ..lineTo(14, 45)
      ..lineTo(18, 36)
      ..close();
    _stroke(canvas, bird, 2.2);
    final Path wing = Path()
      ..moveTo(26, 29)
      ..quadraticBezierTo(32, 20, 38, 24);
    _stroke(canvas, wing, 1.8);
    const Rect parcel = Rect.fromLTWH(33, 34, 13, 9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(parcel, const Radius.circular(1.2)),
      Paint()
        ..color = JournalCanvasPalette.remapDecorative(const Color(0xFFFBF2E4)),
    );
    _stroke(canvas, _rectPath(parcel), 1.5);
    final Path fold = Path()
      ..moveTo(33, 34)
      ..lineTo(39.5, 39)
      ..lineTo(46, 34);
    _stroke(canvas, fold, 1.3);
  }

  void _paintStarOrbit(Canvas canvas) {
    canvas.save();
    canvas.translate(32, 32);
    canvas.rotate(-24 * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 52, height: 22),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = _c,
    );
    canvas.restore();
    final Path star = Path()
      ..moveTo(32, 14)
      ..lineTo(35.2, 26.8)
      ..lineTo(48, 30)
      ..lineTo(35.2, 33.2)
      ..lineTo(32, 46)
      ..lineTo(28.8, 33.2)
      ..lineTo(16, 30)
      ..lineTo(28.8, 26.8)
      ..close();
    _fill(canvas, star, 0.9);
    _circle(
      canvas,
      51,
      19,
      3,
      color: JournalCanvasPalette.remapDecorative(const Color(0xFFC83E37)),
    );
    _circle(canvas, 14, 43, 2);
  }

  Path _polygon(List<Offset> points) {
    final Path path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    path.close();
    return path;
  }

  Path _rectPath(Rect rect) {
    return Path()..addRect(rect);
  }

  void _text(
    Canvas canvas,
    String text,
    Offset baselinePos,
    double fontSize,
    FontWeight weight,
    double letterSpacing,
    Color color, {
    bool alignCenter = false,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: weight,
          letterSpacing: letterSpacing,
          color: color,
          fontFamily: 'PlusJakartaSans',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    painter.layout();
    final double dx = alignCenter
        ? baselinePos.dx - painter.width / 2
        : baselinePos.dx;
    painter.paint(canvas, Offset(dx, baselinePos.dy - painter.height));
  }

  @override
  bool shouldRepaint(covariant _DoodlePainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}

/// StampGraphic.tsx 直译：旅行圆章（双圈 + 虚线圈 + 内圈 + 顶星 + 文字）。
class JournalStampGraphic extends StatelessWidget {
  const JournalStampGraphic({
    super.key,
    required this.mainText,
    required this.subText,
    required this.color,
    required this.size,
  });

  final String mainText;
  final String subText;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.85,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _StampPainter(
            mainText: mainText,
            subText: subText,
            color: JournalCanvasPalette.remapDecorative(color),
          ),
        ),
      ),
    );
  }
}

class _StampPainter extends CustomPainter {
  const _StampPainter({
    required this.mainText,
    required this.subText,
    required this.color,
  });

  final String mainText;
  final String subText;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / 110;
    canvas.save();
    canvas.scale(scale);

    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = color;

    canvas.drawCircle(const Offset(55, 55), 49, stroke..strokeWidth = 3.2);
    canvas.drawCircle(const Offset(55, 55), 42, stroke..strokeWidth = 1.2);
    canvas.drawCircle(
      const Offset(55, 55),
      27,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: 0.7),
    );

    final Path star = Path()
      ..moveTo(55, 24)
      ..lineTo(56.8, 29)
      ..lineTo(62, 29)
      ..lineTo(57.8, 32.2)
      ..lineTo(59.4, 37.2)
      ..lineTo(55, 34.2)
      ..lineTo(50.6, 37.2)
      ..lineTo(52.2, 32.2)
      ..lineTo(48, 29)
      ..lineTo(53.2, 29)
      ..close();
    canvas.drawPath(star, Paint()..color = color);

    _drawCentered(
      canvas,
      mainText,
      const Offset(55, 57),
      mainText.length > 7 ? 10.5 : 12.5,
      FontWeight.w800,
      1.6,
    );
    _drawCentered(
      canvas,
      '· $subText ·',
      const Offset(55, 71),
      8.5,
      FontWeight.w700,
      2,
    );

    canvas.restore();
  }

  void _drawCentered(
    Canvas canvas,
    String text,
    Offset center,
    double fontSize,
    FontWeight weight,
    double letterSpacing,
  ) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: weight,
          letterSpacing: letterSpacing,
          color: color,
          fontFamily: 'PlusJakartaSans',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    painter.layout();
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _StampPainter oldDelegate) =>
      oldDelegate.mainText != mainText ||
      oldDelegate.subText != subText ||
      oldDelegate.color != color;
}
