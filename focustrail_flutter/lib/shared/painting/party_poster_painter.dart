import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart' hide Route;

import '../../core/utils/format.dart';
import '../../domain/models/route.dart';

/// 结伴合影海报中的一个成员（用于绘制头像与每人里程）。
class PartyPosterMember {
  const PartyPosterMember({
    required this.nickname,
    required this.runMeters,
    required this.isSelf,
    this.avatarId = 'soft',
    this.subtitle,
  });

  final String nickname;
  final double runMeters;
  final bool isSelf;
  final String avatarId;
  final String? subtitle;
}

/// 720×960「结伴合影」多人海报（黑底、重叠头像、队伍统计、每人里程）。
Future<Uint8List> renderPartyPosterPng({
  required Route route,
  required List<PartyPosterMember> members,
  required double teamTotalMeters,
  required int partnerCount,
  required double progressPct,
  DateTime? date,
}) async {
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
          fontFamilyFallback: const <String>['NotoSansSC', 'NotoSerifSC'],
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, Offset(x, y));
  }

  text(
    '结伴合影 · PARTY TREK',
    72,
    92,
    size: 20,
    weight: FontWeight.w500,
    color: const Color(0xFF8C8C92),
  );

  final double totalPeople = members.length.toDouble();
  const double avatarSize = 96;
  const double overlap = 28;
  final double rowWidth = members.isEmpty
      ? 0
      : avatarSize + (totalPeople - 1) * (avatarSize - overlap);
  double ax = 72 + (576 - rowWidth) / 2;
  const double avatarTop = 168;
  for (final PartyPosterMember member in members) {
    _drawAvatar(
      canvas,
      center: Offset(ax + avatarSize / 2, avatarTop + avatarSize / 2),
      size: avatarSize,
      self: member.isSelf,
    );
    ax += avatarSize - overlap;
  }

  text(
    route.name,
    72,
    300,
    size: 50,
    weight: FontWeight.w600,
    family: 'PlayfairDisplay',
  );
  final DateTime local = (date ?? DateTime.now()).toLocal();
  final String dateStr =
      '${local.year}.${pad2(local.month)}.${pad2(local.day)}';
  text(
    '$dateStr  ·  $partnerCount 人同行  ·  ${route.distanceKm.toStringAsFixed(1)}km',
    72,
    366,
    size: 22,
    color: const Color(0xFFA1A1A8),
  );

  text(
    formatDistance(teamTotalMeters),
    72,
    452,
    size: 88,
    weight: FontWeight.w600,
    family: 'JetBrainsMono',
  );
  text(
    '队伍总里程 · 队伍进度 ${progressPct.toStringAsFixed(1)}%',
    72,
    566,
    size: 24,
    color: const Color(0xFF8C8C92),
  );

  canvas.drawRect(
    const Rect.fromLTWH(72, 626, 576, 8),
    Paint()..color = const Color(0xFF222226),
  );
  canvas.drawRect(
    Rect.fromLTWH(72, 626, 576 * (progressPct / 100).clamp(0.0, 1.0), 8),
    Paint()..color = const Color(0xFFF5F5F3),
  );

  final double rowTop = members.length >= 4 ? 656.0 : 666.0;
  final double rowStep = members.length >= 4 ? 50.0 : 56.0;
  double rowY = rowTop;
  for (final PartyPosterMember member in members) {
    _drawAvatar(
      canvas,
      center: Offset(92, rowY + 18),
      size: 40,
      self: member.isSelf,
    );
    text(member.nickname, 128, rowY + 2, size: 22, weight: FontWeight.w500);
    if (member.subtitle != null && member.subtitle!.isNotEmpty) {
      text(
        member.subtitle!,
        128,
        rowY + 30,
        size: 16,
        color: const Color(0xFF8C8C92),
      );
    }
    final String km = (member.runMeters / 1000).toStringAsFixed(1);
    final TextPainter kmPainter = TextPainter(
      text: TextSpan(
        text: '$km km',
        style: const TextStyle(
          color: Color(0xFFF5F5F3),
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontFamily: 'JetBrainsMono',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    kmPainter.paint(canvas, Offset(648 - kmPainter.width, rowY + 6));
    rowY += rowStep;
  }

  text(
    '今天，你们一起走了 ${formatDistance(teamTotalMeters)}',
    72,
    902,
    size: 20,
    color: const Color(0xFF8C8C92),
  );

  final ui.Image image = await recorder.endRecording().toImage(width, height);
  final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (data == null) {
    throw StateError('结伴合影生成失败');
  }
  return data.buffer.asUint8List();
}

void _drawAvatar(
  Canvas canvas, {
  required Offset center,
  required double size,
  required bool self,
}) {
  final Paint fill = Paint()
    ..color = self ? const Color(0xFFFFFFFF) : const Color(0x2EFFFFFF);
  final Paint ring = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..color = self ? const Color(0xFFFFFFFF) : const Color(0x66FFFFFF);
  canvas.drawCircle(center, size / 2, fill);
  canvas.drawCircle(center, size / 2, ring);
  _drawHikerGlyph(
    canvas,
    center: center,
    size: size * 0.56,
    color: self ? const Color(0xFF111113) : const Color(0xFFFFFFFF),
  );
}

void _drawHikerGlyph(
  Canvas canvas, {
  required Offset center,
  required double size,
  required Color color,
}) {
  final double k = size / 32;
  final double left = center.dx - size / 2;
  final double top = center.dy - size / 2;
  canvas.save();
  canvas.translate(left, top);
  canvas.scale(k);
  final Paint paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  canvas.drawCircle(const Offset(16, 9), 4.2, paint);
  final Path body = Path()
    ..moveTo(16, 13.4)
    ..lineTo(16, 20.6)
    ..moveTo(16, 15.5)
    ..lineTo(11.5, 21)
    ..moveTo(16, 15.5)
    ..lineTo(20.5, 21)
    ..moveTo(16, 20.6)
    ..lineTo(13, 27.6)
    ..moveTo(16, 20.6)
    ..lineTo(19, 27.6)
    ..moveTo(24.6, 9.5)
    ..lineTo(24.6, 23);
  canvas.drawPath(body, paint);
  canvas.restore();
}