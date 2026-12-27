import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart' hide Route;

import '../../core/theme/text_styles.dart';
import '../../domain/models/route.dart';
import '../../domain/models/world_now.dart';
import '../../l10n/generated/app_localizations.dart';

/// 世界明信片（矢量纸感，720×960 竖版 3:4）。
///
/// 奶油纸底 + 邮票齿孔 + 圆形邮戳 + 波浪邮戳 + PAR AVION；
/// 主视觉 = 版画感矢量母题 + 当地时刻天空渐变 + 路线海拔剪影。
Future<Uint8List> renderWorldPostcardPng({
  required WorldPostcardData data,
  required WorldNowCatalog catalog,
  required Route route,
  String? backNote,
  AppLocalizations? l10n,
  bool landscape = false,
}) async {
  final AppLocalizations t = l10n ?? lookupAppLocalizations(const Locale('zh'));
  final int width = landscape ? 960 : 720;
  final int height = landscape ? 640 : 960;
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  final Rect rect = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  canvas.drawRect(rect, Paint()..color = const Color(0xFFF4EBDD));
  if (landscape) {
    _paintLandscape(
      canvas,
      width: width.toDouble(),
      height: height.toDouble(),
      data: data,
      catalog: catalog,
      route: route,
      backNote: backNote,
      l10n: t,
    );
  } else {
    _paintPortrait(
      canvas,
      width: width.toDouble(),
      height: height.toDouble(),
      data: data,
      catalog: catalog,
      route: route,
      backNote: backNote,
      l10n: t,
    );
  }
  final ui.Picture picture = recorder.endRecording();
  final ui.Image image = await picture.toImage(width, height);
  final ByteData? bytes = await image.toByteData(
    format: ui.ImageByteFormat.png,
  );
  image.dispose();
  picture.dispose();
  if (bytes == null) {
    throw StateError('world postcard png encode failed'); // i18n-ignore: 内部异常消息
  }
  return bytes.buffer.asUint8List();
}

void _paintPortrait(
  Canvas canvas, {
  required double width,
  required double height,
  required WorldPostcardData data,
  required WorldNowCatalog catalog,
  required Route route,
  String? backNote,
  required AppLocalizations l10n,
}) {
  _paintPaper(canvas, width, height);
  _text(
    canvas,
    'FOCUSTRAIL · ${l10n.postcardEntry}',
    56,
    52,
    size: 16,
    weight: FontWeight.w600,
    color: const Color(0xFF6B5B4A),
    maxWidth: 420,
  );
  _paintStamp(
    canvas,
    rect: const Rect.fromLTWH(524, 48, 140, 176),
    data: data,
    l10n: l10n,
  );
  _paintPostmark(
    canvas,
    center: const Offset(492, 250),
    radius: 46,
    data: data,
    l10n: l10n,
  );
  _paintSkyPanel(
    canvas,
    rect: const Rect.fromLTWH(56, 112, 420, 300),
    data: data,
    route: route,
  );
  _text(
    canvas,
    data.place.name,
    56,
    438,
    size: 34,
    weight: FontWeight.w600,
    family: 'PlayfairDisplay',
    color: const Color(0xFF2B241C),
    maxWidth: 608,
  );
  _text(
    canvas,
    '${l10n.worldNowLocalTime} ${_hhmm(data.localTime)} · ${data.place.region}',
    56,
    486,
    size: 15,
    color: const Color(0xFF7A6A58),
    maxWidth: 608,
  );
  if (data.event != null) {
    _text(
      canvas,
      data.event!.title,
      56,
      528,
      size: 22,
      weight: FontWeight.w600,
      family: 'PlayfairDisplay',
      color: const Color(0xFF2B241C),
      maxWidth: 608,
    );
    _text(
      canvas,
      data.event!.line,
      56,
      562,
      size: 17,
      color: const Color(0xFF4A3F33),
      maxWidth: 608,
      maxLines: 2,
      lineHeight: 1.45,
    );
  }
  _text(
    canvas,
    data.frontText,
    56,
    632,
    size: 19,
    weight: FontWeight.w500,
    color: const Color(0xFF2B241C),
    maxWidth: 608,
    maxLines: 3,
    lineHeight: 1.55,
  );
  _paintBackNote(
    canvas,
    rect: const Rect.fromLTWH(56, 744, 608, 112),
    text: (backNote == null || backNote.trim().isEmpty)
        ? catalog.template('postcardBackDefault')
        : backNote.trim(),
    l10n: l10n,
  );
  _text(
    canvas,
    '${data.routeName} · ${data.distanceKm.toStringAsFixed(1)} km',
    56,
    884,
    size: 14,
    color: const Color(0xFF7A6A58),
    maxWidth: 420,
  );
  _text(
    canvas,
    l10n.postcardSeasonNote,
    56,
    908,
    size: 12,
    color: const Color(0xFF9A8A76),
    maxWidth: 420,
  );
  _text(
    canvas,
    'PAR AVION',
    520,
    884,
    size: 14,
    weight: FontWeight.w700,
    family: 'JetBrainsMono',
    color: const Color(0xFF8A5A3C),
    maxWidth: 150,
  );
  _text(
    canvas,
    _ymd(data.completedAt),
    520,
    908,
    size: 12,
    family: 'JetBrainsMono',
    color: const Color(0xFF9A8A76),
    maxWidth: 150,
  );
}

