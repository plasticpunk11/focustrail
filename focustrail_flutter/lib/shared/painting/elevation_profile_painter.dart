import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart' hide Route;

import '../../core/theme/design_tokens.dart';
import '../../core/theme/text_styles.dart';
import '../../domain/models/milestone.dart';
import '../../domain/models/route.dart';
import '../../domain/services/track_geometry.dart';
import '../../l10n/generated/app_localizations.dart';

/// 海拔剖面几何（直译 Web `ElevationProfile.tsx` 的 SVG 算法）。
///
/// viewBox 固定 `320 × height`，`padX = 12`、`padY = 18`；
/// 纵向跨度最小 100m，保证缓坡路线仍有起伏。
class ElevationProfileGeometry {
  const ElevationProfileGeometry({
    required this.points,
    required this.milestones,
    required this.walkedPoint,
    required this.minEle,
    required this.maxEle,
    required this.walkedX,
    required this.baselineY,
  });

  factory ElevationProfileGeometry.compute({
    required Route route,
    required double walkedMeters,
    double width = 320,
    double height = 104,
  }) {
    const double padX = 12;
    const double padY = 18;
    final CumulativeTrack track = buildCumulativeTrack(
      route.coordinates,
      route.distanceKm,
    );
    final double totalM = route.distanceKm * 1000 == 0
        ? 1
        : route.distanceKm * 1000;
    final List<double> eles = route.coordinates
        .map((LatLngPoint point) => point.ele)
        .toList(growable: false);
    final double minEle = eles.isEmpty ? 0 : eles.reduce(math.min);
    final double maxEle = eles.isEmpty ? 0 : eles.reduce(math.max);
    final double spanEle = math.max(100, maxEle - minEle);

    double toX(double meters) => padX + (meters / totalM) * (width - padX * 2);
    double toY(double ele) =>
        height - padY - ((ele - minEle) / spanEle) * (height - padY * 2);

    final List<Offset> points = <Offset>[];
    for (int i = 0; i < route.coordinates.length; i += 1) {
      final double x = toX(i < track.cumMeters.length ? track.cumMeters[i] : 0);
      points.add(Offset(x, toY(route.coordinates[i].ele)));
    }

    final List<ElevationMilestonePoint> milestones =
        <ElevationMilestonePoint>[];
    bool nextAssigned = false;
    for (final Milestone milestone in route.milestones) {
      final double km = milestone.km;
      final TrackPosition position = getPositionAtMeters(track, km * 1000);
      final bool reached = walkedMeters >= km * 1000 - 1;
      final bool isNext = !reached && !nextAssigned;
      if (isNext) nextAssigned = true;
      milestones.add(
        ElevationMilestonePoint(
          name: milestone.name,
          x: toX(km * 1000),
          y: toY(position.ele),
          reached: reached,
          isNext: isNext,
        ),
      );
    }

    final double clamped = math.max(0, math.min(totalM, walkedMeters));
    final TrackPosition current = getPositionAtMeters(track, walkedMeters);

    return ElevationProfileGeometry(
      points: points,
      milestones: milestones,
      walkedPoint: Offset(toX(clamped), toY(current.ele)),
      minEle: minEle,
      maxEle: maxEle,
      walkedX: toX(clamped),
      baselineY: height - padY,
    );
  }

  final List<Offset> points;
  final List<ElevationMilestonePoint> milestones;
  final Offset walkedPoint;
  final double minEle;
  final double maxEle;
  final double walkedX;
  final double baselineY;

  Map<String, Object?> toJson() => <String, Object?>{
    'points': points
        .map((Offset p) => <String, Object?>{'x': p.dx, 'y': p.dy})
        .toList(),
    'milestones': milestones
        .map((ElevationMilestonePoint m) => m.toJson())
        .toList(),
    'walkedX': walkedX,
    'walkedY': walkedPoint.dy,
    'minEle': minEle,
    'maxEle': maxEle,
  };
}

class ElevationMilestonePoint {
  const ElevationMilestonePoint({
    required this.name,
    required this.x,
    required this.y,
    required this.reached,
    this.isNext = false,
  });

  final String name;
  final double x;
  final double y;
  final bool reached;

  /// 首个未到达的里程碑（「下一站」），描边加粗与里程碑列表同语言。
  final bool isNext;

  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'x': x,
    'y': y,
    'reached': reached,
    'isNext': isNext,
  };
}

/// 海拔剖面组件（Web SVG 的 CustomPainter 等价物）。
class ElevationProfile extends StatelessWidget {
  const ElevationProfile({
    super.key,
    required this.route,
    required this.walkedMeters,
    this.height = 104,
  });

