import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'passport_palette.dart';

/// 纸张底：底色 + 点阵/网格/渐变，纯 `CustomPaint`，不引入图片资源。
class PassportPaper extends StatelessWidget {
  const PassportPaper({
    super.key,
    required this.style,
    required this.child,
    this.borderRadius = 22,
    this.showBorder = true,
  });

  final PassportPaperStyle style;
  final Widget child;
  final double borderRadius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final PassportPaperSpec spec = passportPaperSpec(style);
    final BorderRadius radius = BorderRadius.circular(borderRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: spec.background,
        borderRadius: radius,
        border: showBorder ? Border.all(color: PassportPalette.hairline) : null,
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: PassportPalette.tornNoteShadow,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: CustomPaint(painter: PassportPaperPainter(style), child: child),
      ),
    );
  }
}

class PassportPaperPainter extends CustomPainter {
  const PassportPaperPainter(this.style);

  final PassportPaperStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final PassportPaperSpec spec = passportPaperSpec(style);
    final Rect rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = spec.background);

    final Color? dot = spec.dotColor;
    if (dot != null && spec.dotRadius > 0) {
      final Paint paint = Paint()..color = dot;
      for (double y = 0; y <= size.height; y += spec.dotSpacing) {
        for (double x = 0; x <= size.width; x += spec.dotSpacing) {
          canvas.drawCircle(Offset(x, y), spec.dotRadius, paint);
        }
      }
    }

    final Color? grid = spec.gridColor;
    if (grid != null && spec.gridSpacing > 0) {
      final Paint paint = Paint()
        ..color = grid
        ..strokeWidth = spec.gridWidth;
      for (double x = 0; x <= size.width; x += spec.gridSpacing) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      }
      for (double y = 0; y <= size.height; y += spec.gridSpacing) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    }

    final List<Color>? gradient = spec.verticalGradient;
    if (gradient != null && gradient.length >= 2) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradient,
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant PassportPaperPainter oldDelegate) =>
      oldDelegate.style != style;
}

/// 和纸胶带 4 种。
enum PassportTapeStyle { yellowDots, blueStripes, sageKraft, crimsonGingham }

class PassportTape extends StatelessWidget {
  const PassportTape({
    super.key,
    required this.style,
    this.width = 56,
    this.height = 15,
    this.angle = 0,
  });

  final PassportTapeStyle style;
  final double width;
  final double height;

  /// 弧度制旋转；0 表示水平。
  final double angle;

  @override
  Widget build(BuildContext context) {
    final Widget tape = SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: PassportTapePainter(style)),
    );
    if (angle == 0) return tape;
    return Transform.rotate(angle: angle, child: tape);
  }
}

class PassportTapePainter extends CustomPainter {
  const PassportTapePainter(this.style);

  final PassportTapeStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    switch (style) {
      case PassportTapeStyle.yellowDots:
        canvas.drawRect(rect, Paint()..color = const Color(0xE0EBC860));
        final Paint dot = Paint()..color = const Color(0xD9FFFFFF);
        // CSS 用 radial 2px/10px 的横向重复；这里铺满整条胶带。
        for (double y = 5; y <= size.height; y += 10) {
          for (double x = 5; x <= size.width; x += 10) {
            canvas.drawCircle(Offset(x, y), 2, dot);
          }
        }
        break;
      case PassportTapeStyle.blueStripes:
        canvas.drawRect(rect, Paint()..color = const Color(0xE0A4CBE0));
        final Paint stripe = Paint()
          ..color = const Color(0x73FFFFFF)
          ..strokeWidth = 4;
        final double span = size.width + size.height;
        for (double t = -size.height; t < span; t += 8) {
          canvas.drawLine(
            Offset(t, 0),
            Offset(t + size.height, size.height),
            stripe,
          );
        }
        break;
      case PassportTapeStyle.sageKraft:
        canvas.drawRect(rect, Paint()..color = const Color(0xDBADC2AE));
        final Paint line = Paint()
          ..color = const Color(0x2EFFFFFF)
          ..strokeWidth = 2;
        for (double x = 2; x < size.width; x += 6) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
        }
        break;
      case PassportTapeStyle.crimsonGingham:
        canvas.drawRect(rect, Paint()..color = const Color(0xD6D6726C));
        final Paint cell = Paint()..color = const Color(0x42FFFFFF);
        const double unit = 4;
        for (double y = 0; y < size.height; y += unit) {
          for (double x = 0; x < size.width; x += unit) {
            final int col = (x / unit).floor();
            final int row = (y / unit).floor();
            if ((col + row).isEven) {
              canvas.drawRect(Rect.fromLTWH(x, y, unit, unit), cell);
            }
          }
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant PassportTapePainter oldDelegate) =>
      oldDelegate.style != style;
}

/// 撕纸边：目标 CSS `clip-path` 多边形归一化点集直译。
class TornNoteClipper extends CustomClipper<Path> {
  const TornNoteClipper();

