import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../core/theme/text_styles.dart';
import '../../domain/models/encounter.dart';
import '../../domain/models/enums.dart';
import '../../l10n/generated/app_localizations.dart';

/// 解析 `#rrggbb` 调色板颜色。
Color encounterColor(String hex) {
  final String value = hex.replaceFirst('#', '');
  final int rgb = int.parse(
    value.length == 3
        ? value.split('').map((String c) => '$c$c').join()
        : value,
    radix: 16,
  );
  return Color(0xFF000000 | rgb);
}

/// 奇遇明信片的矢量画面（对齐 Web `EncounterPostcard.tsx` 的 320×180 viewBox）。
///
/// 只绘制山脊与母题剪影，天空渐变由父级 `Decoration` 提供。
class EncounterPostcardArtPainter extends CustomPainter {
  const EncounterPostcardArtPainter({
    required this.palette,
    required this.motif,
  });

  final EncounterPalette palette;
  final WildlifeMotif motif;

  @override
  void paint(Canvas canvas, Size size) {
    final double sx = size.width / 320;
    final double sy = size.height / 180;
    canvas.save();
    canvas.scale(sx, sy);

    final Color accent = encounterColor(palette.accent);
    final Color ridgeBack = encounterColor(palette.ridgeBack);
    final Color ridgeFront = encounterColor(palette.ridgeFront);

    // 日/月盘 + 光晕
    canvas.drawCircle(
      const Offset(68, 52),
      22,
      Paint()..color = accent.withValues(alpha: 0.88),
    );
    canvas.drawCircle(
      const Offset(68, 52),
      34,
      Paint()..color = accent.withValues(alpha: 0.18),
    );

    // 远景等高线
    final Paint contour = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.16);
    final Path contourA = Path()
      ..moveTo(0, 95)
      ..cubicTo(20, 80, 65, 78, 110, 85)
      ..quadraticBezierTo(160, 93, 175, 88)
      ..cubicTo(230, 78, 270, 82, 320, 76);
    canvas.drawPath(contourA, contour);
    final Path contourB = Path()
      ..moveTo(0, 108)
      ..cubicTo(25, 95, 70, 92, 120, 99)
      ..quadraticBezierTo(165, 106, 185, 102)
      ..cubicTo(240, 92, 280, 96, 320, 92);
    canvas.drawPath(
      contourB,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.12),
    );

    // 后山脊
    final Path back = Path()
      ..moveTo(0, 180)
      ..lineTo(0, 116)
      ..lineTo(58, 84)
      ..lineTo(126, 118)
      ..lineTo(194, 74)
      ..lineTo(268, 112)
      ..lineTo(320, 92)
      ..lineTo(320, 180)
      ..close();
    canvas.drawPath(back, Paint()..color = ridgeBack);

    // 前山脊
    final Path front = Path()
      ..moveTo(0, 180)
      ..lineTo(0, 138)
      ..lineTo(44, 122)
      ..lineTo(114, 146)
      ..lineTo(176, 114)
      ..lineTo(244, 134)
      ..lineTo(320, 118)
      ..lineTo(320, 180)
      ..close();
    canvas.drawPath(front, Paint()..color = ridgeFront);

    _paintMotif(canvas, accent);

    canvas.restore();
  }

  void _paintMotif(Canvas canvas, Color accent) {
    if (motif == WildlifeMotif.vista) {
      canvas.drawCircle(
        const Offset(242, 54),
        14,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = accent,
      );
      canvas.drawCircle(
        const Offset(242, 54),
        14,
        Paint()..color = accent.withValues(alpha: 0.22),
      );
      final Paint rays = Paint()
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = accent.withValues(alpha: 0.7);
      canvas.drawLine(const Offset(214, 54), const Offset(224, 54), rays);
      canvas.drawLine(const Offset(260, 54), const Offset(270, 54), rays);
      canvas.drawLine(const Offset(242, 26), const Offset(242, 36), rays);
      canvas.drawLine(const Offset(242, 72), const Offset(242, 82), rays);
      return;
    }

    final bool bird = <WildlifeMotif>{
      WildlifeMotif.chough,
      WildlifeMotif.falcon,
      WildlifeMotif.ptarmigan,
      WildlifeMotif.vulture,
      WildlifeMotif.stork,
      WildlifeMotif.crane,
    }.contains(motif);
    final bool horned = <WildlifeMotif>{
      WildlifeMotif.ibex,
      WildlifeMotif.bharal,
      WildlifeMotif.gazelle,
      WildlifeMotif.muskdeer,
    }.contains(motif);

    canvas.save();
    if (bird) {
      canvas.translate(205, 42);
      final Path body = Path()
        ..moveTo(4, 22)
        ..cubicTo(16, 8, 28, 8, 38, 18)
        ..cubicTo(48, 8, 60, 8, 72, 20)
        ..cubicTo(58, 16, 46, 18, 38, 25)
        ..cubicTo(28, 18, 16, 16, 4, 22)
        ..close();
      canvas.drawPath(body, Paint()..color = accent.withValues(alpha: 0.92));
      canvas.drawCircle(const Offset(38, 23), 3.2, Paint()..color = accent);
      final Path beak = Path()
        ..moveTo(41, 23)
        ..lineTo(49, 21)
        ..lineTo(41, 25)
        ..close();
      canvas.drawPath(beak, Paint()..color = accent.withValues(alpha: 0.85));
    } else if (horned) {
      canvas.translate(216, 86);
      canvas.drawOval(
        const Rect.fromLTRB(9, 11, 35, 25),
        Paint()..color = accent,
      );
      final Paint legs = Paint()
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = accent;
      canvas.drawLine(const Offset(12, 22), const Offset(10, 34), legs);
      canvas.drawLine(const Offset(18, 22), const Offset(17, 34), legs);
      canvas.drawLine(const Offset(27, 22), const Offset(28, 34), legs);
      canvas.drawLine(const Offset(33, 22), const Offset(35, 34), legs);
      canvas.drawPath(
        Path()
          ..moveTo(31, 15)
          ..lineTo(38, 7)
          ..lineTo(43, 9)
          ..lineTo(36, 18)
          ..close(),
        Paint()..color = accent,
      );
      canvas.drawPath(
        Path()
          ..moveTo(36, 7)
          ..cubicTo(32, -4, 20, -6, 15, 1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..color = accent,
      );
    } else {
      canvas.translate(218, 92);
      canvas.drawOval(
        const Rect.fromLTRB(9, 8.5, 31, 23.5),
        Paint()..color = accent,
      );
      canvas.drawCircle(const Offset(31, 11), 5.5, Paint()..color = accent);
      canvas.drawCircle(const Offset(30, 4.5), 2, Paint()..color = accent);
      canvas.drawCircle(const Offset(34, 5.5), 2, Paint()..color = accent);
      canvas.drawPath(
        Path()
          ..moveTo(10, 17)
          ..cubicTo(2, 11, 2, 2, 10, 3)
          ..cubicTo(14, 4, 13, 11, 12, 16)
          ..close(),
        Paint()..color = accent.withValues(alpha: 0.9),
      );
      final Paint legs = Paint()
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..color = accent;
      canvas.drawLine(const Offset(14, 21), const Offset(13, 28), legs);
      canvas.drawLine(const Offset(26, 21), const Offset(27, 28), legs);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(EncounterPostcardArtPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.motif != motif;
}

/// 720×900 明信片 PNG（对齐 Web `renderPostcardDataUrl` 的 canvas 布局）。
///
/// [l10n] 缺省回落到简体中文，便于测试与预览直接调用。
Future<Uint8List> renderEncounterPostcardPng({
  required TrailEncounter encounter,
  required String routeName,
  required String nickname,
  DateTime? date,
  AppLocalizations? l10n,
}) async {
  final AppLocalizations t = l10n ?? lookupAppLocalizations(const Locale('zh'));
  const int width = 720;
  const int height = 900;
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);

  // 纸面与边框
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 720, 900),
    Paint()..color = const Color(0xFFF6F4EE),
  );
  canvas.drawRect(
    const Rect.fromLTWH(28, 28, 664, 844),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0x1F111112),
  );

  final Color skyTop = encounterColor(encounter.palette.skyTop);
  final Color skyBottom = encounterColor(encounter.palette.skyBottom);
  final Color accent = encounterColor(encounter.palette.accent);
  final Color ridgeBack = encounterColor(encounter.palette.ridgeBack);
  final Color ridgeFront = encounterColor(encounter.palette.ridgeFront);

  // 天空渐变画面
  canvas.drawRect(
    const Rect.fromLTWH(52, 52, 616, 420),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(52, 52),
        const Offset(52, 472),
        <Color>[skyTop, skyBottom],
      ),
  );

  canvas.drawCircle(const Offset(170, 160), 42, Paint()..color = accent);

  // 后山脊
  final Path back = Path()
    ..moveTo(52, 472)
    ..lineTo(52, 330)
    ..lineTo(175, 250)
    ..lineTo(310, 325)
    ..lineTo(445, 225)
    ..lineTo(580, 310)
    ..lineTo(668, 270)
    ..lineTo(668, 472)
    ..close();
  canvas.drawPath(back, Paint()..color = ridgeBack);

  // 前山脊
  final Path front = Path()
    ..moveTo(52, 472)
    ..lineTo(52, 382)
    ..lineTo(145, 345)
    ..lineTo(285, 398)
    ..lineTo(410, 322)
    ..lineTo(545, 372)
    ..lineTo(668, 338)
    ..lineTo(668, 472)
    ..close();
  canvas.drawPath(front, Paint()..color = ridgeFront);

  // 圆形邮戳
  canvas.drawCircle(
    const Offset(590, 560),
    44,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0x73111112),
  );
  _drawText(
    canvas,
    '${encounter.elevationM.round()}M',
    590,
    548,
    size: 13,
    weight: FontWeight.w600,
    color: const Color(0xFF111112),
    family: 'JetBrainsMono',
    align: TextAlign.center,
    maxWidth: 80,
  );
  _drawText(
    canvas,
    'FOCUSTRAIL',
    590,
    568,
    size: 11,
    color: const Color(0xFF111112),
    family: 'PlusJakartaSans',
    align: TextAlign.center,
    maxWidth: 90,
  );

  // 文字区
  _drawText(
    canvas,
    '$routeName · ${encounter.milestoneName}',
    56,
    526,
    size: 18,
    weight: FontWeight.w500,
    color: const Color(0xFF6B6B72),
    family: 'JetBrainsMono',
    maxWidth: 380,
  );
  _drawText(
    canvas,
    encounter.title,
    56,
    564,
    size: 40,
    weight: FontWeight.w600,
    color: const Color(0xFF111112),
    family: 'PlayfairDisplay',
    maxWidth: 500,
  );
  _drawText(
    canvas,
    encounter.subtitle,
    56,
    630,
    size: 18,
    color: const Color(0xFF55555C),
    family: 'JetBrainsMono',
    maxWidth: 560,
  );

  double y = 690;
  for (final String line in _wrap(encounter.story, size: 22, maxWidth: 590)) {
    _drawText(
      canvas,
      line,
      56,
      y,
      size: 22,
      color: const Color(0xFF2D2D32),
      family: 'PlusJakartaSans',
      maxWidth: 590,
    );
    y += 34;
  }

  final DateTime local = (date ?? DateTime.now()).toLocal();
  _drawText(
    canvas,
    t.posterPostcardCollector(nickname),
    56,
    832,
    size: 18,
    color: const Color(0xFF7C7C84),
    family: 'PlusJakartaSans',
    maxWidth: 260,
  );
  _drawText(
    canvas,
    t.posterDateYmd(local.year, local.month, local.day),
    664,
    832,
    size: 18,
    color: const Color(0xFF7C7C84),
    family: 'PlusJakartaSans',
    align: TextAlign.right,
    maxWidth: 200,
    anchorRight: true,
  );

  final ui.Image image = await recorder.endRecording().toImage(width, height);
  final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (data == null) {
    throw StateError(t.posterPostcardFailed);
  }
  return data.buffer.asUint8List();
}

