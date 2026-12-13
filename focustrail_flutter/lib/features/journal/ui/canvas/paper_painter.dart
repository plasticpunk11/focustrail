import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../../domain/models/journal_models.dart';
import 'journal_canvas_palette.dart';

/// 纸底 CustomPainter：index.css 10 纸底渐变/纹理参数逐条直译（黑白灰 token）。
class JournalPaperPainter extends CustomPainter {
  const JournalPaperPainter({required this.style});

  final JournalPaperStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final JournalPaperSpec spec = journalPaperSpec(style);

    canvas.drawRect(Offset.zero & size, Paint()..color = spec.background);

    if (spec.gridSpacing > 0) {
      final Paint gridPaint = Paint()..color = spec.gridColor;
      for (double x = 0; x <= size.width; x += spec.gridSpacing) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      }
      for (double y = 0; y <= size.height; y += spec.gridSpacing) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }

    if (spec.dotRadius > 0) {
      final Paint dotPaint = Paint()..color = spec.dotColor;
      for (double y = 0; y <= size.height; y += spec.dotSpacing) {
        for (double x = 0; x <= size.width; x += spec.dotSpacing) {
          canvas.drawCircle(Offset(x, y), spec.dotRadius, dotPaint);
        }
      }
    }

    if (spec.starRadius > 0) {
      final Paint starPaint = Paint()..color = spec.starColor;
      final Offset off = spec.starOffset;
      for (double y = off.dy; y <= size.height; y += spec.starSpacing) {
        for (double x = off.dx; x <= size.width; x += spec.starSpacing) {
          canvas.drawCircle(Offset(x, y), spec.starRadius, starPaint);
        }
      }
    }

    if (spec.lightBlob1 != null || spec.lightBlob2 != null) {
      void blob((Offset, double, Color)? blobSpec) {
        if (blobSpec == null) return;
        final (Offset rel, double radiusRel, Color color) = blobSpec;
        final Offset center = Offset(rel.dx * size.width, rel.dy * size.height);
        final Paint paint = Paint()
          ..shader = ui.Gradient.radial(center, radiusRel * size.width, <Color>[
            color,
            color.withValues(alpha: 0),
          ]);
        canvas.drawRect(Offset.zero & size, paint);
      }

      blob(spec.lightBlob1);
      blob(spec.lightBlob2);
    }

    if (spec.verticalGradient != null) {
      final Rect rect = Offset.zero & size;
      final Paint paint = Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomLeft,
          spec.verticalGradient!,
        );
      canvas.drawRect(rect, paint);
    }

    if (spec.letterLineHeight > 0) {
      final Paint linePaint = Paint()..color = spec.letterLineColor;
      for (
        double y = spec.letterLineHeight;
        y <= size.height;
        y += spec.letterLineHeight
      ) {
        canvas.drawLine(Offset(0, y - 1), Offset(size.width, y - 1), linePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant JournalPaperPainter oldDelegate) =>
      oldDelegate.style != style;
}

/// 笔迹层：pointsToSvgPath（quadratic 平滑）直译 + 荧光笔 multiply。
class JournalStrokesPainter extends CustomPainter {
  const JournalStrokesPainter({required this.strokes});

  final List<JournalBrushStroke> strokes;

  Path strokePath(List<JournalBrushPoint> points) {
    final Path path = Path();
    if (points.isEmpty) return path;
    if (points.length == 1) {
      path.moveTo(points[0].x, points[0].y);
      path.lineTo(points[0].x + 0.1, points[0].y + 0.1);
      return path;
    }
    path.moveTo(points[0].x, points[0].y);
    for (int i = 1; i < points.length - 1; i++) {
      final double midX = (points[i].x + points[i + 1].x) / 2;
      final double midY = (points[i].y + points[i + 1].y) / 2;
      path.quadraticBezierTo(points[i].x, points[i].y, midX, midY);
    }
    final JournalBrushPoint last = points.last;
    path.lineTo(last.x, last.y);
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final JournalBrushStroke stroke in strokes) {
      final bool highlighter = stroke.mode == JournalBrushMode.highlighter;
      final Paint paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = stroke.width
        ..color = JournalCanvasPalette.parseHex(
          stroke.color,
        ).withValues(alpha: highlighter ? 0.45 : 0.92)
        ..blendMode = highlighter ? BlendMode.multiply : BlendMode.srcOver;
      canvas.drawPath(strokePath(stroke.points), paint);
    }
  }

  @override
  bool shouldRepaint(covariant JournalStrokesPainter oldDelegate) =>
      oldDelegate.strokes != strokes;
}
