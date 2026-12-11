import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import '../theme/design_tokens.dart';

/// 虚线圆角容器（出发抽屉邀请入口、等待厅空位卡片）。
class DashedRoundedBox extends StatelessWidget {
  const DashedRoundedBox({
    super.key,
    required this.child,
    this.radius = 14,
    this.color,
    this.strokeWidth = 1.2,
    this.dash = 5,
    this.gap = 4,
    this.fill,
    this.padding,
  });

  final Widget child;
  final double radius;
  final Color? color;
  final double strokeWidth;
  final double dash;
  final double gap;
  final Color? fill;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return CustomPaint(
      foregroundPainter: _DashedBorderPainter(
        color: color ?? tokens.hairline,
        radius: radius,
        strokeWidth: strokeWidth,
        dash: dash,
        gap: gap,
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dash,
    required this.gap,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(radius),
        ),
      );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dash != dash ||
      oldDelegate.gap != gap;
}