TextPainter _painter(
  String value, {
  required double size,
  required FontWeight weight,
  required Color color,
  required String family,
  required TextAlign align,
  required double maxWidth,
}) {
  final TextPainter painter = TextPainter(
    text: TextSpan(
      text: value,
      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: weight,
        fontFamily: family,
        fontFamilyFallback: <String>[
          ...AppFonts.sansCjkFallback,
          ...AppFonts.serifCjkFallback,
        ],
      ),
    ),
    textDirection: TextDirection.ltr,
    textAlign: align,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);
  return painter;
}

void _drawText(
  Canvas canvas,
  String value,
  double x,
  double baselineY, {
  double size = 18,
  FontWeight weight = FontWeight.w400,
  Color color = const Color(0xFF111112),
  String family = 'PlusJakartaSans',
  TextAlign align = TextAlign.left,
  double maxWidth = 600,
  bool anchorRight = false,
}) {
  final TextPainter painter = _painter(
    value,
    size: size,
    weight: weight,
    color: color,
    family: family,
    align: align,
    maxWidth: maxWidth,
  );
  final double dx = anchorRight
      ? x - painter.width
      : (align == TextAlign.center ? x - painter.width / 2 : x);
  painter.paint(canvas, Offset(dx, baselineY));
}

/// 按测量宽度逐字换行（Web 用 `ctx.measureText` 做同样的事）。
List<String> _wrap(
  String text, {
  required double size,
  required double maxWidth,
}) {
  final List<String> lines = <String>[];
  String line = '';
  for (final String ch in text.split('')) {
    final String test = '$line$ch';
    final TextPainter painter = _painter(
      test,
      size: size,
      weight: FontWeight.w400,
      color: const Color(0xFF2D2D32),
      family: 'PlusJakartaSans',
      align: TextAlign.left,
      maxWidth: maxWidth,
    );
    if (painter.width > maxWidth && line.isNotEmpty) {
      lines.add(line);
      line = ch;
    } else {
      line = test;
    }
  }
  if (line.trim().isNotEmpty) lines.add(line);
  return lines;
}