void _paintLandscape(
  Canvas canvas, {
  required double width,
  required double height,
  required WorldPostcardData data,
  required WorldNowCatalog catalog,
  required Route route,
  String? backNote,
  required AppLocalizations l10n,
}) {
  _paintPaper(canvas, width, height);
  _text(
    canvas,
    'FOCUSTRAIL · ${l10n.postcardEntry}',
    44,
    40,
    size: 15,
    weight: FontWeight.w600,
    color: const Color(0xFF6B5B4A),
    maxWidth: 360,
  );
  _paintStamp(
    canvas,
    rect: const Rect.fromLTWH(776, 36, 140, 176),
    data: data,
    l10n: l10n,
  );
  _paintPostmark(
    canvas,
    center: const Offset(744, 232),
    radius: 44,
    data: data,
    l10n: l10n,
  );
  _paintSkyPanel(
    canvas,
    rect: const Rect.fromLTWH(44, 88, 420, 300),
    data: data,
    route: route,
  );
  _text(
    canvas,
    data.place.name,
    492,
    96,
    size: 32,
    weight: FontWeight.w600,
    family: 'PlayfairDisplay',
    color: const Color(0xFF2B241C),
    maxWidth: 420,
  );
  _text(
    canvas,
    '${l10n.worldNowLocalTime} ${_hhmm(data.localTime)} · ${data.place.region}',
    492,
    142,
    size: 14,
    color: const Color(0xFF7A6A58),
    maxWidth: 420,
  );
  if (data.event != null) {
    _text(
      canvas,
      data.event!.title,
      492,
      184,
      size: 20,
      weight: FontWeight.w600,
      family: 'PlayfairDisplay',
      color: const Color(0xFF2B241C),
      maxWidth: 420,
    );
    _text(
      canvas,
      data.event!.line,
      492,
      216,
      size: 15,
      color: const Color(0xFF4A3F33),
      maxWidth: 420,
      maxLines: 2,
      lineHeight: 1.45,
    );
  }
  _text(
    canvas,
    data.frontText,
    492,
    280,
    size: 17,
    weight: FontWeight.w500,
    color: const Color(0xFF2B241C),
    maxWidth: 420,
    maxLines: 4,
    lineHeight: 1.5,
  );
  _paintBackNote(
    canvas,
    rect: const Rect.fromLTWH(44, 420, 872, 120),
    text: (backNote == null || backNote.trim().isEmpty)
        ? catalog.template('postcardBackDefault')
        : backNote.trim(),
    l10n: l10n,
  );
  _text(
    canvas,
    '${data.routeName} · ${data.distanceKm.toStringAsFixed(1)} km',
    44,
    574,
    size: 13,
    color: const Color(0xFF7A6A58),
    maxWidth: 500,
  );
  _text(
    canvas,
    l10n.postcardSeasonNote,
    44,
    598,
    size: 12,
    color: const Color(0xFF9A8A76),
    maxWidth: 500,
  );
  _text(
    canvas,
    'PAR AVION',
    776,
    574,
    size: 13,
    weight: FontWeight.w700,
    family: 'JetBrainsMono',
    color: const Color(0xFF8A5A3C),
    maxWidth: 150,
  );
  _text(
    canvas,
    _ymd(data.completedAt),
    776,
    598,
    size: 12,
    family: 'JetBrainsMono',
    color: const Color(0xFF9A8A76),
    maxWidth: 150,
  );
}

