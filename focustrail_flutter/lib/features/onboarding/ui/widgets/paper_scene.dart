import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../onboarding_theme.dart';

/// 引导页纸面：暖白底 + 顶部微光 + 极淡颗粒。
///
/// 颗粒用一次性 `CustomPaint` 画固定伪随机点，包在 [RepaintBoundary] 里，
/// 只有尺寸变化才重绘；不使用 `BackdropFilter`，低端机也不掉帧。
class OnbPaper extends StatelessWidget {
  const OnbPaper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final OnbPalette palette = OnbPalette.of(context);
    return ColoredBox(
      color: palette.paper,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.75, -1.05),
                  radius: 1.35,
                  colors: <Color>[
                    palette.accent.withValues(
                      alpha: palette.isDark ? 0.07 : 0.05,
                    ),
                    palette.accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _GrainPainter(
                  color: palette.ink,
                  opacity: palette.isDark ? 0.035 : 0.028,
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  _GrainPainter({required this.color, required this.opacity});

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final math.Random random = math.Random(17);
    final Paint paint = Paint()..color = color.withValues(alpha: opacity);
    final int count = (size.width * size.height / 260)
        .round()
        .clamp(160, 1100)
        .toInt();
    for (int i = 0; i < count; i += 1) {
      final double x = random.nextDouble() * size.width;
      final double y = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), 0.4 + random.nextDouble() * 0.5, paint);
    }
  }

  @override
  bool shouldRepaint(_GrainPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.opacity != opacity;
}
