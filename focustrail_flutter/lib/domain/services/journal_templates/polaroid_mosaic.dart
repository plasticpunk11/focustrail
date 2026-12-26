part of '../journal_layout_engine.dart';

/// 拍立得拼贴（Polaroid Mosaic，3 子样式）。
List<JournalElement> _generatePolaroidMosaicLayout(
  _JournalTemplateContext ctx,
) {
  final TripData trip = ctx.trip;
  final int v = ctx.v;
  final math.Random r = ctx.r;
  final JournalTripPhoto p0 = ctx.p0;
  final JournalTripPhoto p1 = ctx.p1;
  final JournalTripPhoto p2 = ctx.p2;
  final JournalTripPhoto p3 = ctx.p3;
  double tilt(double base) => ctx.tilt(base);
  int shift(double base, [int max = 3]) => ctx.shift(base, max);
  final List<JournalElement> els = <JournalElement>[];

  final bool mirror = v == 1;
  final JournalTripPhoto pA = v == 0 ? p0 : (v == 1 ? p2 : p1);
  final JournalTripPhoto pB = v == 0 ? p2 : (v == 1 ? p3 : p0);
  final JournalTripPhoto pC = v == 0 ? p1 : (v == 1 ? p0 : p3);

  els.addAll(<JournalElement>[
    JournalHeaderElement(
      id: _uid('header', r),
      x: 20,
      y: 18,
      width: 248,
      rotation: 0,
      zIndex: 14,
      dayNumber: trip.dayNumber,
      title: trip.title,
      subtitle: trip.location,
      variant: JournalHeaderVariant.badge,
    ),
    JournalStampElement(
      id: _uid('stamp', r),
      x: shift(296).toDouble(),
      y: shift(18).toDouble(),
      width: 90,
      rotation: tilt(-9),
      zIndex: 26,
      mainText: trip.stampMain,
      subText: trip.stampSub,
      color: v == 2 ? '#9E3A33' : '#C83E37',
    ),
    JournalPhotoElement(
      id: _uid('photo-1', r),
      x: shift(20).toDouble(),
      y: shift(92).toDouble(),
      width: mirror ? 168 : 194,
      height: mirror ? 168 : 158,
      rotation: tilt(-2.8),
      zIndex: 15,
      src: pA.src,
      alt: pA.alt,
      caption: pA.caption,
      frameStyle: mirror
          ? JournalPhotoFrameStyle.roundClip
          : (v == 2
                ? JournalPhotoFrameStyle.postcard
                : JournalPhotoFrameStyle.polaroid),
      tapeStyle: JournalTapeStyle.yellowDots,
    ),
    JournalPhotoElement(
      id: _uid('photo-2', r),
      x: shift(mirror ? 204 : 228).toDouble(),
      y: shift(96).toDouble(),
      width: mirror ? 192 : 168,
      height: mirror ? 156 : 168,
      rotation: tilt(2.6),
      zIndex: 16,
      src: pB.src,
      alt: pB.alt,
      caption: pB.caption,
      frameStyle: mirror
          ? JournalPhotoFrameStyle.polaroid
          : (v == 2
                ? JournalPhotoFrameStyle.washiTape
                : JournalPhotoFrameStyle.roundClip),
      tapeStyle: JournalTapeStyle.blueStripes,
    ),
    JournalStickyNoteElement(
      id: _uid('sticky', r),
      x: shift(mirror ? 202 : 24).toDouble(),
      y: shift(274).toDouble(),
      width: 194,
      rotation: tilt(mirror ? 1.8 : -1.8),
      zIndex: 18,
      text: trip.stickyQuote,
      tone: v == 1
          ? JournalStickyTone.mint
          : (v == 2 ? JournalStickyTone.cream : JournalStickyTone.yellow),
      tapeStyle: v == 2
          ? JournalTapeStyle.crimsonGingham
          : JournalTapeStyle.blueStripes,
    ),
    JournalPhotoElement(
      id: _uid('photo-3', r),
      x: shift(mirror ? 24 : 228).toDouble(),
      y: shift(284).toDouble(),
      width: 168,
      height: 138,
      rotation: tilt(mirror ? -2.2 : 2.2),
      zIndex: 17,
      src: pC.src,
      alt: pC.alt,
      caption: pC.caption,
      frameStyle: v == 2
          ? JournalPhotoFrameStyle.polaroid
          : JournalPhotoFrameStyle.washiTape,
      tapeStyle: JournalTapeStyle.yellowDots,
    ),
    JournalHighlightsElement(
      id: _uid('highlights', r),
      x: 24,
      y: 454,
      width: 286,
      rotation: 0,
      zIndex: 19,
      heading: trip.highlightsTitle,
      items: trip.highlights,
      bulletStyle: JournalBulletStyle.star,
    ),
    JournalTornNoteElement(
      id: _uid('torn', r),
      x: shift(218).toDouble(),
      y: shift(592).toDouble(),
      width: 178,
      rotation: tilt(2.1),
      zIndex: 23,
      text: trip.tornNote,
    ),
    JournalDoodleElement(
      id: _uid('doodle-star', r),
      x: 344,
      y: 446,
      width: 40,
      rotation: tilt(10),
      zIndex: 25,
      kind: v == 2 ? JournalDoodleKind.spark : JournalDoodleKind.star,
      color: '#E3A72F',
    ),
    JournalDoodleElement(
      id: _uid('doodle-heart', r),
      x: 36,
      y: 598,
      width: 38,
      rotation: tilt(-10),
      zIndex: 25,
      kind: JournalDoodleKind.heart,
      color: '#D14545',
    ),
  ]);
  return _clampElementsToSafeBounds(els);
}