void _paintPaper(Canvas canvas, double width, double height) {
  final Paint grain = Paint()
    ..color = const Color(0x0F6B5B4A)
    ..strokeWidth = 1;
  for (double y = 18; y < height; y += 26) {
    canvas.drawLine(Offset(0, y), Offset(width, y + 6), grain);
  }
  canvas.drawRect(
    Rect.fromLTWH(18, 18, width - 36, height - 36),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0x337A6A58),
  );
}

void _paintStamp(
  Canvas canvas, {
  required Rect rect,
  required WorldPostcardData data,
  required AppLocalizations l10n,
}) {
  final WorldPalette palette = _paletteFor(data);
  final RRect stamp = RRect.fromRectAndRadius(rect, const Radius.circular(4));
  canvas.save();
  canvas.clipRRect(stamp);
  final Paint sky = Paint()
    ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, <Color>[
      _hex(palette.skyTop),
      _hex(palette.skyBottom),
    ]);
  canvas.drawRect(rect, sky);
  _drawMotif(
    canvas,
    data.place.motifKey,
    Rect.fromLTWH(
      rect.left + 8,
      rect.top + 8,
      rect.width - 16,
      rect.height - 40,
    ),
    palette,
  );
  canvas.drawRect(
    Rect.fromLTWH(rect.left, rect.bottom - 30, rect.width, 30),
    Paint()..color = const Color(0xCCF4EBDD),
  );
  _text(
    canvas,
    l10n.postcardStampValue,
    rect.left + 8,
    rect.bottom - 24,
    size: 14,
    weight: FontWeight.w700,
    family: 'JetBrainsMono',
    color: const Color(0xFF3A2E24),
    maxWidth: rect.width - 16,
  );
  canvas.restore();
  // 齿孔：沿四边画纸色小圆。
  final Paint hole = Paint()..color = const Color(0xFFF4EBDD);
  const double step = 12;
  for (double x = rect.left + 6; x < rect.right; x += step) {
    canvas.drawCircle(Offset(x, rect.top), 3.2, hole);
    canvas.drawCircle(Offset(x, rect.bottom), 3.2, hole);
  }
  for (double y = rect.top + 6; y < rect.bottom; y += step) {
    canvas.drawCircle(Offset(rect.left, y), 3.2, hole);
    canvas.drawCircle(Offset(rect.right, y), 3.2, hole);
  }
  canvas.drawRRect(
    stamp,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0x667A6A58),
  );
}

