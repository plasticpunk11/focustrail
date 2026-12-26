import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../domain/models/journal_models.dart';
import 'doodle_painter.dart';
import 'journal_canvas_palette.dart';

part 'journal_element_ornaments.dart';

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
