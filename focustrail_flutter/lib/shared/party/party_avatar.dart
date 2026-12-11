import 'package:flutter/widgets.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/generated/app_localizations.dart';

/// 预设「黑白徒步小人」头像（等待厅 / 地图 / 合影共用）。
///
/// [avatarId] 对应预设变体：`dark`（深底）、`mid`、`soft`、`plain`（浅底）。
/// 纯灰度实现，不引入任何彩色。
///
/// 放在 `shared/` 而非某个 feature 内，是因为它同时被 `features/party`、
/// `features/focus_session` 与 `shared/map` 复用（feature 之间禁止互相 import）。
class PartyAvatar extends StatelessWidget {
  const PartyAvatar({
    super.key,
    required this.avatarId,
    this.size = 44,
    this.semanticsLabel,
  });

  final String avatarId;
  final double size;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final bool strong = avatarId == 'dark';
    final double mix = switch (avatarId) {
      'mid' => 0.16,
      'soft' => 0.09,
      _ => 0.05,
    };
    final Color bg = strong
        ? tokens.ctaBg
        : Color.lerp(tokens.bgSurface, tokens.inkPrimary, mix)!;
    final Color fg = strong ? tokens.ctaInk : tokens.inkPrimary;

    return Semantics(
      image: true,
      label:
          semanticsLabel ?? AppLocalizations.of(context).partyAvatarSemantics,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(color: strong ? tokens.ctaBg : tokens.hairline),
        ),
        child: Center(
          child: CustomPaint(
            size: Size(size * 0.6, size * 0.6),
            painter: HikerGlyphPainter(color: fg),
          ),
        ),
      ),
    );
  }
}

/// 极简徒步小人线描（对齐 design-demo 的 `viewBox 0 0 32 32`）。
class HikerGlyphPainter extends CustomPainter {
  HikerGlyphPainter({required this.color, this.strokeWidth = 1.6});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final double k = size.width / 32;
    canvas.save();
    canvas.scale(k);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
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

  @override
  bool shouldRepaint(covariant HikerGlyphPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