void _paintPostmark(
  Canvas canvas, {
  required Offset center,
  required double radius,
  required WorldPostcardData data,
  required AppLocalizations l10n,
}) {
  final Paint ink = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..color = const Color(0xAA8A5A3C);
  canvas.drawCircle(center, radius, ink);
  canvas.drawCircle(center, radius - 6, ink..strokeWidth = 1);
  _text(
    canvas,
    'PAR AVION',
    center.dx - radius + 8,
    center.dy - 22,
    size: 10,
    weight: FontWeight.w700,
    family: 'JetBrainsMono',
    color: const Color(0xCC8A5A3C),
    maxWidth: radius * 2 - 16,
  );
  _text(
    canvas,
    _ymd(data.completedAt),
    center.dx - radius + 8,
    center.dy - 6,
    size: 10,
    family: 'JetBrainsMono',
    color: const Color(0xCC8A5A3C),
    maxWidth: radius * 2 - 16,
  );
  _text(
    canvas,
    _hhmm(data.localTime),
    center.dx - radius + 8,
    center.dy + 10,
    size: 10,
    family: 'JetBrainsMono',
    color: const Color(0xCC8A5A3C),
    maxWidth: radius * 2 - 16,
  );
  // 波浪邮戳线。
  final Path wave = Path();
  for (int i = 0; i < 4; i += 1) {
    final double y = center.dy - 18 + i * 12;
    wave.moveTo(center.dx - radius - 78, y);
    for (double x = 0; x < 70; x += 10) {
      wave.quadraticBezierTo(
        center.dx - radius - 78 + x + 5,
        y + (x % 20 == 0 ? -5 : 5),
        center.dx - radius - 78 + x + 10,
        y,
      );
    }
  }
  canvas.drawPath(
    wave,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0x998A5A3C),
  );
}

void _paintSkyPanel(
  Canvas canvas, {
  required Rect rect,
  required WorldPostcardData data,
  required Route route,
}) {
  final WorldPalette palette = _paletteFor(data);
  final RRect rrect = RRect.fromRectAndRadius(rect, const Radius.circular(18));
  canvas.save();
  canvas.clipRRect(rrect);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, <Color>[
        _hex(palette.skyTop),
        _hex(palette.skyBottom),
      ]),
  );
  // 星点 / 光晕。
  final Paint star = Paint()..color = _hex(palette.ink).withValues(alpha: 0.55);
  final math.Random rng = math.Random(
    data.place.id.hashCode ^ data.daypart.hashCode,
  );
  for (int i = 0; i < 28; i += 1) {
    final double x = rect.left + rng.nextDouble() * rect.width;
    final double y = rect.top + rng.nextDouble() * rect.height * 0.55;
    canvas.drawCircle(Offset(x, y), rng.nextDouble() * 1.4 + 0.4, star);
  }
  _drawMotif(
    canvas,
    data.place.motifKey,
    Rect.fromLTWH(
      rect.left + 12,
      rect.top + 12,
      rect.width - 24,
      rect.height - 24,
    ),
    palette,
  );
  _drawRouteSilhouette(canvas, rect, route, palette);
  canvas.restore();
  canvas.drawRRect(
    rrect,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0x337A6A58),
  );
}

void _drawRouteSilhouette(
  Canvas canvas,
  Rect rect,
  Route route,
  WorldPalette palette,
) {
  final List<LatLngPoint> pts = route.coordinates;
  if (pts.length < 2) return;
  double minEle = pts.first.ele;
  double maxEle = pts.first.ele;
  for (final LatLngPoint p in pts) {
    minEle = math.min(minEle, p.ele);
    maxEle = math.max(maxEle, p.ele);
  }
  final double span = math.max(1, maxEle - minEle);
  final Path path = Path();
  final double baseY = rect.bottom - 12;
  final double topY = rect.top + rect.height * 0.62;
  for (int i = 0; i < pts.length; i += 1) {
    final double x = rect.left + rect.width * (i / (pts.length - 1));
    final double y = baseY - (pts[i].ele - minEle) / span * (baseY - topY);
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path
    ..lineTo(rect.right, rect.bottom)
    ..lineTo(rect.left, rect.bottom)
    ..close();
  canvas.drawPath(
    path,
    Paint()..color = _hex(palette.skyTop).withValues(alpha: 0.55),
  );
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = _hex(palette.ink).withValues(alpha: 0.65),
  );
}

