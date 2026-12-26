part of '../journal_layout_engine.dart';

/// 路线导览版（Route Guide，3 子样式）。
List<JournalElement> _generateRouteGuideLayout(_JournalTemplateContext ctx) {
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

  final JournalTripPhoto heroPhoto = v == 0 ? p0 : (v == 1 ? p3 : p1);
  final JournalTripPhoto subPhoto = v == 0 ? p1 : (v == 1 ? p2 : p3);
  final String stampColor = v == 0
      ? '#C83E37'
      : (v == 1 ? '#9E3A33' : '#395A4F');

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
      variant: v == 2
          ? JournalHeaderVariant.editorial
          : JournalHeaderVariant.badge,
      kicker: v == 2 ? '${trip.regionTag} · ${trip.dateLabel}' : null,
    ),
    JournalStampElement(
      id: _uid('stamp', r),
      x: shift(298).toDouble(),
      y: shift(18).toDouble(),
      width: 90,
      rotation: tilt(-10),
      zIndex: 26,
      mainText: trip.stampMain,
      subText: trip.stampSub,
      color: stampColor,
    ),
    JournalMapElement(
      id: _uid('map', r),
      x: 16,
      y: 84,
      width: 388,
      height: 202,
      rotation: 0,
      zIndex: 5,
      tripId: trip.id,
    ),
    JournalPhotoElement(
      id: _uid('photo-1', r),
      x: (v == 1 ? shift(24) : shift(116)).toDouble(),
      y: shift(212).toDouble(),
      width: 274,
      height: 156,
      rotation: tilt(v == 1 ? -1.1 : 0.8),
      zIndex: 14,
      src: heroPhoto.src,
      alt: heroPhoto.alt,
      caption: heroPhoto.caption,
      frameStyle: v == 0
          ? JournalPhotoFrameStyle.dieCut
          : (v == 1
                ? JournalPhotoFrameStyle.washiTape
                : JournalPhotoFrameStyle.editorialMat),
      tapeStyle: v == 1
          ? JournalTapeStyle.crimsonGingham
          : JournalTapeStyle.yellowDots,
    ),
    JournalHighlightsElement(
      id: _uid('highlights', r),
      x: 24,
      y: 384,
      width: 344,
      rotation: 0,
      zIndex: 16,
      heading: trip.highlightsTitle,
      items: trip.highlights,
      bulletStyle: v == 2 ? JournalBulletStyle.dash : JournalBulletStyle.star,
    ),
    JournalPhotoElement(
      id: _uid('photo-2', r),
      x: (v == 1 ? shift(218) : shift(26)).toDouble(),
      y: shift(504).toDouble(),
      width: 170,
      height: 142,
      rotation: tilt(v == 1 ? 2.2 : -2.4),
      zIndex: 17,
      src: subPhoto.src,
      alt: subPhoto.alt,
      caption: subPhoto.caption,
      frameStyle: v == 0
          ? JournalPhotoFrameStyle.polaroid
          : (v == 1
                ? JournalPhotoFrameStyle.roundClip
                : JournalPhotoFrameStyle.postcard),
      tapeStyle: JournalTapeStyle.blueStripes,
    ),
    JournalTornNoteElement(
      id: _uid('torn', r),
      x: (v == 1 ? shift(24) : shift(208)).toDouble(),
      y: shift(564).toDouble(),
      width: 184,
      rotation: tilt(v == 1 ? 1.5 : -1.8),
      zIndex: 22,
      text: trip.tornNote,
    ),
    JournalDoodleElement(
      id: _uid('doodle-accent', r),
      x: (v == 1 ? shift(28) : shift(352)).toDouble(),
      y: shift(444).toDouble(),
      width: 40,
      rotation: tilt(v == 2 ? 0 : 6),
      zIndex: 24,
      kind: v == 2
          ? JournalDoodleKind.compass
          : (v == 1 ? JournalDoodleKind.pin : JournalDoodleKind.heart),
      color: stampColor,
    ),
  ]);
  return _clampElementsToSafeBounds(els);
}
