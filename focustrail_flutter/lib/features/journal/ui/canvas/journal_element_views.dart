import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../domain/models/journal_models.dart';
import 'doodle_painter.dart';
import 'journal_canvas_palette.dart';

/// 手账字体族映射（index.css font-journal-* 直译）。
String journalFontFamily(JournalFontStyle style) => switch (style) {
  JournalFontStyle.handwriting => 'MaShanZheng',
  JournalFontStyle.literary => 'NotoSerifSC',
  JournalFontStyle.playful => 'ZCOOLKuaiLe',
  JournalFontStyle.retro => 'ZCOOLXiaoWei',
};

TextStyle _journalTextStyle({
  double? fontSize,
  FontWeight? fontWeight,
  double? height,
  double? letterSpacing,
  Color? color,
  String? fontFamily,
  FontStyle? fontStyle,
  TextDecoration? decoration,
}) => TextStyle(
  fontSize: fontSize,
  fontWeight: fontWeight,
  height: height,
  letterSpacing: letterSpacing,
  color: color,
  fontStyle: fontStyle,
  decoration: decoration,
  fontFamily: fontFamily,
  fontFamilyFallback: const <String>['NotoSansSC', 'NotoSerifSC'],
);

/// 画布作用域：纸底/字体/路线数据（地图元素需要 trip）。
class JournalCanvasScope extends InheritedWidget {
  const JournalCanvasScope({
    super.key,
    required this.paperStyle,
    required this.fontStyle,
    required this.trip,
    required super.child,
  });

  final JournalPaperStyle paperStyle;
  final JournalFontStyle fontStyle;
  final TripData trip;

  static JournalCanvasScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<JournalCanvasScope>()!;

  @override
  bool updateShouldNotify(JournalCanvasScope oldWidget) =>
      paperStyle != oldWidget.paperStyle ||
      fontStyle != oldWidget.fontStyle ||
      trip != oldWidget.trip;
}

/// 12 种画布元素的 widget 渲染（JournalCanvas.tsx renderElementBody 逐段直译，
/// 装饰色经黑白灰重映射；照片 src 为项目内 asset，加载失败画占位底）。
class JournalElementView extends StatelessWidget {
  const JournalElementView({super.key, required this.element});

  final JournalElement element;

  @override
  Widget build(BuildContext context) {
    return switch (element) {
      final JournalHeaderElement e => _buildHeader(context, e),
      final JournalMapElement e => _buildMap(context, e),
      final JournalPhotoElement e => _buildPhoto(context, e),
      final JournalHighlightsElement e => _buildHighlights(context, e),
      final JournalScheduleElement e => _buildSchedule(context, e),
      final JournalEditorialProseElement e => _buildProse(context, e),
      final JournalMinimalCaptionElement e => _buildCaption(context, e),
      final JournalStickyNoteElement e => _buildSticky(context, e),
      final JournalTornNoteElement e => _buildTorn(context, e),
      final JournalTicketElement e => _buildTicket(context, e),
      final JournalStampElement e => _buildStamp(context, e),
      final JournalDoodleElement e => _buildDoodle(context, e),
    };
  }

