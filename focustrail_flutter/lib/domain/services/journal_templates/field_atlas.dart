part of '../journal_layout_engine.dart';

/// 田野手绘志（Field Atlas，3 子样式）。
List<JournalElement> _generateFieldAtlasLayout(_JournalTemplateContext ctx) {
  final TripData trip = ctx.trip;
  final int v = ctx.v;
  final math.Random r = ctx.r;
  final JournalGenerationCopy copy = ctx.copy;
  final JournalTripPhoto p0 = ctx.p0;
  final JournalTripPhoto p2 = ctx.p2;
  final JournalTripPhoto p3 = ctx.p3;
  double tilt(double base) => ctx.tilt(base);
  int shift(double base, [int max = 3]) => ctx.shift(base, max);
  final List<JournalElement> els = <JournalElement>[];

  final JournalTripPhoto photo = v == 0 ? p3 : (v == 1 ? p2 : p0);
  final bool mirror = v == 1;
  els.add(
    JournalHeaderElement(
      id: _uid('header', r),
      x: 20,
      y: 18,
      width: v == 2 ? 264 : 376,
      rotation: 0,
      zIndex: 14,
      dayNumber: trip.dayNumber,
      title: trip.title,
      subtitle: '${trip.location} · ${trip.dateLabel}',
      variant: JournalHeaderVariant.editorial,
      kicker: 'FIELD ATLAS · ${trip.coordinates}',
    ),
  );
  if (v == 2) {
    els.add(
      JournalStampElement(
        id: _uid('stamp', r),
        x: 304,
        y: 16,
        width: 86,
        rotation: -8,
        zIndex: 25,
        mainText: trip.stampMain,
        subText: trip.stampSub,
        color: '#395A4F',
      ),
    );
  }
  els.addAll(<JournalElement>[
    JournalMapElement(
      id: _uid('map', r),
      x: 18,
      y: 96,
      width: 384,
      height: 214,
      rotation: 0,
      zIndex: 6,
      tripId: trip.id,
    ),
    JournalDoodleElement(
      id: _uid('doodle-compass', r),
      x: mirror ? 24 : 348,
      y: 266,
      width: 46,
      rotation: 0,
      zIndex: 22,
      kind: JournalDoodleKind.compass,
      color: v == 1 ? '#9E3A33' : '#395A4F',
    ),
    if (v == 2)
      JournalHighlightsElement(
        id: _uid('highlights', r),
        x: 20,
        y: 334,
        width: 206,
        rotation: 0,
        zIndex: 16,
        heading: trip.highlightsTitle,
        items: trip.highlights,
        bulletStyle: JournalBulletStyle.dash,
      )
    else
      JournalScheduleElement(
        id: _uid('schedule', r),
        x: mirror ? 196 : 20,
        y: 332,
        width: 206,
        rotation: 0,
        zIndex: 16,
        dayLabel: copy.fieldAtlasDayLabel(trip.routeDistance),
        items: trip.schedule,
      ),
    JournalPhotoElement(
      id: _uid('photo-1', r),
      x: (mirror ? shift(20) : shift(234)).toDouble(),
      y: shift(336).toDouble(),
      width: 166,
      height: 166,
      rotation: tilt(mirror ? -1.8 : 1.4),
      zIndex: 15,
      src: photo.src,
      alt: photo.alt,
      caption: photo.caption,
      frameStyle: v == 0
          ? JournalPhotoFrameStyle.washiTape
          : (v == 1
                ? JournalPhotoFrameStyle.polaroid
                : JournalPhotoFrameStyle.editorialMat),
      tapeStyle: v == 1
          ? JournalTapeStyle.yellowDots
          : JournalTapeStyle.sageKraft,
    ),
    JournalMinimalCaptionElement(
      id: _uid('caption', r),
      x: mirror ? 20 : 234,
      y: 526,
      width: 166,
      rotation: 0,
      zIndex: 18,
      text: photo.caption,
      meta: trip.weatherNote,
      showRule: true,
      align: JournalCaptionAlign.left,
    ),
  ]);
  return _clampElementsToSafeBounds(els);
}
