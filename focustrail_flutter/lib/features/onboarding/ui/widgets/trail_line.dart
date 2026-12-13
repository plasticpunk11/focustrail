import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

/// 由归一化控制点（0..1）生成平滑的三次贝塞尔路径。
///
/// 引导页里的路线都是「一条会生长的线」，控制点用 0..1 表示，绘制时按
/// 实际尺寸缩放，因此同一组点可以同时用在封面、照片叠层与隐私页。
Path onbSmoothPath(List<Offset> points, Size size) {
  final List<Offset> scaled = <Offset>[
    for (final Offset point in points)
      Offset(point.dx * size.width, point.dy * size.height),
  ];
  final Path path = Path()..moveTo(scaled.first.dx, scaled.first.dy);
  for (int i = 0; i < scaled.length - 1; i += 1) {
    final Offset previous = i == 0 ? scaled[i] : scaled[i - 1];
    final Offset current = scaled[i];
    final Offset next = scaled[i + 1];
    final Offset after = i + 2 < scaled.length ? scaled[i + 2] : scaled[i + 1];
    final Offset control1 = current + (next - previous) / 6;
    final Offset control2 = next - (after - current) / 6;
    path.cubicTo(
      control1.dx,
      control1.dy,
      control2.dx,
      control2.dy,
      next.dx,
      next.dy,
    );
  }
  return path;
}

/// 一条会随进度生长的手绘路线。
///
/// [progress] 0→1 决定线画到哪；[head] 在末端画旅者点，[headPulse] 给它
/// 一圈扩散的呼吸环；[dashed] 用于隐私页「没有定位点」的虚线。
class TrailLine extends StatelessWidget {
  const TrailLine({
    super.key,
    required this.points,
    required this.progress,
    required this.color,
    this.strokeWidth = 1.3,
    this.opacity = 1,
    this.head = false,
    this.headPulse,
    this.milestones = const <Offset>[],
    this.dashed = false,
    this.dashLength = 3,
    this.gapLength = 5,
  });

  final List<Offset> points;
  final Animation<double> progress;
  final Color color;
  final double strokeWidth;
  final double opacity;
  final bool head;
  final Animation<double>? headPulse;

  /// 途经点（归一化坐标），画成 2.2px 的小圆。
  final List<Offset> milestones;
  final bool dashed;
  final double dashLength;
  final double gapLength;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable?>[progress, ?headPulse]),
      builder: (BuildContext context, Widget? child) {
        return CustomPaint(
          painter: _TrailPainter(
            points: points,
            progress: progress.value,
            color: color,
            strokeWidth: strokeWidth,
            opacity: opacity,
            head: head,
            pulse: headPulse?.value,
            milestones: milestones,
            dashed: dashed,
            dashLength: dashLength,
            gapLength: gapLength,
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter({
    required this.points,
    required this.progress,
    required this.color,
    required this.strokeWidth,
    required this.opacity,
    required this.head,
    required this.pulse,
    required this.milestones,
    required this.dashed,
    required this.dashLength,
    required this.gapLength,
  });

  final List<Offset> points;
  final double progress;
  final Color color;
  final double strokeWidth;
  final double opacity;
  final bool head;
  final double? pulse;
  final List<Offset> milestones;
  final bool dashed;
  final double dashLength;
  final double gapLength;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || points.length < 2) {
      return;
    }
    final Path path = onbSmoothPath(points, size);
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: color.a * opacity);

    final double ratio = progress.clamp(0.0, 1.0).toDouble();
    final List<PathMetric> metrics = path.computeMetrics().toList();
    final double total = metrics.fold<double>(
      0,
      (double sum, PathMetric metric) => sum + metric.length,
    );
    double remaining = total * ratio;
    Offset? tip;
    for (final PathMetric metric in metrics) {
      final double local = math.min(remaining, metric.length);
      if (local > 0) {
        if (dashed) {
          double start = 0;
          while (start < local) {
            final double end = math.min(start + dashLength, local);
            canvas.drawPath(metric.extractPath(start, end), stroke);
            start += dashLength + gapLength;
          }
        } else {
          canvas.drawPath(metric.extractPath(0, local), stroke);
        }
        tip = metric.getTangentForOffset(local)?.position ?? tip;
      }
      remaining -= metric.length;
    }

    for (final Offset milestone in milestones) {
      canvas.drawCircle(
        Offset(milestone.dx * size.width, milestone.dy * size.height),
        2.2,
        Paint()..color = color.withValues(alpha: 0.45 * opacity),
      );
    }

    if (head && tip != null) {
      final double? beat = pulse;
      if (beat != null) {
        final double t = beat.clamp(0.0, 1.0).toDouble();
        canvas.drawCircle(
          tip,
          4.2 * (1 + 1.8 * t),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = color.withValues(alpha: 0.45 * (1 - t) * opacity),
        );
      }
      canvas.drawCircle(
        tip,
        3.2,
        Paint()..color = color.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_TrailPainter oldDelegate) => true;
}