  Widget _buildHeader(BuildContext context, JournalHeaderElement e) {
    final JournalCanvasScope scope = JournalCanvasScope.of(context);
    final bool dark = JournalCanvasPalette.isDarkPaper(scope.paperStyle);
    final Color primary = JournalCanvasPalette.inkPrimary(scope.paperStyle);
    final Color secondary = JournalCanvasPalette.inkSecondary(scope.paperStyle);
    final Color accent = JournalCanvasPalette.inkAccent(scope.paperStyle);
    final String family = journalFontFamily(scope.fontStyle);

    final JournalHeaderVariant variant =
        e.variant ?? JournalHeaderVariant.badge;
    switch (variant) {
      case JournalHeaderVariant.minimal:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (e.kicker != null)
              Text(
                e.kicker!,
                textAlign: TextAlign.center,
                style: _journalTextStyle(
                  fontSize: 10,
                  letterSpacing: 2.2,
                  color: secondary,
                  fontFamily: 'PlusJakartaSans',
                ),
              ),
            Text(
              e.title,
              textAlign: TextAlign.center,
              style: _journalTextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                height: 1.25,
                color: primary,
                fontFamily: family,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              e.subtitle,
              textAlign: TextAlign.center,
              style: _journalTextStyle(
                fontSize: 12,
                letterSpacing: 1,
                color: secondary,
                fontFamily: family,
              ),
            ),
          ],
        );
      case JournalHeaderVariant.editorial:
      case JournalHeaderVariant.darkroom:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (e.kicker != null)
              Text(
                e.kicker!,
                style: _journalTextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.9,
                  color: variant == JournalHeaderVariant.darkroom
                      ? JournalCanvasPalette.remapDecorative(
                          const Color(0xFFE4C07A),
                        )
                      : accent,
                  fontFamily: 'PlusJakartaSans',
                ),
              ),
            Text(
              e.title,
              style: _journalTextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w700,
                height: 1.25,
                color: primary,
                fontFamily: family,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: e.width,
              padding: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: JournalCanvasPalette.ruleLine(scope.paperStyle),
                  ),
                ),
              ),
              child: Text(
                e.subtitle,
                style: _journalTextStyle(
                  fontSize: 12.5,
                  color: secondary,
                  fontFamily: family,
                ),
              ),
            ),
          ],
        );
      case JournalHeaderVariant.badge:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: dark
                        ? const Color(0xFFB8B4A8)
                        : const Color(0xFF1C1D1B),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    e.dayNumber,
                    style: _journalTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: dark
                          ? const Color(0xFF1C1D1B)
                          : const Color(0xFFFFFFFF),
                      fontFamily: 'PlusJakartaSans',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    e.title,
                    style: _journalTextStyle(
                      fontSize: 28,
                      height: 1.25,
                      color: primary,
                      fontFamily: family,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.only(left: 38),
              child: Text(
                e.subtitle,
                style: _journalTextStyle(
                  fontSize: 15,
                  color: secondary,
                  fontFamily: family,
                ),
              ),
            ),
          ],
        );
    }
  }

  Widget _buildMap(BuildContext context, JournalMapElement e) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: e.width,
        height: e.height,
        child: CustomPaint(
          painter: _RouteMapPainter(e, JournalCanvasScope.of(context).trip),
        ),
      ),
    );
  }

  Widget _buildPhoto(BuildContext context, JournalPhotoElement e) {
    final JournalCanvasScope scope = JournalCanvasScope.of(context);
    final bool dark = JournalCanvasPalette.isDarkPaper(scope.paperStyle);
    final Color secondary = JournalCanvasPalette.inkSecondary(scope.paperStyle);
    final String family = journalFontFamily(scope.fontStyle);
    final double roundClipSize = math.min(e.width, e.height);
    final double imageHeight = switch (e.frameStyle) {
      JournalPhotoFrameStyle.editorialMat => math.max(82.0, e.height - 34),
      JournalPhotoFrameStyle.filmStrip => math.max(78.0, e.height - 36),
      JournalPhotoFrameStyle.postcard => math.max(82.0, e.height - 34),
      JournalPhotoFrameStyle.polaroid => math.max(82.0, e.height - 32),
      JournalPhotoFrameStyle.roundClip => roundClipSize,
      _ => e.height,
    };

    final Widget image = ClipRect(
      child: SizedBox(
        width: double.infinity,
        height: imageHeight,
        child: Image.asset(
          e.src,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: dark ? const Color(0xFF3A3D3B) : const Color(0xFFEAE8E1),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(12),
            child: Text(
              e.alt,
              textAlign: TextAlign.center,
              style: _journalTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: secondary,
                fontFamily: family,
              ),
            ),
          ),
        ),
      ),
    );

    switch (e.frameStyle) {
      case JournalPhotoFrameStyle.editorialMat:
        return Container(
          width: e.width,
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF2B2E2C) : const Color(0xFFFDFCF9),
            border: Border.all(
              color: dark ? const Color(0x1FFFFFFF) : const Color(0xFFE4E0D6),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              image,
              const SizedBox(height: 8),
              Text(
                e.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _journalTextStyle(
                  fontSize: 10.5,
                  letterSpacing: 1,
                  color: secondary,
                  fontFamily: family,
                ),
              ),
            ],
          ),
        );
      case JournalPhotoFrameStyle.filmStrip:
        return Container(
          width: e.width,
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 20),
          decoration: BoxDecoration(
            color: const Color(0xFF151716),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                children: <Widget>[
                  Container(
                    height: imageHeight,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0x1AFFFFFF)),
                    ),
                    child: image,
                  ),
                  Positioned(
                    top: 4,
                    left: 4,
                    right: 4,
                    child: SizedBox(height: 8, child: _sprockets()),
                  ),
                  Positioned(
                    bottom: 4,
                    left: 4,
                    right: 4,
                    child: SizedBox(height: 8, child: _sprockets()),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  Text(
                    e.filmCode ?? '24A',
                    style: _journalTextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.2,
                      color: const Color(0xFFB8B4A8),
                      fontFamily: 'PlusJakartaSans',
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      e.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _journalTextStyle(
                        fontSize: 8.5,
                        color: const Color(0xFFD4D0C5),
                        fontFamily: family,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      case JournalPhotoFrameStyle.postcard:
        return Container(
          width: e.width,
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 24),
          decoration: BoxDecoration(
            color: const Color(0xFFFCF9F2),
            border: Border.all(color: const Color(0xFFDED5C5)),
          ),
          child: Stack(
            children: <Widget>[
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    height: imageHeight,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFEAE2D3)),
                    ),
                    child: image,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          e.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _journalTextStyle(
                            fontSize: 10.5,
                            color: const Color(0xFF6A5E52),
                            fontFamily: family,
                          ),
                        ),
                      ),
                      Text(
                        'PAR AVION',
                        style: _journalTextStyle(
                          fontSize: 9,
                          letterSpacing: 1.3,
                          color: const Color(0xFF8A8378),
                          fontFamily: 'PlusJakartaSans',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Positioned(top: 12, right: 12, child: _AirMailMark()),
            ],
          ),
        );
      case JournalPhotoFrameStyle.polaroid:
        return Container(
          width: e.width,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
          color: const Color(0xFFFDFCF9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              image,
              const SizedBox(height: 6),
              Text(
                e.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: _journalTextStyle(
                  fontSize: 11,
                  color: const Color(0xFF595852),
                  fontFamily: family,
                ),
              ),
            ],
          ),
        );
      case JournalPhotoFrameStyle.roundClip:
        return SizedBox(
          width: roundClipSize,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 34,
                height: 14,
                child: CustomPaint(painter: _BinderClipPainter()),
              ),
              Container(
                width: roundClipSize,
                height: roundClipSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFDFCF9), width: 4),
                ),
                child: ClipOval(child: image),
              ),
            ],
          ),
        );
      case JournalPhotoFrameStyle.dieCut:
        return SizedBox(
          width: e.width,
          height: e.height,
          child: ClipPath(clipper: _DieCutClipper(), child: image),
        );
      case JournalPhotoFrameStyle.washiTape:
        return SizedBox(
          width: e.width,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                height: e.height,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xE6FFFFFF), width: 2),
                ),
                child: image,
              ),
              Positioned(
                top: -10,
                left: -12,
                child: _Tape(
                  style: e.tapeStyle,
                  width: 64,
                  height: 20,
                  angle: -32,
                ),
              ),
              Positioned(
                bottom: -8,
                right: -8,
                child: _Tape(
                  style: e.tapeStyle,
                  width: 56,
                  height: 16,
                  angle: -35,
                  opacity: 0.9,
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _sprockets() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double period = 20;
        const double holeWidth = 8;
        final int count = (constraints.maxWidth / period).floor();
        return ClipRect(
          child: Row(
            children: <Widget>[
              for (int i = 0; i < count; i++)
                Container(
                  width: holeWidth,
                  height: 8,
                  margin: const EdgeInsets.only(right: period - holeWidth),
                  color: const Color(0xD9F4F0E8),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHighlights(BuildContext context, JournalHighlightsElement e) {
    final JournalCanvasScope scope = JournalCanvasScope.of(context);
    final Color primary = JournalCanvasPalette.inkPrimary(scope.paperStyle);
    final Color accent = JournalCanvasPalette.inkAccent(scope.paperStyle);
    final String family = journalFontFamily(scope.fontStyle);
    final String bullet = switch (e.bulletStyle ?? JournalBulletStyle.star) {
      JournalBulletStyle.star => '★',
      JournalBulletStyle.dash => '—',
      JournalBulletStyle.dot => '·',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          e.heading,
          style: _journalTextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: accent,
            fontFamily: family,
          ),
        ),
        const SizedBox(height: 6),
        for (final String item in e.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  bullet,
                  style: _journalTextStyle(
                    fontSize: 12,
                    color: primary,
                    fontFamily: family,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: _journalTextStyle(
                      fontSize: 14.5,
                      height: 1.35,
                      color: primary,
                      fontFamily: family,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSchedule(BuildContext context, JournalScheduleElement e) {
    final JournalCanvasScope scope = JournalCanvasScope.of(context);
    final Color primary = JournalCanvasPalette.inkPrimary(scope.paperStyle);
    final Color secondary = JournalCanvasPalette.inkSecondary(scope.paperStyle);
    final Color accent = JournalCanvasPalette.inkAccent(scope.paperStyle);
    final String family = journalFontFamily(scope.fontStyle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          e.dayLabel,
          style: _journalTextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: secondary,
            fontFamily: family,
          ),
        ),
        const SizedBox(height: 10),
        for (final JournalScheduleItem item in e.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 52,
                  child: Text(
                    item.time,
                    style: _journalTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: accent,
                      fontFamily: 'PlusJakartaSans',
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        item.title,
                        style: _journalTextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          height: 1.25,
                          color: primary,
                          fontFamily: family,
                        ),
                      ),
                      Text(
                        item.sub,
                        style: _journalTextStyle(
                          fontSize: 11,
                          color: secondary,
                          fontFamily: family,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildProse(BuildContext context, JournalEditorialProseElement e) {
    final JournalCanvasScope scope = JournalCanvasScope.of(context);
    final Color primary = JournalCanvasPalette.inkPrimary(scope.paperStyle);
    final Color secondary = JournalCanvasPalette.inkSecondary(scope.paperStyle);
    final Color accent = JournalCanvasPalette.inkAccent(scope.paperStyle);
    final String family = journalFontFamily(scope.fontStyle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (e.kicker != null)
          Text(
            e.kicker!,
            style: _journalTextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.8,
              color: accent,
              fontFamily: 'PlusJakartaSans',
            ),
          ),
        Text(
          e.heading,
          style: _journalTextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 1.35,
            color: primary,
            fontFamily: family,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          e.body,
          style: _journalTextStyle(
            fontSize: 13,
            height: 1.72,
            color: primary,
            fontFamily: family,
          ),
        ),
        if (e.pullQuote != null)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: JournalCanvasPalette.ruleLine(scope.paperStyle),
                ),
                bottom: BorderSide(
                  color: JournalCanvasPalette.ruleLine(scope.paperStyle),
                ),
              ),
            ),
            child: Text(
              '“${e.pullQuote}”',
              style: _journalTextStyle(
                fontSize: 13,
                height: 1.6,
                fontStyle: FontStyle.italic,
                color: secondary,
                fontFamily: family,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCaption(BuildContext context, JournalMinimalCaptionElement e) {
    final JournalCanvasScope scope = JournalCanvasScope.of(context);
    final Color primary = JournalCanvasPalette.inkPrimary(scope.paperStyle);
    final Color secondary = JournalCanvasPalette.inkSecondary(scope.paperStyle);
    final String family = journalFontFamily(scope.fontStyle);
    final bool center = e.align == JournalCaptionAlign.center;
    return Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (e.showRule == true)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              height: 1,
              width: center ? 56 : e.width,
              color: JournalCanvasPalette.ruleLine(scope.paperStyle),
            ),
          ),
        Text(
          e.text,
          textAlign: center ? TextAlign.center : TextAlign.left,
          style: _journalTextStyle(
            fontSize: 13.5,
            height: 1.6,
            letterSpacing: 1,
            color: primary,
            fontFamily: family,
          ),
        ),
        if (e.meta != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              e.meta!,
              style: _journalTextStyle(
                fontSize: 10.5,
                letterSpacing: 1.1,
                color: secondary,
                fontFamily: 'PlusJakartaSans',
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSticky(BuildContext context, JournalStickyNoteElement e) {
    final String family = journalFontFamily(
      JournalCanvasScope.of(context).fontStyle,
    );
    return SizedBox(
      width: e.width,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            color: JournalCanvasPalette.stickyBg(e.tone),
            child: Text(
              e.text,
              style: _journalTextStyle(
                fontSize: 14.5,
                height: 1.6,
                color: const Color(0xFF2C281E),
                fontFamily: family,
              ),
            ),
          ),
          Positioned(
            top: -10,
            left: e.width / 2 - 28,
            child: _Tape(
              style: e.tapeStyle,
              width: 56,
              height: 16,
              angle: 0,
              opacity: 0.9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTorn(BuildContext context, JournalTornNoteElement e) {
    final String family = journalFontFamily(
      JournalCanvasScope.of(context).fontStyle,
    );
    return CustomPaint(
      foregroundPainter: _TornEdgePainter(),
      child: Container(
        width: e.width,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: const Color(0xFFFCFBF7),
        child: Text(
          e.text,
          textAlign: TextAlign.center,
          style: _journalTextStyle(
            fontSize: 15.5,
            letterSpacing: 1,
            color: const Color(0xFF222522),
            fontFamily: family,
          ),
        ),
      ),
    );
  }

  Widget _buildTicket(BuildContext context, JournalTicketElement e) {
    final String family = journalFontFamily(
      JournalCanvasScope.of(context).fontStyle,
    );
    return Container(
      width: e.width,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F1E9),
        border: Border.all(
          color: JournalCanvasPalette.remapDecorative(
            const Color(0xFFC78F6B),
          ).withValues(alpha: 0.6),
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'ADMIT ONE',
            style: _journalTextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
              color: JournalCanvasPalette.remapDecorative(
                const Color(0xFFC86646),
              ),
              fontFamily: 'PlusJakartaSans',
            ),
          ),
          Text(
            e.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _journalTextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: JournalCanvasPalette.remapDecorative(
                const Color(0xFFB34F32),
              ),
              fontFamily: family,
            ),
          ),
          Text(
            e.serial,
            style: _journalTextStyle(
              fontSize: 10,
              color: JournalCanvasPalette.remapDecorative(
                const Color(0xFFA27962),
              ),
              fontFamily: 'PlusJakartaSans',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStamp(BuildContext context, JournalStampElement e) {
    return JournalStampGraphic(
      mainText: e.mainText,
      subText: e.subText,
      color: JournalCanvasPalette.parseHex(e.color),
      size: e.width,
    );
  }

  Widget _buildDoodle(BuildContext context, JournalDoodleElement e) {
    return JournalDoodleGraphic(
      kind: e.kind,
      color: JournalCanvasPalette.parseHex(e.color),
      size: e.width,
    );
  }
}

// ---------------------------------------------------------------------------
// 辅助组件与 painter
// ---------------------------------------------------------------------------

/// 和纸胶带（纹理图案保留、底色灰化）。
class _Tape extends StatelessWidget {
  const _Tape({
    required this.style,
    required this.width,
    required this.height,
    required this.angle,
    this.opacity = 1,
  });

  final JournalTapeStyle style;
  final double width;
  final double height;
  final double angle;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Transform.rotate(
        angle: angle * math.pi / 180,
        child: CustomPaint(
          size: Size(width, height),
          painter: _TapePainter(style),
        ),
      ),
    );
  }
}

class _TapePainter extends CustomPainter {
  const _TapePainter(this.style);

  final JournalTapeStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final Color base = JournalCanvasPalette.tapeBase(style);
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final Paint white = Paint()..color = const Color(0xD9FFFFFF);

    switch (style) {
      case JournalTapeStyle.yellowDots:
        for (double y = 5; y < size.height; y += 10) {
          for (double x = 5; x < size.width; x += 10) {
            canvas.drawCircle(Offset(x, y), 2, white);
          }
        }
        break;
      case JournalTapeStyle.blueStripes:
        canvas.save();
        canvas.translate(size.width / 2, size.height / 2);
        canvas.rotate(-45 * math.pi / 180);
        for (double x = -size.height * 2; x < size.width * 2; x += 8) {
          canvas.drawRect(
            Rect.fromLTWH(x, -size.height, 4, size.height * 4),
            white,
          );
        }
        canvas.restore();
        break;
      case JournalTapeStyle.sageKraft:
        for (double x = 0; x < size.width; x += 6) {
          canvas.drawRect(
            Rect.fromLTWH(x, 0, 2, size.height),
            (Paint()..color = const Color(0x2EFFFFFF)),
          );
        }
        break;
      case JournalTapeStyle.crimsonGingham:
        for (double x = 0; x < size.width; x += 8) {
          canvas.drawRect(
            Rect.fromLTWH(x, 0, 4, size.height),
            (Paint()..color = const Color(0x42FFFFFF)),
          );
        }
        for (double y = 0; y < size.height; y += 8) {
          canvas.drawRect(
            Rect.fromLTWH(0, y, size.width, 4),
            (Paint()..color = const Color(0x42FFFFFF)),
          );
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _TapePainter oldDelegate) =>
      oldDelegate.style != style;
}

/// AIR MAIL 邮戳小标（postcard 右上角）。
class _AirMailMark extends StatelessWidget {
  const _AirMailMark();

  @override
  Widget build(BuildContext context) {
    final Color mark = JournalCanvasPalette.remapDecorative(
      const Color(0xFF9E3A33),
    );
    return Opacity(
      opacity: 0.7,
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 34,
            height: 20,
            child: CustomPaint(painter: _WavyPostmarkPainter(mark)),
          ),
          Container(
            width: 28,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(
                color: mark.withValues(alpha: 0.7),
                style: BorderStyle.solid,
              ),
              color: const Color(0xFFF6ECE3),
            ),
            child: Text(
              'AIR\nMAIL',
              textAlign: TextAlign.center,
              style: _journalTextStyle(
                fontSize: 7,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                height: 1.4,
                color: mark,
                fontFamily: 'PlusJakartaSans',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WavyPostmarkPainter extends CustomPainter {
  const _WavyPostmarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    for (final double y in const <double>[5, 11, 17]) {
      final Path path = Path()
        ..moveTo(2, y)
        ..quadraticBezierTo(9, y - 4, 16, y)
        ..quadraticBezierTo(23, y + 4, 30, y);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WavyPostmarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// 金属圆夹（round-clip 顶部别针）。
class _BinderClipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Color gold = JournalCanvasPalette.remapDecorative(
      const Color(0xFFD6B26B),
    );
    final Color goldDark = JournalCanvasPalette.remapDecorative(
      const Color(0xFFB59148),
    );
    final Paint paint = Paint()..color = gold;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5, 7, 24, 11),
        const Radius.circular(2),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5, 7, 24, 11),
        const Radius.circular(2),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = goldDark,
    );
    final Path hook = Path()
      ..moveTo(12, 8)
      ..lineTo(12, 3.5)
      ..arcToPoint(
        const Offset(14, 1.5),
        radius: const Radius.circular(2),
        clockwise: true,
      )
      ..lineTo(20, 1.5)
      ..arcToPoint(
        const Offset(22, 3.5),
        radius: const Radius.circular(2),
        clockwise: true,
      )
      ..lineTo(22, 8);
    canvas.drawPath(
      hook,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = goldDark,
    );
  }

  @override
  bool shouldRepaint(covariant _BinderClipPainter oldDelegate) => false;
}

/// die-cut 剪纸轮廓（源 clip-path polygon 直译）。
class _DieCutClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const List<Offset> rel = <Offset>[
      Offset(0.02, 0.18),
      Offset(0.14, 0.14),
      Offset(0.25, 0.04),
      Offset(0.38, 0.12),
      Offset(0.49, 0.02),
      Offset(0.62, 0.11),
      Offset(0.74, 0.03),
      Offset(0.88, 0.16),
      Offset(0.98, 0.24),
      Offset(0.99, 0.88),
      Offset(0.85, 0.96),
      Offset(0.68, 0.93),
      Offset(0.52, 0.98),
      Offset(0.35, 0.93),
      Offset(0.17, 0.97),
      Offset(0.02, 0.89),
    ];
    final Path path = Path()
      ..moveTo(rel.first.dx * size.width, rel.first.dy * size.height);
    for (int i = 1; i < rel.length; i++) {
      path.lineTo(rel[i].dx * size.width, rel[i].dy * size.height);
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _DieCutClipper oldClipper) => false;
}

/// 撕纸边（torn-note-edge clip-path polygon 直译，作为前景底色遮罩）。
class _TornEdgePainter extends CustomPainter {
  static const List<Offset> _kPolygon = <Offset>[
    Offset(0.00, 0.06),
    Offset(0.04, 0.00),
    Offset(0.09, 0.07),
    Offset(0.15, 0.01),
    Offset(0.21, 0.06),
    Offset(0.27, 0.00),
    Offset(0.34, 0.05),
    Offset(0.41, 0.01),
    Offset(0.48, 0.06),
    Offset(0.55, 0.00),
    Offset(0.62, 0.05),
    Offset(0.69, 0.01),
    Offset(0.76, 0.06),
    Offset(0.83, 0.00),
    Offset(0.90, 0.05),
    Offset(0.95, 0.01),
    Offset(1.00, 0.06),
    Offset(0.98, 0.22),
    Offset(1.00, 0.38),
    Offset(0.97, 0.55),
    Offset(1.00, 0.72),
    Offset(0.98, 0.92),
    Offset(0.94, 0.99),
    Offset(0.87, 0.94),
    Offset(0.80, 1.00),
    Offset(0.72, 0.95),
    Offset(0.65, 0.99),
    Offset(0.57, 0.94),
    Offset(0.49, 1.00),
    Offset(0.41, 0.95),
    Offset(0.34, 0.99),
    Offset(0.26, 0.94),
    Offset(0.18, 1.00),
    Offset(0.10, 0.95),
    Offset(0.03, 0.99),
    Offset(0.00, 0.93),
    Offset(0.02, 0.76),
    Offset(0.00, 0.58),
    Offset(0.02, 0.40),
    Offset(0.00, 0.22),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..moveTo(
        _kPolygon.first.dx * size.width,
        _kPolygon.first.dy * size.height,
      );
    for (int i = 1; i < _kPolygon.length; i++) {
      path.lineTo(_kPolygon[i].dx * size.width, _kPolygon[i].dy * size.height);
    }
    path.close();
    // 底色由 child Container 提供整块，撕纸缺口通过反向填充页底色实现：
    // 用 clear blend 抠掉多边形外的区域（画布隔离在元素层）。
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFCFBF7),
    );
    canvas.drawPath(
      path,
      Paint()
        ..blendMode = BlendMode.clear
        ..color = const Color(0x00000000),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TornEdgePainter oldDelegate) => false;
}

/// RouteMapCard.tsx 直译（等高线/白线/城镇/虚线路线/编号站/里程注记）。
class _RouteMapPainter extends CustomPainter {
  const _RouteMapPainter(this.element, this.trip);

  final JournalMapElement element;
  final TripData trip;

  @override
  void paint(Canvas canvas, Size size) {
    final double sx = size.width / 380;
    final double sy = size.height / 210;
    final List<JournalRouteStop> stops = trip.routeStops;
    final List<JournalMapTown> towns = trip.mapTowns;

    Color tone(String hex) => JournalCanvasPalette.remapDecorative(
      JournalCanvasPalette.parseHex(hex),
    );

    final Color bgTone = tone(switch (trip.mapTerrain) {
      TripMapTerrain.alpine => '#E7E4D8',
      TripMapTerrain.riverHills => '#ECE6DA',
      TripMapTerrain.coastalCliffs => '#E2E7EA',
    });
    final Color ridge = tone(switch (trip.mapTerrain) {
      TripMapTerrain.alpine => '#D6D2C3',
      TripMapTerrain.riverHills => '#D8D4C5',
      TripMapTerrain.coastalCliffs => '#CDD6DC',
    });

    canvas.drawRect(Offset.zero & size, Paint()..color = bgTone);

    // 等高线两条。
    final Path ridge1 = Path()
      ..moveTo(-10 * sx, 55 * sy)
      ..quadraticBezierTo(65 * sx, 25 * sy, 140 * sx, 62 * sy)
      ..quadraticBezierTo(215 * sx, 35 * sy, 290 * sx, 48 * sy)
      ..quadraticBezierTo(345 * sx, 62 * sy, 395 * sx, 72 * sy)
      ..lineTo(395 * sx, 215 * sy)
      ..lineTo(-10 * sx, 215 * sy)
      ..close();
    canvas.drawPath(ridge1, Paint()..color = ridge.withValues(alpha: 0.45));
    final Path ridge2 = Path()
      ..moveTo(-10 * sx, 120 * sy)
      ..quadraticBezierTo(95 * sx, 88 * sy, 180 * sx, 126 * sy)
      ..quadraticBezierTo(290 * sx, 160 * sy, 395 * sx, 110 * sy)
      ..lineTo(395 * sx, 215 * sy)
      ..lineTo(-10 * sx, 215 * sy)
      ..close();
    canvas.drawPath(ridge2, Paint()..color = ridge.withValues(alpha: 0.35));

    // 公路/河流白线。
    final Paint whiteLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xA6FFFFFF);
    canvas.drawPath(
      Path()
        ..moveTo(15 * sx, 165 * sy)
        ..cubicTo(85 * sx, 130 * sy, 145 * sx, 145 * sy, 225 * sx, 118 * sy)
        ..cubicTo(280 * sx, 98 * sy, 325 * sx, 128 * sy, 370 * sx, 112 * sy),
      whiteLine,
    );
    final Paint whiteLine2 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = const Color(0x8CFFFFFF);
    canvas.drawPath(
      Path()
        ..moveTo(48 * sx, 18 * sy)
        ..cubicTo(68 * sx, 72 * sy, 112 * sx, 110 * sy, 145 * sx, 190 * sy),
      whiteLine2,
    );

    // 城镇点。
    for (final JournalMapTown town in towns) {
      final Offset pos = Offset(town.x * 3.8 * sx, town.y * 2.1 * sy);
      canvas.drawCircle(pos, 1.8, Paint()..color = const Color(0xB38D8B82));
      _label(
        canvas,
        town.name,
        pos + const Offset(5, 3),
        9,
        FontWeight.w400,
        const Color(0xFF7A786E),
        anchorStart: true,
      );
    }

    // 虚线路线（stops>=3 时按源公式）。
    if (stops.length >= 3) {
      final Path route = Path()
        ..moveTo(stops[0].x * 3.8 * sx, stops[0].y * 2.1 * sy)
        ..quadraticBezierTo(
          (stops[0].x + stops[1].x) / 2 * 3.8 * sx,
          (stops[0].y + 10) * 2.1 * sy,
          stops[1].x * 3.8 * sx,
          stops[1].y * 2.1 * sy,
        )
        ..moveTo(stops[0].x * 3.8 * sx, stops[0].y * 2.1 * sy)
        ..quadraticBezierTo(
          stops[2].x * 0.65 * 3.8 * sx,
          (stops[0].y - 4) * 2.1 * sy,
          stops[2].x * 3.8 * sx,
          stops[2].y * 2.1 * sy,
        );
      canvas.drawPath(
        route,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = const Color(0xFF3A3A38)
          ..strokeCap = StrokeCap.round,
      );
    }

    // 黑色方向箭头。
    final Paint arrowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF272724);
    canvas.drawPath(
      Path()
        ..moveTo(294 * sx, 86 * sy)
        ..quadraticBezierTo(312 * sx, 72 * sy, 332 * sx, 88 * sy),
      arrowPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(326 * sx, 89 * sy)
        ..lineTo(333 * sx, 89 * sy)
        ..lineTo(331 * sx, 82 * sy),
      arrowPaint,
    );

    // 编号站。
    for (final JournalRouteStop stop in stops) {
      final Offset pos = Offset(stop.x * 3.8 * sx, stop.y * 2.1 * sy);
      canvas.drawCircle(pos, 8.5, Paint()..color = const Color(0xFF3A3A38));
      canvas.drawCircle(
        pos,
        8.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0xFFFFFFFF),
      );
      _label(
        canvas,
        '${stop.num}',
        pos + const Offset(0, 3.5),
        9.5,
        FontWeight.w700,
        const Color(0xFFFFFFFF),
        anchorStart: false,
      );
      final bool right = stop.x > 75;
      final bool left = stop.x < 26;
      final double labelY = stop.labelSide == 'top' ? pos.dy - 14 : pos.dy + 19;
      final Offset labelPos = Offset(
        right ? pos.dx + 8 : (left ? pos.dx - 6 : pos.dx),
        labelY,
      );
      _label(
        canvas,
        stop.name,
        labelPos,
        10.5,
        FontWeight.w600,
        const Color(0xFF222522),
        anchorStart: left,
        anchorCenter: !right && !left,
      );
    }

    // 左下里程注记。
    _label(
      canvas,
      trip.routeDistance,
      Offset(18 * sx, 194 * sy),
      8.5,
      FontWeight.w400,
      const Color(0xFF8A887F),
      anchorStart: true,
    );
  }

  void _label(
    Canvas canvas,
    String text,
    Offset pos,
    double fontSize,
    FontWeight weight,
    Color color, {
    bool anchorStart = false,
    bool anchorCenter = false,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: _journalTextStyle(
          fontSize: fontSize,
          fontWeight: weight,
          color: color,
          fontFamily: 'PlusJakartaSans',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    painter.layout();
    double dx = pos.dx;
    if (anchorCenter) {
      dx -= painter.width / 2;
    } else if (!anchorStart) {
      dx -= painter.width / 2;
    }
    painter.paint(canvas, Offset(dx, pos.dy - painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _RouteMapPainter oldDelegate) =>
      oldDelegate.element != element || oldDelegate.trip != trip;
}
