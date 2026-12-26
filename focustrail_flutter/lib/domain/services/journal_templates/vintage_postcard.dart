part of '../journal_layout_engine.dart';

/// 复古明信片（Vintage Postcard，3 子样式）。
List<JournalElement> _generateVintagePostcardLayout(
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
  final JournalTripPhoto mainP = v == 0 ? p1 : (v == 1 ? p0 : p2);
  final JournalTripPhoto subP = v == 0 ? p3 : (v == 1 ? p2 : p3);
  final String stampColor = v == 2 ? '#395A4F' : '#9E3A33';

  els.addAll(<JournalElement>[
    JournalHeaderElement(
      id: _uid('header', r),
      x: 20,
      y: 18,
      width: 266,
      rotation: 0,
      zIndex: 14,
      dayNumber: trip.dayNumber,
      title: trip.title,
      subtitle: trip.location,
      variant: JournalHeaderVariant.editorial,
      kicker: 'PAR AVION · ${trip.dateLabel}',
    ),
    JournalStampElement(
      id: _uid('stamp', r),
      x: shift(300).toDouble(),
      y: shift(18).toDouble(),
      width: 90,
      rotation: tilt(-11),
      zIndex: 26,
      mainText: trip.stampMain,
      subText: trip.stampSub,
      color: stampColor,
    ),
    JournalPhotoElement(
      id: _uid('photo-1', r),
      x: shift(22).toDouble(),
      y: 96,
      width: 376,
      height: 222,
      rotation: tilt(mirror ? 0.6 : -0.7),
      zIndex: 14,
      src: mainP.src,
      alt: mainP.alt,
      caption: mainP.caption,
      frameStyle: JournalPhotoFrameStyle.postcard,
      tapeStyle: JournalTapeStyle.crimsonGingham,
    ),
    JournalEditorialProseElement(
      id: _uid('prose', r),
      x: mirror ? 192 : 22,
      y: 336,
      width: 206,
      rotation: 0,
      zIndex: 16,
      kicker: 'POSTCARD MEMO',
      heading: trip.editorialHeading,
      body: trip.stickyQuote,
    ),
    JournalPhotoElement(
      id: _uid('photo-2', r),
      x: (mirror ? shift(22) : shift(240)).toDouble(),
      y: shift(340).toDouble(),
      width: 158,
      height: 150,
      rotation: tilt(mirror ? -2.3 : 2.3),
      zIndex: 15,
      src: subP.src,
      alt: subP.alt,
      caption: subP.caption,
      frameStyle: v == 2
          ? JournalPhotoFrameStyle.roundClip
          : (v == 1
                ? JournalPhotoFrameStyle.polaroid
                : JournalPhotoFrameStyle.washiTape),
      tapeStyle: v == 2
          ? JournalTapeStyle.sageKraft
          : JournalTapeStyle.crimsonGingham,
    ),
    JournalDoodleElement(
      id: _uid('doodle-arrow', r),
      x: mirror ? 88 : 266,
      y: 506,
      width: 52,
      rotation: tilt(mirror ? 8 : -8),
      zIndex: 21,
      kind: JournalDoodleKind.arrow,
      color: '#2F2D29',
    ),
    JournalTicketElement(
      id: _uid('ticket', r),
      x: shift(24).toDouble(),
      y: shift(578).toDouble(),
      width: 158,
      rotation: tilt(-2.4),
      zIndex: 20,
      title: trip.ticketTitle,
      serial: trip.ticketNo,
    ),
    JournalTornNoteElement(
      id: _uid('torn', r),
      x: shift(206).toDouble(),
      y: shift(584).toDouble(),
      width: 190,
      rotation: tilt(1.6),
      zIndex: 22,
      text: trip.tornNote,
    ),
  ]);
  return _clampElementsToSafeBounds(els);
}
