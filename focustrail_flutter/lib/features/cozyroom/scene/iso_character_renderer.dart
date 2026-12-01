import 'dart:ui';

import '../../../domain/catalog/cozy_outfit_catalog.dart';
import '../../../domain/models/cozy_outfit.dart';
import '../../../domain/models/cozy_profile.dart';
import 'cozy_room_palette.dart';
import 'iso_math.dart';

void drawCozyCharacter(
  Canvas canvas,
  IsoMetrics metrics, {
  double idleBob = 0,
  double bounceProgress = 0,
  CozyProfile profile = const CozyProfile(),
}) {
  const double gx = characterGx;
  const double gy = characterGy;
  final double lift = (idleBob * 0.035 + bounceProgress * 0.12) * metrics.tileW;
  final Color hair = CozyRoomOutfitColors.hair(profile.hairId);
  final Color top = CozyRoomOutfitColors.top(profile.topColorId);
  final Color bottom = CozyRoomOutfitColors.bottom(profile.bottomColorId);
  canvas.save();
  canvas.translate(0, -lift);
  const double cx = gx - 0.24;
  const double cy = gy - 0.24;

  final Offset shadowCenter = metrics.project(gx, gy, 0.01);
  canvas.drawCircle(
    shadowCenter,
    metrics.tileW * 0.32,
    Paint()
      ..shader = Gradient.radial(
        shadowCenter,
        metrics.tileW * 0.32,
        const <Color>[CozyRoomPalette.characterShadow, Color(0x00280F17)],
      ),
  );

  // 鞋子与裤子。
  _prism(
    canvas,
    metrics,
    cx + 0.05,
    cy + 0.13,
    0,
    0.16,
    0.19,
    0.08,
    CozyRoomPalette.pureWhite,
  );
  _prism(
    canvas,
    metrics,
    cx + 0.25,
    cy + 0.13,
    0,
    0.16,
    0.19,
    0.08,
    CozyRoomPalette.pureWhite,
  );
  _prism(
    canvas,
    metrics,
    cx + 0.06,
    cy + 0.13,
    0.08,
    0.15,
    0.16,
    0.26,
    bottom,
    right: _shade(bottom, 0.82),
  );
  _prism(
    canvas,
    metrics,
    cx + 0.25,
    cy + 0.13,
    0.08,
    0.15,
    0.16,
    0.26,
    bottom,
    right: _shade(bottom, 0.82),
  );

  // 上衣与手臂。
  _taperedPrism(
    canvas,
    metrics,
    cx + 0.02,
    cy + 0.07,
    0.34,
    0.42,
    0.28,
    0.36,
    0.24,
    0.42,
    top,
  );
  _prism(
    canvas,
    metrics,
    cx - 0.07,
    cy + 0.13,
    0.41,
    0.10,
    0.14,
    0.28,
    _shade(top, 0.85),
  );
  _prism(
    canvas,
    metrics,
    cx + 0.42,
    cy + 0.13,
    0.41,
    0.10,
    0.14,
    0.28,
    _shade(top, 0.85),
  );

  // Q 版头部。
  _prism(
    canvas,
    metrics,
    cx + 0.03,
    cy + 0.02,
    0.76,
    0.40,
    0.36,
    0.38,
    CozyRoomPalette.skin,
    top: CozyRoomPalette.skinTop,
    right: CozyRoomPalette.skinRight,
  );

  final Offset eyeL = metrics.project(cx + 0.14, cy + 0.39, 0.93);
  final Offset eyeR = metrics.project(cx + 0.31, cy + 0.39, 0.93);
  final Paint eyePaint = Paint()..color = CozyRoomPalette.inkPrimary;
  final Paint highlightPaint = Paint()..color = CozyRoomPalette.pureWhite;
  canvas.drawCircle(eyeL, 4.6, eyePaint);
  canvas.drawCircle(eyeR, 4.6, eyePaint);
  canvas.drawCircle(eyeL + const Offset(-1.2, -1.2), 1.6, highlightPaint);
  canvas.drawCircle(eyeR + const Offset(-1.2, -1.2), 1.6, highlightPaint);

  final Paint cheekPaint = Paint()..color = CozyRoomPalette.cheek;
  canvas.drawCircle(
    metrics.project(cx + 0.09, cy + 0.39, 0.85),
    4.5,
    cheekPaint,
  );
  canvas.drawCircle(
    metrics.project(cx + 0.36, cy + 0.39, 0.85),
    4.5,
    cheekPaint,
  );

  // 头发帽檐与后侧发束。
  _prism(canvas, metrics, cx + 0.01, cy, 1.09, 0.44, 0.40, 0.15, hair);
  _prism(canvas, metrics, cx + 0.01, cy - 0.01, 0.84, 0.44, 0.09, 0.27, hair);
  _drawHat(canvas, metrics, profile.hatId);
  canvas.restore();
}