  final Route route;
  final double walkedMeters;
  final double height;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        lookupAppLocalizations(const Locale('zh'));
    final ElevationProfileGeometry geometry = ElevationProfileGeometry.compute(
      route: route,
      walkedMeters: walkedMeters,
      height: height,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              l10n.posterElevationTitle(
                geometry.minEle.round(),
                geometry.maxEle.round(),
              ),
              style: AppTextStyles.mono(size: 11, color: tokens.textMuted),
            ),
            const Spacer(),
            Text(
              l10n.posterElevationGain(route.elevationGainM),
              style: AppTextStyles.mono(size: 11, color: tokens.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tokens.hairline),
          ),
          child: AspectRatio(
            aspectRatio: 320 / height,
            child: CustomPaint(
              painter: ElevationProfilePainter(
                geometry: geometry,
                lineColor: tokens.inkPrimary,
                surfaceColor: tokens.bgSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ElevationProfilePainter extends CustomPainter {
  const ElevationProfilePainter({
    required this.geometry,
    required this.lineColor,
    required this.surfaceColor,
    this.width = 320,
    this.height = 104,
    this.padX = 12,
    this.padY = 18,
    this.unwalkedColor,
    this.unwalkedAlpha = 0.25,
    this.fillTopAlpha = 0.18,
  });

  final ElevationProfileGeometry geometry;
  final Color lineColor;
  final Color surfaceColor;
  final double width;
  final double height;
  final double padX;
  final double padY;

  /// 未走段虚线颜色（默认同 [lineColor]，详情页紧凑条传 inkMuted）。
  final Color? unwalkedColor;
  final double unwalkedAlpha;
  final double fillTopAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    // 画布按 viewBox 等比缩放，保证与 Web SVG 逐点一致。
    canvas.save();
    canvas.scale(size.width / width, size.height / height);

    final List<Offset> points = geometry.points;
    if (points.isEmpty) {
      canvas.restore();
      return;
    }

    final Paint baseline = Paint()
      ..color = lineColor.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(padX, geometry.baselineY),
      Offset(width - padX, geometry.baselineY),
      baseline,
    );

    final Path line = _linePath(points);

    final Paint unwalked = Paint()
      ..color = (unwalkedColor ?? lineColor).withValues(alpha: unwalkedAlpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    _drawDashed(canvas, line, unwalked);

    // 已走区域：渐变填充 + 实线（裁剪到 walkedX）。
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, geometry.walkedX, height));
    final Path area = Path.from(line)
      ..lineTo(points.last.dx, geometry.baselineY)
      ..lineTo(points.first.dx, geometry.baselineY)
      ..close();
    final Paint fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          lineColor.withValues(alpha: fillTopAlpha),
          lineColor.withValues(alpha: 0.01),
        ],
      ).createShader(Rect.fromLTWH(0, 0, width, height));
    canvas.drawPath(area, fill);
    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();

    for (final ElevationMilestonePoint milestone in geometry.milestones) {
      canvas.drawLine(
        Offset(milestone.x, milestone.y),
        Offset(milestone.x, geometry.baselineY),
        Paint()
          ..color = lineColor.withValues(alpha: milestone.reached ? 0.35 : 0.14)
          ..strokeWidth = 1,
      );
      final double radius = milestone.reached ? 3 : 2.2;
      canvas.drawCircle(
        Offset(milestone.x, milestone.y),
        radius,
        Paint()
          ..color = milestone.reached ? lineColor : surfaceColor
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        Offset(milestone.x, milestone.y),
        radius,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = milestone.isNext ? 2.2 : 1.3,
      );
    }

    if (geometry.walkedX > padX) {
      final Offset flag = geometry.walkedPoint;
      canvas.save();
      canvas.translate(flag.dx, flag.dy);
      canvas.drawLine(
        Offset.zero,
        const Offset(0, -13),
        Paint()
          ..color = lineColor
          ..strokeWidth = 1.5,
      );
      final Path triangle = Path()
        ..moveTo(0, -13)
        ..lineTo(8, -9.5)
        ..lineTo(0, -6)
        ..close();
      canvas.drawPath(triangle, Paint()..color = lineColor);
      canvas.drawCircle(
        Offset.zero,
        3.5,
        Paint()
          ..color = surfaceColor
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        Offset.zero,
        3.5,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      canvas.restore();
    }

    canvas.restore();
  }

  Path _linePath(List<Offset> points) {
    final Path path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i += 1) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    return path;
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = math.min(distance + 3, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + 3;
      }
    }
  }

  @override
  bool shouldRepaint(ElevationProfilePainter oldDelegate) =>
      oldDelegate.geometry != geometry ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.surfaceColor != surfaceColor ||
      oldDelegate.unwalkedColor != unwalkedColor ||
      oldDelegate.unwalkedAlpha != unwalkedAlpha ||
      oldDelegate.fillTopAlpha != fillTopAlpha;
}
