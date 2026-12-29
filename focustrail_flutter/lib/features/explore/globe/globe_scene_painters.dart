part of 'globe_scene.dart';

class _GlobePainter extends CustomPainter {
  _GlobePainter({
    required this.renderer,
    required this.camera,
    required this.timeSeconds,
    required this.lightingMode,
    required this.cloudsEnabled,
    required this.auroraEnabled,
    this.spaceKeep = 1.0,
  });

  final GlobeRenderer renderer;
  final GlobeCamera camera;
  final double timeSeconds;
  final GlobeLightingMode lightingMode;
  final bool cloudsEnabled;
  final bool auroraEnabled;
  final double spaceKeep;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.earth');
    try {
      final center = Offset(size.width * 0.5, size.height * 0.5);
      final radius = camera.screenRadius(size);
      final shader = renderer.buildShader(
        size: size,
        center: center,
        camera: camera,
        timeSeconds: timeSeconds,
        cloudsEnabled: cloudsEnabled,
        auroraEnabled: auroraEnabled,
        lightingMode: lightingMode,
        spaceKeep: spaceKeep,
      );
      canvas.drawCircle(center, radius, Paint()..shader = shader);
    } finally {
      globeTimelineFinish();
    }
  }

  @override
  bool shouldRepaint(_GlobePainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.lightingMode != lightingMode ||
      oldDelegate.cloudsEnabled != cloudsEnabled ||
      oldDelegate.auroraEnabled != auroraEnabled ||
      oldDelegate.spaceKeep != spaceKeep;
}

/// 加载占位：深空底上的一圈极淡的星云光，明确「地球正在出现」而不是黑屏。
///
/// 不画任何文字/进度条（不显示调试信息），也不与 2D 闪屏混淆。
class _GlobeSkeleton extends StatelessWidget {
  const _GlobeSkeleton();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _GlobeSkeletonPainter());
  }
}

class _GlobeSkeletonPainter extends CustomPainter {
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
  bool shouldRepaint(_GlobeSkeletonPainter oldDelegate) => false;
}
