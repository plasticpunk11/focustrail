import 'dart:math' as math;
import 'dart:ui';

import '../scene/cabin_layout.dart';
import '../scene/cabin_scene_context.dart';

/// 第 7 层：光效与粒子（低画质 / 减弱动效时整体关闭）。
void paintParticles(Canvas canvas, CabinSceneContext ctx) {
  if (!ctx.animate) return;
  final palette = ctx.palette;

  final Path roomClip = CabinPaint.polygon(<Offset>[
    CabinLayout.backCorner - const Offset(0, CabinLayout.wallHeight),
    CabinLayout.rightCorner - const Offset(0, CabinLayout.wallHeight),
    CabinLayout.rightCorner,
    CabinLayout.frontCorner,
    CabinLayout.leftCorner,
  ]);

  canvas.save();
  canvas.clipPath(roomClip);

  if (palette.isNight) {
    // 夜间萤火：窗口附近暖色浮动光点。
    for (int i = 0; i < 10; i++) {
      final double phase = ctx.elapsed * (0.25 + i * 0.03) + i * 1.37;
      final double x = 250 + _hash(i * 3.1) * 110 + math.sin(phase) * 9;
      final double y = 300 + _hash(i * 7.7) * 140 + math.cos(phase * 1.3) * 7;
      final double alpha = 0.35 + 0.35 * (0.5 + 0.5 * math.sin(phase * 2));
      canvas.drawCircle(
        Offset(x, y),
        7,
        CabinPaint.glow(palette.yellow.withValues(alpha: alpha * 0.35), 4),
      );
      canvas.drawCircle(
        Offset(x, y),
        1.4,
        CabinPaint.fill(palette.star.withValues(alpha: alpha)),
      );
    }
  } else {
    // 日间浮尘：自下而上缓慢飘移。
    for (int i = 0; i < 18; i++) {
      final double seed = _hash(i * 12.9);
      final double baseX = 40 + seed * 350;
      final double speed = 5 + (i % 4) * 2.5;
      final double y = 590 - ((ctx.elapsed * speed + seed * 400) % 360);
      final double drift = math.sin(ctx.elapsed * 0.6 + i) * 6;
      final double alpha = 0.1 + (i % 3) * 0.05;
      canvas.drawCircle(
        Offset(baseX + drift, y),
        1.2 + (i % 2) * 0.6,
        CabinPaint.fill(palette.cream.withValues(alpha: alpha + 0.12)),
      );
    }
    // 窗光柱。
    canvas.drawPath(
      CabinPaint.polygon(const <Offset>[
        Offset(250, 322),
        Offset(360, 386),
        Offset(300, 560),
        Offset(190, 480),
      ]),
      Paint()
        ..shader = Gradient.linear(
          const Offset(300, 330),
          const Offset(250, 540),
          <Color>[
            palette.cream.withValues(alpha: 0.10),
            palette.cream.withValues(alpha: 0),
          ],
        ),
    );
  }

  canvas.restore();
}

double _hash(double seed) {
  final double value = math.sin(seed) * 43758.5453;
  return value - value.floorToDouble();
}
