import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../domain/models/route.dart';

/// 漫游路线缩略图：已走轨迹折线 + 起点圆点（无终点旗）。
class RoamRouteThumbnail extends StatelessWidget {
  const RoamRouteThumbnail({
    super.key,
    required this.coordinates,
    required this.tokens,
    this.height = 140,
  });

  final List<LatLngPoint> coordinates;
  final DesignTokens tokens;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: coordinates.length < 2
          ? Center(
              child: Text(
                '—',
                style: TextStyle(color: tokens.textMuted, fontSize: 14),
              ),
            )
          : CustomPaint(
              painter: _RoamRouteThumbnailPainter(
                coordinates: coordinates,
                lineColor: tokens.inkPrimary,
                dotColor: tokens.inkPrimary,
                holeColor: tokens.bgSurface,
              ),
            ),
    );
  }
}

class _RoamRouteThumbnailPainter extends CustomPainter {
  const _RoamRouteThumbnailPainter({
    required this.coordinates,
    required this.lineColor,
    required this.dotColor,
    required this.holeColor,
  });

  final List<LatLngPoint> coordinates;
  final Color lineColor;
  final Color dotColor;
  final Color holeColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (coordinates.length < 2) return;
    double minLat = coordinates.first.lat;
    double maxLat = coordinates.first.lat;
    double minLng = coordinates.first.lng;
    double maxLng = coordinates.first.lng;
    for (final LatLngPoint point in coordinates) {
      if (point.lat < minLat) minLat = point.lat;
      if (point.lat > maxLat) maxLat = point.lat;
      if (point.lng < minLng) minLng = point.lng;
      if (point.lng > maxLng) maxLng = point.lng;
    }
    final double spanLat = (maxLat - minLat).abs();
    final double spanLng = (maxLng - minLng).abs();
    const double padding = 20;
    final double usableW = size.width - padding * 2;
    final double usableH = size.height - padding * 2;
    if (usableW <= 0 || usableH <= 0) return;
    final double scaleX = spanLng <= 1e-9 ? double.infinity : usableW / spanLng;
    final double scaleY = spanLat <= 1e-9 ? double.infinity : usableH / spanLat;
    double scale = scaleX < scaleY ? scaleX : scaleY;
    if (!scale.isFinite) scale = 0;
    final double offsetX = (size.width - spanLng * scale) / 2;
    final double offsetY = (size.height - spanLat * scale) / 2;

    Offset project(LatLngPoint point) => Offset(
      offsetX + (point.lng - minLng) * scale,
      offsetY + (maxLat - point.lat) * scale,
    );

    final Path path = Path();
    final Offset start = project(coordinates.first);
    path.moveTo(start.dx, start.dy);
    for (int i = 1; i < coordinates.length; i += 1) {
      final Offset p = project(coordinates[i]);
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = lineColor,
    );
    canvas.drawCircle(start, 6, Paint()..color = dotColor);
    canvas.drawCircle(start, 2.5, Paint()..color = holeColor);
  }

  @override
  bool shouldRepaint(covariant _RoamRouteThumbnailPainter oldDelegate) =>
      oldDelegate.coordinates != coordinates ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.dotColor != dotColor ||
      oldDelegate.holeColor != holeColor;
}