void _drawHat(Canvas canvas, IsoMetrics metrics, String id) {
  const double gx = characterGx - 0.24;
  const double gy = characterGy - 0.24;
  switch (id) {
    case 'beanie_coral':
      _prism(
        canvas,
        metrics,
        gx + 0.01,
        gy,
        1.10,
        0.44,
        0.40,
        0.22,
        const Color(0xFFEA580C),
      );
      _prism(
        canvas,
        metrics,
        gx + 0.08,
        gy + 0.02,
        1.32,
        0.30,
        0.34,
        0.10,
        const Color(0xFFC2410C),
      );
    case 'cap_sky':
      _prism(
        canvas,
        metrics,
        gx + 0.01,
        gy,
        1.10,
        0.44,
        0.40,
        0.18,
        const Color(0xFF38BDF8),
      );
      _prism(
        canvas,
        metrics,
        gx + 0.36,
        gy + 0.28,
        1.08,
        0.28,
        0.22,
        0.06,
        const Color(0xFF0284C7),
      );
    case 'crown_gold':
      _prism(
        canvas,
        metrics,
        gx + 0.07,
        gy + 0.04,
        1.10,
        0.32,
        0.30,
        0.24,
        const Color(0xFFFBBF24),
      );
    case 'beret_mint':
      _prism(
        canvas,
        metrics,
        gx - 0.03,
        gy - 0.03,
        1.10,
        0.52,
        0.46,
        0.14,
        const Color(0xFF34D399),
      );
  }
}

abstract final class CozyRoomOutfitColors {
  static Color _find(
    String id,
    List<CozyOutfitOption> options,
    String fallback,
  ) {
    for (final CozyOutfitOption option in options) {
      if (option.id == id) return Color(option.primaryArgb);
    }
    for (final CozyOutfitOption option in options) {
      if (option.id == fallback) return Color(option.primaryArgb);
    }
    return options.first.color;
  }

  static Color hair(String id) => _find(id, cozyHairs, 'bob_brown');
  static Color top(String id) => _find(id, cozyTops, 'coral');
  static Color bottom(String id) => _find(id, cozyBottoms, 'denim');
}

extension on CozyOutfitOption {
  Color get color => Color(primaryArgb);
}

void _prism(
  Canvas canvas,
  IsoMetrics m,
  double gx,
  double gy,
  double gz,
  double sx,
  double sy,
  double sz,
  Color base, {
  Color? top,
  Color? right,
}) {
  final Offset b01 = m.project(gx, gy + sy, gz);
  final Offset b11 = m.project(gx + sx, gy + sy, gz);
  final Offset b10 = m.project(gx + sx, gy, gz);
  final Offset t00 = m.project(gx, gy, gz + sz);
  final Offset t10 = m.project(gx + sx, gy, gz + sz);
  final Offset t11 = m.project(gx + sx, gy + sy, gz + sz);
  final Offset t01 = m.project(gx, gy + sy, gz + sz);
  _quad(canvas, t01, t11, b11, b01, base);
  _quad(canvas, t11, t10, b10, b11, right ?? _shade(base, 0.82));
  _quad(canvas, t00, t10, t11, t01, top ?? _shade(base, 1.08));
}

void _taperedPrism(
  Canvas canvas,
  IsoMetrics m,
  double gx,
  double gy,
  double gz,
  double bottomSx,
  double bottomSy,
  double topSx,
  double topSy,
  double sz,
  Color base,
) {
  final double dx = (bottomSx - topSx) * 0.5;
  final double dy = (bottomSy - topSy) * 0.5;
  final Offset b01 = m.project(gx, gy + bottomSy, gz);
  final Offset b11 = m.project(gx + bottomSx, gy + bottomSy, gz);
  final Offset b10 = m.project(gx + bottomSx, gy, gz);
  final Offset t00 = m.project(gx + dx, gy + dy, gz + sz);
  final Offset t10 = m.project(gx + dx + topSx, gy + dy, gz + sz);
  final Offset t11 = m.project(gx + dx + topSx, gy + dy + topSy, gz + sz);
  final Offset t01 = m.project(gx + dx, gy + dy + topSy, gz + sz);
  _quad(canvas, t01, t11, b11, b01, base);
  _quad(canvas, t11, t10, b10, b11, _shade(base, 0.82));
  _quad(canvas, t00, t10, t11, t01, _shade(base, 1.08));
}

void _quad(Canvas canvas, Offset a, Offset b, Offset c, Offset d, Color color) {
  canvas.drawPath(
    Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..lineTo(d.dx, d.dy)
      ..close(),
    Paint()..color = color,
  );
}

Color _shade(Color color, double factor) {
  final int a = (color.a * 255).round();
  final int r = ((color.r * 255 * factor).round()).clamp(0, 255);
  final int g = ((color.g * 255 * factor).round()).clamp(0, 255);
  final int b = ((color.b * 255 * factor).round()).clamp(0, 255);
  return Color.fromARGB(a, r, g, b);
}
