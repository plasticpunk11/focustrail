part of '../journal_layout_engine.dart';

/// 胶片暗房（Film Darkroom，3 子样式）。
List<JournalElement> _generateFilmDarkroomLayout(_JournalTemplateContext ctx) {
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
  final JournalTripPhoto f1 = v == 0 ? p0 : (v == 1 ? p3 : p1);
  final JournalTripPhoto f2 = v == 0 ? p2 : (v == 1 ? p0 : p3);
  final JournalTripPhoto f3 = v == 0 ? p1 : (v == 1 ? p2 : p0);
  final String stampColor = v == 0
      ? '#E4C07A'
      : (v == 1 ? '#C83E37' : '#2E322E');

  els.addAll(<JournalElement>[
    JournalHeaderElement(
      id: _uid('header', r),
      x: 20,
      y: 20,
      width: 268,
      rotation: 0,
      zIndex: 14,
      dayNumber: trip.dayNumber,
      title: trip.title,
      subtitle: '${trip.location} · ${trip.dateLabel}',
      variant: v == 0
          ? JournalHeaderVariant.darkroom
          : JournalHeaderVariant.editorial,
      kicker: 'PORTRA 400 · ROLL 0${trip.dayNumber}',
    ),
    JournalStampElement(
      id: _uid('stamp', r),
      x: shift(304).toDouble(),
      y: shift(16).toDouble(),
      width: 88,
      rotation: tilt(-8),
      zIndex: 25,
      mainText: trip.stampMain,
      subText: trip.dateLabel,
      color: stampColor,
    ),
    JournalPhotoElement(
      id: _uid('photo-1', r),
      x: (mirror ? shift(168) : shift(20)).toDouble(),
      y: shift(96).toDouble(),
      width: 232,
      height: 158,
      rotation: tilt(mirror ? 1.5 : -1.5),
      zIndex: 14,
      src: f1.src,
      alt: f1.alt,
      caption: f1.caption,
      frameStyle: JournalPhotoFrameStyle.filmStrip,
      tapeStyle: JournalTapeStyle.yellowDots,
      filmCode: v == 2 ? '11A' : '24A',
    ),
    JournalPhotoElement(
      id: _uid('photo-2', r),
      x: (mirror ? shift(20) : shift(170)).toDouble(),
      y: shift(264).toDouble(),
      width: 230,
      height: 156,
      rotation: tilt(mirror ? -1.8 : 1.8),
      zIndex: 16,
      src: f2.src,
      alt: f2.alt,
      caption: f2.caption,
      frameStyle: JournalPhotoFrameStyle.filmStrip,
      tapeStyle: JournalTapeStyle.blueStripes,
      filmCode: v == 2 ? '12A' : '25A',
    ),
    JournalPhotoElement(
      id: _uid('photo-3', r),
      x: (mirror ? shift(184) : shift(22)).toDouble(),
      y: shift(428).toDouble(),
      width: 214,
      height: 150,
      rotation: tilt(mirror ? 1.2 : -1.1),
      zIndex: 17,
      src: f3.src,
      alt: f3.alt,
      caption: f3.caption,
      frameStyle: JournalPhotoFrameStyle.filmStrip,
      tapeStyle: JournalTapeStyle.sageKraft,
      filmCode: v == 2 ? '13A' : '26A',
    ),
    JournalTicketElement(
      id: _uid('ticket', r),
      x: (mirror ? shift(22) : shift(248)).toDouble(),
      y: shift(454).toDouble(),
      width: 150,
      rotation: tilt(mirror ? -3.0 : 3.2),
      zIndex: 20,
      title: trip.ticketTitle,
      serial: trip.ticketNo,
    ),
    JournalTornNoteElement(
      id: _uid('torn', r),
      x: shift(24).toDouble(),
      y: shift(598).toDouble(),
      width: 184,
      rotation: tilt(-1.4),
      zIndex: 22,
      text: trip.tornNote,
    ),
    JournalMinimalCaptionElement(
      id: _uid('caption', r),
      x: 224,
      y: 594,
      width: 174,
      rotation: 0,
      zIndex: 19,
      text: trip.minimalCaption,
      meta: trip.coordinates,
      showRule: false,
      align: JournalCaptionAlign.left,
    ),
  ]);
  return _clampElementsToSafeBounds(els);
}
