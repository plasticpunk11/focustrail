import 'dart:math' as math;
import 'dart:ui';

import '../scene/cabin_layout.dart';
import '../scene/cabin_scene_context.dart';

/// 第 3 层：全景窗（天空 / 日月 / 云星 / 山脊 / 窗框 / 窗台 / 窗帘 / 盆栽）。
void paintWindow(Canvas canvas, CabinSceneContext ctx) {
  final palette = ctx.palette;
  final List<Offset> window = CabinLayout.windowQuad;
  final Path windowPath = CabinPaint.polygon(window);

  Offset at(double u, double v) =>
      CabinLayout.wallPoint(right: true, u: u, v: v);

  canvas.save();
  canvas.clipPath(windowPath);

  // 天空渐变。
  final Offset skyFrom = at(CabinLayout.windowU0, CabinLayout.windowV1);
  final Offset skyTo = at(CabinLayout.windowU0, CabinLayout.windowV0);
  canvas.drawRect(
    Offset.zero & CabinLayout.canvasSize,
    Paint()
      ..shader = Gradient.linear(
        skyFrom,
        skyTo,
        <Color>[palette.skyTop, palette.skyMid, palette.skyBottom],
        <double>[0, 0.62, 1],
      ),
  );

  // 太阳 / 月亮与柔光。
  final Offset celestial = at(0.63, 0.74);
  canvas.drawCircle(celestial, 30, CabinPaint.glow(palette.celestial, 18));
  canvas.drawCircle(celestial, 13, CabinPaint.fill(palette.celestial));

  if (palette.isNight) {
    // 星星（确定位置，按时间闪烁）。
    const List<Offset> stars = <Offset>[
      Offset(0.20, 0.80),
      Offset(0.29, 0.70),
      Offset(0.36, 0.83),
      Offset(0.44, 0.75),
      Offset(0.52, 0.86),
      Offset(0.70, 0.78),
    ];
    for (int i = 0; i < stars.length; i++) {
      final double twinkle = ctx.animate
          ? 0.55 + 0.45 * (0.5 + 0.5 * math.sin(ctx.elapsed * 2.4 + i * 1.5))
          : 0.8;
      final Offset star = at(stars[i].dx, stars[i].dy);
      canvas.drawCircle(
        star,
        2.1,
        CabinPaint.fill(palette.star.withValues(alpha: twinkle)),
      );
      canvas.drawCircle(
        star,
        5.5,
        CabinPaint.glow(palette.star.withValues(alpha: twinkle * 0.35), 3),
      );
    }
  } else {
    // 云（缓慢漂移）。
    for (int i = 0; i < 2; i++) {
      final double baseU = i == 0 ? 0.34 : 0.56;
      final double drift = ctx.animate
          ? math.sin(ctx.elapsed * 0.25 + i) * 12
          : 0;
      final Offset center = at(baseU, i == 0 ? 0.74 : 0.82);
      final Color cloud = palette.cream.withValues(alpha: 0.92);
      canvas.drawCircle(
        center.translate(drift - 12, 0),
        9,
        CabinPaint.fill(cloud),
      );
      canvas.drawCircle(
        center.translate(drift, -4),
        12,
        CabinPaint.fill(cloud),
      );
      canvas.drawCircle(
        center.translate(drift + 13, 1),
        8,
        CabinPaint.fill(cloud),
      );
    }
  }

  // 三层山脊（后 → 前）。
  void ridge({
    required List<double> peaks,
    required double baseV,
    required double maxV,
    required Color color,
    required double alpha,
  }) {
    final Path path = Path()..moveTo(at(0.06, baseV).dx, at(0.06, baseV).dy);
    for (int i = 0; i < peaks.length; i++) {
      final double u = 0.12 + i * (0.76 / (peaks.length - 1));
      final Offset peak = at(u, baseV + maxV * peaks[i]);
      final Offset valley = at(
        (u + 0.12 + (i + 1) * (0.76 / (peaks.length - 1))) / 2,
        baseV,
      );
      path.lineTo(peak.dx, peak.dy);
      path.lineTo(valley.dx, valley.dy);
    }
    path.lineTo(at(0.88, baseV).dx, at(0.88, baseV).dy);
    path.close();
    canvas.drawPath(path, CabinPaint.fill(color.withValues(alpha: alpha)));
  }

  ridge(
    peaks: const <double>[0.42, 0.62, 0.35, 0.58, 0.44],
    baseV: CabinLayout.windowV0 - 0.01,
    maxV: 0.40,
    color: palette.peakBack,
    alpha: 0.9,
  );
  ridge(
    peaks: const <double>[0.26, 0.44, 0.30, 0.48, 0.24],
    baseV: CabinLayout.windowV0 - 0.01,
    maxV: 0.34,
    color: palette.peakMid,
    alpha: 0.95,
  );
  ridge(
    peaks: const <double>[0.16, 0.28, 0.18, 0.30, 0.14],
    baseV: CabinLayout.windowV0 - 0.01,
    maxV: 0.22,
    color: palette.peakFront,
    alpha: 1,
  );

  // 山脚草地。
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      at(0.06, CabinLayout.windowV0 - 0.01),
      at(0.88, CabinLayout.windowV0 - 0.01),
      at(0.88, CabinLayout.windowV0 + 0.04),
      at(0.06, CabinLayout.windowV0 + 0.04),
    ]),
    CabinPaint.fill(palette.grass),
  );
  canvas.restore();

  // 窗框（外框 + 中挺 + 横梁）。
  final Paint frame = CabinPaint.fill(palette.woodMain);
  final List<Offset> top = <Offset>[
    at(CabinLayout.windowU0, CabinLayout.windowV1),
    at(CabinLayout.windowU1, CabinLayout.windowV1),
  ];
  final List<Offset> bottom = <Offset>[
    at(CabinLayout.windowU0, CabinLayout.windowV0),
    at(CabinLayout.windowU1, CabinLayout.windowV0),
  ];

  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      top[0] - const Offset(0, 3),
      top[1] - const Offset(0, 3),
      top[1] + const Offset(0, 8),
      top[0] + const Offset(0, 8),
    ]),
    frame,
  );
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      bottom[0] - const Offset(0, 4),
      bottom[1] - const Offset(0, 4),
      bottom[1] + const Offset(0, 6),
      bottom[0] + const Offset(0, 6),
    ]),
    frame,
  );

  const List<double> mullions = <double>[
    CabinLayout.windowU0,
    0.44,
    CabinLayout.windowU1,
  ];
  for (final double u in mullions) {
    canvas.drawLine(
      at(u, CabinLayout.windowV1),
      at(u, CabinLayout.windowV0),
      CabinPaint.stroke(palette.woodMain, 6),
    );
  }
  canvas.drawLine(
    at(CabinLayout.windowU0, 0.62),
    at(CabinLayout.windowU1, 0.62),
    CabinPaint.stroke(palette.woodMain, 4.5),
  );

  // 窗帘（两侧青色布幔）。
  for (final double u in <double>[
    CabinLayout.windowU0 - 0.035,
    CabinLayout.windowU1 + 0.005,
  ]) {
    final Offset a = at(u, CabinLayout.windowV1 + 0.02);
    final Offset b = at(u, CabinLayout.windowV0 - 0.03);
    canvas.drawPath(
      CabinPaint.polygon(<Offset>[
        a,
        a + const Offset(16, 0),
        b + const Offset(13, 2),
        b,
      ]),
      CabinPaint.fill(palette.curtain.withValues(alpha: 0.92)),
    );
  }

  // 窗台与阴影。
  final Offset sillLeft = bottom[0] + const Offset(-10, 0);
  final Offset sillRight = bottom[1] + const Offset(10, 0);
  canvas.drawPath(
    CabinPaint.polygon(<Offset>[
      sillLeft,
      sillRight,
      sillRight + const Offset(0, 11),
      sillLeft + const Offset(0, 11),
    ]),
    CabinPaint.fill(palette.woodLight),
  );
  canvas.drawLine(
    sillLeft + const Offset(0, 11),
    sillRight + const Offset(0, 11),
    CabinPaint.stroke(palette.woodDark.withValues(alpha: 0.35), 2),
  );

  // 窗台上的两只小盆栽。
  paintSillPlant(canvas, ctx, at(0.18, CabinLayout.sillV));
  paintSillPlant(canvas, ctx, at(0.71, CabinLayout.sillV));
}

/// 窗台小盆栽（与 Web `buildLowPolyPlant` 的扁平等价物）。
void paintSillPlant(Canvas canvas, CabinSceneContext ctx, Offset base) {
  final palette = ctx.palette;
  final Rect pot = Rect.fromCenter(
    center: base.translate(0, -9),
    width: 13,
    height: 12,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(pot, const Radius.circular(3)),
    CabinPaint.fill(palette.coral),
  );
  canvas.drawRect(
    Rect.fromLTWH(pot.left + 1, pot.top, pot.width - 2, 3),
    CabinPaint.fill(palette.woodDark),
  );
  canvas.drawCircle(base.translate(-3, -20), 6, CabinPaint.fill(palette.sage));
  canvas.drawCircle(
    base.translate(4, -24),
    5.5,
    CabinPaint.fill(palette.sageLight),
  );
  canvas.drawCircle(
    base.translate(0, -15),
    4.5,
    CabinPaint.fill(palette.sage.withValues(alpha: 0.9)),
  );
}