void _drawMotif(
  Canvas canvas,
  String motifKey,
  Rect area,
  WorldPalette palette,
) {
  final Color ink = _hex(palette.ink);
  final Color accent = _hex(palette.accent);
  final Color dark = _hex(palette.skyTop);
  switch (motifKey) {
    case 'cod':
      _drawWaves(canvas, area, ink.withValues(alpha: 0.35));
      final Path fish = Path()
        ..moveTo(area.left + area.width * 0.22, area.center.dy)
        ..quadraticBezierTo(
          area.left + area.width * 0.48,
          area.top + area.height * 0.28,
          area.left + area.width * 0.72,
          area.center.dy,
        )
        ..quadraticBezierTo(
          area.left + area.width * 0.48,
          area.bottom - area.height * 0.28,
          area.left + area.width * 0.22,
          area.center.dy,
        )
        ..close();
      canvas.drawPath(fish, Paint()..color = accent.withValues(alpha: 0.9));
      canvas.drawCircle(
        Offset(area.left + area.width * 0.64, area.center.dy - 4),
        3,
        Paint()..color = dark,
      );
      break;
    case 'albatross':
      _drawWaves(canvas, area, ink.withValues(alpha: 0.35));
      final Paint bird = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = ink;
      for (int i = 0; i < 3; i += 1) {
        final double y = area.top + area.height * (0.28 + i * 0.14);
        final double x = area.left + area.width * (0.2 + i * 0.18);
        final Path p = Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 26, y - 18, x + 52, y)
          ..quadraticBezierTo(x + 78, y - 18, x + 104, y);
        canvas.drawPath(p, bird);
      }
      break;
    case 'aurora':
      _drawMountains(canvas, area, ink, dark, snow: false);
      for (int i = 0; i < 3; i += 1) {
        final Path band = Path();
        final double y = area.top + area.height * (0.16 + i * 0.12);
        band.moveTo(area.left, y);
        for (double x = 0; x <= area.width; x += 24) {
          band.quadraticBezierTo(
            area.left + x + 12,
            y + (x % 48 == 0 ? -18 : 18),
            area.left + x + 24,
            y,
          );
        }
        canvas.drawPath(
          band,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 10
            ..strokeCap = StrokeCap.round
            ..color = accent.withValues(alpha: 0.45 - i * 0.1),
        );
      }
      break;
    case 'glacier':
      _drawMountains(canvas, area, ink, dark, snow: true);
      for (int i = 0; i < 4; i += 1) {
        final double x = area.left + area.width * (0.18 + i * 0.18);
        final Path ice = Path()
          ..moveTo(x, area.bottom - 18)
          ..lineTo(x + 16, area.top + area.height * 0.48)
          ..lineTo(x + 34, area.bottom - 18)
          ..close();
        canvas.drawPath(ice, Paint()..color = accent.withValues(alpha: 0.55));
      }
      break;
    case 'sakura':
      final Paint branch = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = dark.withValues(alpha: 0.8);
      final Path b = Path()
        ..moveTo(area.left + 12, area.bottom - 18)
        ..quadraticBezierTo(
          area.left + area.width * 0.42,
          area.center.dy,
          area.right - 18,
          area.top + 26,
        );
      canvas.drawPath(b, branch);
      for (int i = 0; i < 9; i += 1) {
        final double t = i / 8;
        final double x = area.left + 12 + (area.width - 30) * t;
        final double y = area.bottom - 18 - (area.height - 44) * t;
        canvas.drawCircle(
          Offset(x + (i.isEven ? 10 : -10), y),
          7 + (i % 3) * 2,
          Paint()..color = accent.withValues(alpha: 0.85),
        );
      }
      break;
    case 'savanna':
      canvas.drawCircle(
        Offset(area.right - 46, area.top + 52),
        28,
        Paint()..color = accent.withValues(alpha: 0.85),
      );
      final Paint trunk = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = dark.withValues(alpha: 0.85);
      canvas.drawLine(
        Offset(area.left + 70, area.bottom - 16),
        Offset(area.left + 70, area.top + 70),
        trunk,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(area.left + 70, area.top + 58),
          width: 110,
          height: 34,
        ),
        Paint()..color = dark.withValues(alpha: 0.75),
      );
      break;
    case 'condor':
      _drawMountains(canvas, area, ink, dark, snow: true);
      final Paint bird = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = ink;
      final Path p = Path()
        ..moveTo(area.center.dx - 60, area.center.dy - 30)
        ..quadraticBezierTo(
          area.center.dx - 20,
          area.center.dy - 58,
          area.center.dx,
          area.center.dy - 26,
        )
        ..quadraticBezierTo(
          area.center.dx + 20,
          area.center.dy - 58,
          area.center.dx + 60,
          area.center.dy - 30,
        );
      canvas.drawPath(p, bird);
      break;
    case 'coral':
      _drawWaves(canvas, area, ink.withValues(alpha: 0.35));
      final Paint coral = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = accent.withValues(alpha: 0.9);
      for (int i = 0; i < 3; i += 1) {
        final double x = area.left + area.width * (0.28 + i * 0.2);
        canvas.drawLine(
          Offset(x, area.bottom - 20),
          Offset(x, area.top + area.height * 0.42),
          coral,
        );
        canvas.drawLine(
          Offset(x, area.top + area.height * 0.56),
          Offset(x - 16, area.top + area.height * 0.38),
          coral,
        );
        canvas.drawLine(
          Offset(x, area.top + area.height * 0.52),
          Offset(x + 16, area.top + area.height * 0.34),
          coral,
        );
      }
      break;
    case 'dune':
      _drawDunes(canvas, area, ink, accent);
      break;
    case 'fjord':
      _drawMountains(canvas, area, ink, dark, snow: true);
      _drawWaves(canvas, area, ink.withValues(alpha: 0.35));
      break;
    case 'forest':
      _drawForest(canvas, area, ink, dark);
      break;
    case 'mountain':
    default:
      _drawMountains(canvas, area, ink, dark, snow: true);
      break;
  }
}

