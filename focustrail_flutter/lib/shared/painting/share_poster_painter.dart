import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart' hide Route;

import '../../core/theme/text_styles.dart';
import '../../domain/models/focus_session.dart';
import '../../domain/models/journal_entry.dart';
import '../../domain/models/route.dart';
import '../../domain/support/format.dart';
import '../../l10n/generated/app_localizations.dart';

/// 720×960 分享海报（对齐 `SettlementView.tsx` 的 canvas 绘制）。
///
/// [l10n] 缺省回落到简体中文，便于测试与预览直接调用。
Future<Uint8List> renderSharePosterPng({
  required Route route,
  required FocusSession session,
  required String tagName,
  required String nickname,
  required double progressPct,
  JournalEntry? journal,
  DateTime? date,
  AppLocalizations? l10n,
}) async {
  final AppLocalizations t = l10n ?? lookupAppLocalizations(const Locale('zh'));
  const int width = 720;
  const int height = 960;
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  const Rect rect = Rect.fromLTWH(0, 0, 720, 960);

  canvas.drawRect(rect, Paint()..color = const Color(0xFF0B0B0C));

  final Paint border = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..color = const Color(0x29FFFFFF);
  canvas.drawRect(const Rect.fromLTWH(36, 36, 648, 888), border);

  void text(
    String value,
    double x,
    double y, {
    double size = 20,
    FontWeight weight = FontWeight.w400,
    Color color = const Color(0xFFF5F5F3),
    String family = 'PlusJakartaSans',
    double maxWidth = 600,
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
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, Offset(x, y));
  }

  text(
    'FOCUSTRAIL · $tagName',
    72,
    96,
    size: 20,
    weight: FontWeight.w500,
    color: const Color(0xFF8C8C92),
  );
  text(
    route.name,
    72,
    164,
    size: 46,
    weight: FontWeight.w600,
    family: 'PlayfairDisplay',
  );
  text(
    '${route.region}  ·  ${route.englishName}',
    72,
    214,
    size: 22,
    color: const Color(0xFFA1A1A8),
  );
  text(
    '+${formatDistance(session.metersEarned)}',
    72,
    330,
    size: 92,
    weight: FontWeight.w600,
    family: 'JetBrainsMono',
  );
  text(
    t.posterShareFocus(
      (session.effectiveSeconds / 60).round().clamp(1, 1 << 31),
      progressPct.toStringAsFixed(1),
    ),
    72,
    456,
    size: 24,
    color: const Color(0xFF8C8C92),
  );

  canvas.drawRect(
    const Rect.fromLTWH(72, 540, 576, 8),
    Paint()..color = const Color(0xFF222226),
  );
  canvas.drawRect(
    Rect.fromLTWH(72, 540, 576 * (progressPct / 100).clamp(0.0, 1.0), 8),
    Paint()..color = const Color(0xFFF5F5F3),
  );

  if (journal != null) {
    text(
      '「${journal.title}」',
      72,
      590,
      size: 24,
      weight: FontWeight.w500,
      family: 'PlayfairDisplay',
      color: const Color(0xFFE4E4E7),
      maxWidth: 576,
    );
    final String excerpt = journal.content.replaceAll(RegExp(r'\n+'), ' ');
    final int cut = excerpt.length > 62 ? 62 : excerpt.length;
    final String first = excerpt.substring(0, cut > 28 ? 28 : cut);
    final String second = cut > 28 ? excerpt.substring(28, cut) : '';
    text(
      first,
      72,
      638,
      size: 20,
      color: const Color(0xFFA1A1A8),
      maxWidth: 576,
    );
    if (second.isNotEmpty) {
      text(
        second,
        72,
        670,
        size: 20,
        color: const Color(0xFFA1A1A8),
        maxWidth: 576,
      );
    }
  }

  final DateTime local = (date ?? DateTime.now()).toLocal();
  text(
    t.posterDateYmd(local.year, local.month, local.day),
    72,
    850,
    size: 20,
    color: const Color(0xFF8C8C92),
  );
  text(
    nickname,
    560,
    850,
    size: 20,
    color: const Color(0xFF8C8C92),
    maxWidth: 100,
  );

  final ui.Image image = await recorder.endRecording().toImage(width, height);
  final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (data == null) {
    throw StateError(t.posterShareFailed);
  }
  return data.buffer.asUint8List();
}
