import 'dart:ui';

import '../../controller/cabin_controller.dart';
import 'cabin_layout.dart';
import 'cabin_palette.dart';

/// 每一帧传给各层 Painter 的只读上下文。
///
/// 由 `CabinScenePainter` 在 paint 时构造，避免各层各自监听动画。
class CabinSceneContext {
  const CabinSceneContext({
    required this.palette,
    required this.stats,
    required this.elapsed,
    required this.lift,
    required this.animate,
  });

  final CabinPalette palette;
  final CabinStats stats;

  /// 动画秒数（高画质时持续推进；低画质为 0）。
  final double elapsed;

  /// 每个对象的抬升进度 0..1（对齐 Web 的 0.12 单位抬升语义）。
  final Map<CabinObjectId, double> lift;

  /// 是否启用动效（火焰闪烁 / 云 / 星 / 粒子 / 角色 idle）。
  final bool animate;

  /// 抬升像素：`0.12` 单位 × 约 36px/单位 ≈ 4.3px。
  static const double liftPixels = 4.3;

  double liftOf(CabinObjectId id) => (lift[id] ?? 0) * liftPixels;
}

/// 绘制工具：统一 Paint 创建与多边形路径，减少各层重复代码。
abstract final class CabinPaint {
  static Paint fill(Color color, {BlendMode blend = BlendMode.srcOver}) =>
      Paint()
        ..color = color
        ..blendMode = blend
        ..isAntiAlias = true;

  static Paint stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  static Paint glow(Color color, double sigma) => Paint()
    ..color = color
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma)
    ..isAntiAlias = true;

  static Path polygon(List<Offset> points) {
    final Path path = Path()..addPolygon(points, true);
    return path;
  }

  static void drawPolygon(Canvas canvas, List<Offset> points, Paint paint) {
    canvas.drawPath(polygon(points), paint);
  }

  static void drawPolygonStroke(
    Canvas canvas,
    List<Offset> points,
    Paint paint,
  ) {
    canvas.drawPath(polygon(points), paint);
  }

  static void roundedRect(
    Canvas canvas,
    Rect rect,
    double radius,
    Paint paint,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      paint,
    );
  }

  /// 等比缩放一个矩形（以 bottomCenter 为锚点），用于「选中抬升」。
  static Rect liftRect(Rect rect, double lift) => rect.shift(Offset(0, -lift));
}