  static const List<Offset> _points = <Offset>[
    Offset(0, 6),
    Offset(4, 0),
    Offset(9, 7),
    Offset(15, 1),
    Offset(21, 6),
    Offset(27, 0),
    Offset(34, 5),
    Offset(41, 1),
    Offset(48, 6),
    Offset(55, 0),
    Offset(62, 5),
    Offset(69, 1),
    Offset(76, 6),
    Offset(83, 0),
    Offset(90, 5),
    Offset(95, 1),
    Offset(100, 6),
    Offset(98, 22),
    Offset(100, 38),
    Offset(97, 55),
    Offset(100, 72),
    Offset(98, 92),
    Offset(94, 99),
    Offset(87, 94),
    Offset(80, 100),
    Offset(72, 95),
    Offset(65, 99),
    Offset(57, 94),
    Offset(49, 100),
    Offset(41, 95),
    Offset(34, 99),
    Offset(26, 94),
    Offset(18, 100),
    Offset(10, 95),
    Offset(3, 99),
    Offset(0, 93),
    Offset(2, 76),
    Offset(0, 58),
    Offset(2, 40),
    Offset(0, 22),
  ];

  @override
  Path getClip(Size size) {
    final Path path = Path();
    for (int i = 0; i < _points.length; i += 1) {
      final Offset p = _points[i];
      final Offset scaled = Offset(
        p.dx / 100 * size.width,
        p.dy / 100 * size.height,
      );
      if (i == 0) {
        path.moveTo(scaled.dx, scaled.dy);
      } else {
        path.lineTo(scaled.dx, scaled.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldReclip(covariant TornNoteClipper oldClipper) => false;
}

class DashedDivider extends StatelessWidget {
  const DashedDivider({
    super.key,
    this.color = PassportPalette.hairline,
    this.height = 1,
    this.dash = 4,
    this.gap = 3,
  });

  final Color color;
  final double height;
  final double dash;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _DashedDividerPainter(
          color: color,
          dash: dash,
          gap: gap,
          thickness: height,
        ),
      ),
    );
  }
}

class _DashedDividerPainter extends CustomPainter {
  const _DashedDividerPainter({
    required this.color,
    required this.dash,
    required this.gap,
    required this.thickness,
  });

  final Color color;
  final double dash;
  final double gap;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = thickness;
    final double y = thickness / 2;
    for (double x = 0; x < size.width; x += dash + gap) {
      final double end = math.min(x + dash, size.width);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedDividerPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dash != dash ||
      oldDelegate.gap != gap ||
      oldDelegate.thickness != thickness;
}

/// 成就页暖色涂鸦：不经过 `JournalCanvasPalette` 的灰化映射。
enum PassportDoodleKind { compass, star, spark, pin }

class PassportDoodle extends StatelessWidget {
  const PassportDoodle({
    super.key,
    required this.kind,
    required this.color,
    this.size = 18,
  });

  final PassportDoodleKind kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _PassportDoodlePainter(kind, color)),
    );
  }
}

class _PassportDoodlePainter extends CustomPainter {
  const _PassportDoodlePainter(this.kind, this.color);

  final PassportDoodleKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double unit = size.shortestSide / 24;
    canvas.save();
    canvas.scale(unit);
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    final Paint fill = Paint()..color = color;
    switch (kind) {
      case PassportDoodleKind.compass:
        canvas.drawCircle(const Offset(12, 12), 8.4, stroke);
        canvas.drawPath(
          Path()
            ..moveTo(12, 5)
            ..lineTo(14.2, 12)
            ..lineTo(12, 19)
            ..lineTo(9.8, 12)
            ..close(),
          fill,
        );
        canvas.drawCircle(
          const Offset(12, 12),
          1.4,
          Paint()..color = const Color(0xFFFFFFFF),
        );
        break;
      case PassportDoodleKind.star:
        canvas.drawPath(_starPath(12, 12, 8.6, 3.9), fill);
        break;
      case PassportDoodleKind.spark:
        canvas.drawPath(
          Path()
            ..moveTo(12, 3)
            ..quadraticBezierTo(12.9, 11.1, 21, 12)
            ..quadraticBezierTo(12.9, 12.9, 12, 21)
            ..quadraticBezierTo(11.1, 12.9, 3, 12)
            ..quadraticBezierTo(11.1, 11.1, 12, 3)
            ..close(),
          fill,
        );
        canvas.drawCircle(const Offset(19, 5), 1.3, fill);
        break;
      case PassportDoodleKind.pin:
        canvas.drawPath(
          Path()
            ..moveTo(12, 3.2)
            ..cubicTo(7.6, 3.2, 4.6, 6.4, 4.6, 10.3)
            ..cubicTo(4.6, 15.4, 12, 21.2, 12, 21.2)
            ..cubicTo(12, 21.2, 19.4, 15.4, 19.4, 10.3)
            ..cubicTo(19.4, 6.4, 16.4, 3.2, 12, 3.2)
            ..close(),
          stroke,
        );
        canvas.drawCircle(const Offset(12, 10.2), 2.5, fill);
        break;
    }
    canvas.restore();
  }

  Path _starPath(double cx, double cy, double outer, double inner) {
    final Path path = Path();
    for (int i = 0; i < 10; i += 1) {
      final double radius = i.isEven ? outer : inner;
      final double angle = -math.pi / 2 + i * math.pi / 5;
      final Offset point = Offset(
        cx + math.cos(angle) * radius,
        cy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _PassportDoodlePainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}