void _drawMountains(
  Canvas canvas,
  Rect area,
  Color ink,
  Color dark, {
  required bool snow,
}) {
  final Path back = Path()
    ..moveTo(area.left, area.bottom)
    ..lineTo(area.left + area.width * 0.28, area.top + area.height * 0.36)
    ..lineTo(area.left + area.width * 0.48, area.bottom)
    ..close();
  canvas.drawPath(back, Paint()..color = dark.withValues(alpha: 0.65));
  final Path front = Path()
    ..moveTo(area.left + area.width * 0.24, area.bottom)
    ..lineTo(area.left + area.width * 0.58, area.top + area.height * 0.22)
    ..lineTo(area.right, area.bottom)
    ..close();
  canvas.drawPath(front, Paint()..color = ink.withValues(alpha: 0.75));
  if (snow) {
    final Path cap = Path()
      ..moveTo(area.left + area.width * 0.58, area.top + area.height * 0.22)
      ..lineTo(area.left + area.width * 0.66, area.top + area.height * 0.36)
      ..lineTo(area.left + area.width * 0.58, area.top + area.height * 0.32)
      ..lineTo(area.left + area.width * 0.5, area.top + area.height * 0.38)
      ..close();
    canvas.drawPath(cap, Paint()..color = const Color(0xFFF7F1E7));
  }
}

void _drawForest(Canvas canvas, Rect area, Color ink, Color dark) {
  for (int i = 0; i < 7; i += 1) {
    final double x = area.left + area.width * (0.08 + i * 0.14);
    final double h = area.height * (0.34 + (i % 3) * 0.08);
    final Path tree = Path()
      ..moveTo(x, area.bottom)
      ..lineTo(x + 18, area.bottom - h)
      ..lineTo(x + 36, area.bottom)
      ..close();
    canvas.drawPath(
      tree,
      Paint()..color = (i.isEven ? dark : ink).withValues(alpha: 0.75),
    );
  }
}

