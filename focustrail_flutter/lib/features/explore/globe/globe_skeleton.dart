import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'globe_timeline.dart';

/// 2.6：加载阶段（骨架态显示「在做什么」）。
enum GlobeLoadingPhase {
  /// 资源/材质/场景构建（引擎 loadCore 阶段）。
  preparing,

  /// `SceneView.warmUp` 首次编译渲染管线（带确定进度）。
  compilingPipelines,
}

/// 3D 地球骨架态：纹理/管线未就绪、或 `flutter_scene` 尚未出首帧时，
/// 用中心径向微光 + 细描边圆替代纯黑，告诉用户「球在这里、正在出图」。
///
/// 2.6：可选显示加载阶段文案（由壳层按 l10n 传入）与确定进度条（来自
/// `SceneView.onWarmUpProgress`）；两者都为空时保持原纯骨架形态。
class GlobeSkeleton extends StatelessWidget {
  const GlobeSkeleton({super.key, this.progress, this.label});

  /// 0..1 的确定进度；null 表示不确定（只显示 [label]，或纯骨架）。
  final double? progress;

  /// 阶段文案；null 时不占位。
  final String? label;

  @override
  Widget build(BuildContext context) {
    final bool hasLabel = label != null && label!.isNotEmpty;
    final double? value = progress;
    if (!hasLabel && value == null) {
      return CustomPaint(painter: GlobeSkeletonPainter());
    }
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        CustomPaint(painter: GlobeSkeletonPainter()),
        Align(
          alignment: const Alignment(0, 0.36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (hasLabel)
                Text(
                  label!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xB3A8CBE0),
                    fontSize: 12,
                    height: 1.4,
                    letterSpacing: 0.2,
                    decoration: TextDecoration.none,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              if (hasLabel && value != null) const SizedBox(height: 10),
              if (value != null) _GlobeLoadingBar(progress: value),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlobeLoadingBar extends StatelessWidget {
  const _GlobeLoadingBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final double value = progress.clamp(0.0, 1.0);
    return SizedBox(
      width: 132,
      height: 3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0x1FA8CBE0),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 132 * value,
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0x99A8CBE0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}

class GlobeSkeletonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.skeleton');
    try {
      final Offset center = Offset(size.width * 0.5, size.height * 0.5);
      final double radius = math.min(size.width, size.height) * 0.3;
      final Paint glow = Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          <Color>[
            const Color(0x3358A6C8),
            const Color(0x1458A6C8),
            const Color(0x00040811),
          ],
          <double>[0, 0.65, 1],
        );
      canvas.drawCircle(center, radius, glow);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0x1FA8CBE0),
      );
    } finally {
      globeTimelineFinish();
    }
  }

  @override
  bool shouldRepaint(GlobeSkeletonPainter oldDelegate) => false;
}