void _drawDunes(Canvas canvas, Rect area, Color ink, Color accent) {
  final Path dune = Path()
    ..moveTo(area.left, area.bottom)
    ..quadraticBezierTo(
      area.left + area.width * 0.3,
      area.top + area.height * 0.42,
      area.left + area.width * 0.62,
      area.bottom - 18,
    )
    ..quadraticBezierTo(
      area.left + area.width * 0.82,
      area.top + area.height * 0.52,
      area.right,
      area.bottom,
    )
    ..close();
  canvas.drawPath(dune, Paint()..color = accent.withValues(alpha: 0.75));
  canvas.drawPath(
    dune,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = ink.withValues(alpha: 0.5),
  );
}

void _drawWaves(Canvas canvas, Rect area, Color color) {
  final Paint wave = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..color = color;
  for (int i = 0; i < 4; i += 1) {
    final double y = area.bottom - 18 - i * 14;
    final Path p = Path()..moveTo(area.left, y);
    for (double x = 0; x <= area.width; x += 20) {
      p.quadraticBezierTo(
        area.left + x + 10,
        y + (x % 40 == 0 ? -6 : 6),
        area.left + x + 20,
        y,
      );
    }
    canvas.drawPath(p, wave);
  }
}

void _paintBackNote(
  Canvas canvas, {
  required Rect rect,
  required String text,
  required AppLocalizations l10n,
}) {
  final RRect rrect = RRect.fromRectAndRadius(rect, const Radius.circular(14));
  canvas.drawRRect(rrect, Paint()..color = const Color(0x99FFFFFF));
  canvas.drawRRect(
    rrect,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x337A6A58),
  );
  _text(
    canvas,
    l10n.postcardBackLabel,
    rect.left + 16,
    rect.top + 12,
    size: 11,
    weight: FontWeight.w600,
    color: const Color(0xFF8A5A3C),
    maxWidth: rect.width - 32,
  );
  _text(
    canvas,
    text,
    rect.left + 16,
    rect.top + 34,
    size: 16,
    family: 'PlayfairDisplay',
    color: const Color(0xFF2B241C),
    maxWidth: rect.width - 32,
    maxLines: 3,
    lineHeight: 1.45,
  );
}

WorldPalette _paletteFor(WorldPostcardData data) {
  final WorldPalette? palette = data.place.palette[data.daypart];
  if (palette != null) return palette;
  return data.place.palette['day'] ??
      const WorldPalette(
        skyTop: '#5B8DB8',
        skyBottom: '#D9E8F2',
        ink: '#1F2A33',
        accent: '#3E6B8A',
      );
}

Color _hex(String value) {
  final String raw = value.replaceFirst('#', '');
  final int? parsed = int.tryParse(raw, radix: 16);
  if (parsed == null) return const Color(0xFF2B241C);
  return Color(raw.length <= 6 ? (0xFF000000 | parsed) : parsed);
}

String _hhmm(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

String _ymd(DateTime time) =>
    '${time.year}.${time.month.toString().padLeft(2, '0')}.${time.day.toString().padLeft(2, '0')}';

void _text(
  Canvas canvas,
  String value,
  double x,
  double y, {
  double size = 18,
  FontWeight weight = FontWeight.w400,
  Color color = const Color(0xFF2B241C),
  String family = 'PlusJakartaSans',
  double maxWidth = 600,
  int maxLines = 1,
  double lineHeight = 1.3,
}) {
  final TextPainter painter = TextPainter(
    text: TextSpan(
      text: value,
      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: weight,
        fontFamily: family,
        height: lineHeight,
        fontFamilyFallback: <String>[
          ...AppFonts.sansCjkFallback,
          ...AppFonts.serifCjkFallback,
        ],
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: maxLines,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);
  painter.paint(canvas, Offset(x, y));
}
