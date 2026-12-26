part of '../journal_layout_engine.dart';

/// 慢时光日程本（Timeline Notes，3 子样式）。
List<JournalElement> _generateTimelineNotesLayout(_JournalTemplateContext ctx) {
  final TripData trip = ctx.trip;
  final int v = ctx.v;
  final math.Random r = ctx.r;
  final JournalGenerationCopy copy = ctx.copy;
  final JournalTripPhoto p0 = ctx.p0;
  final JournalTripPhoto p1 = ctx.p1;
  final JournalTripPhoto p2 = ctx.p2;
  final JournalTripPhoto p3 = ctx.p3;
  double tilt(double base) => ctx.tilt(base);
  int shift(double base, [int max = 3]) => ctx.shift(base, max);
  final List<JournalElement> els = <JournalElement>[];

  final bool mirror = v == 1;
  final JournalTripPhoto tp1 = v == 0 ? p0 : (v == 1 ? p1 : p3);
  final JournalTripPhoto tp2 = v == 0 ? p3 : (v == 1 ? p2 : p0);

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
      kicker: v == 2 ? 'JOURNAL LOG · ${trip.dateLabel}' : null,
    ),
    JournalStampElement(
      id: _uid('stamp', r),
      x: shift(294).toDouble(),
      y: shift(18).toDouble(),
      width: 90,
      rotation: tilt(-10),
      zIndex: 26,
      mainText: trip.stampMain,
      subText: trip.stampSub,
      color: v == 2 ? '#395A4F' : '#C83E37',
    ),
    JournalScheduleElement(
      id: _uid('schedule', r),
      x: mirror ? 196 : 20,
      y: 98,
      width: 206,
      rotation: 0,
      zIndex: 16,
      dayLabel: copy.timelineDayLabel(trip.dayNumber, trip.dateLabel),
      items: trip.schedule,
    ),
    JournalPhotoElement(
      id: _uid('photo-1', r),
      x: (mirror ? shift(20) : shift(234)).toDouble(),
      y: shift(102).toDouble(),
      width: 164,
      height: 144,
      rotation: tilt(mirror ? -2.2 : 2.2),
      zIndex: 15,
      src: tp1.src,
      alt: tp1.alt,
      caption: tp1.caption,
      frameStyle: v == 2
          ? JournalPhotoFrameStyle.editorialMat
          : JournalPhotoFrameStyle.washiTape,
      tapeStyle: JournalTapeStyle.blueStripes,
    ),
    JournalPhotoElement(
      id: _uid('photo-2', r),
      x: (mirror ? shift(20) : shift(220)).toDouble(),
      y: shift(274).toDouble(),
      width: 176,
      height: 148,
      rotation: tilt(mirror ? 1.8 : -1.8),
      zIndex: 17,
      src: tp2.src,
      alt: tp2.alt,
      caption: tp2.caption,
      frameStyle: v == 2
          ? JournalPhotoFrameStyle.postcard
          : JournalPhotoFrameStyle.polaroid,
      tapeStyle: JournalTapeStyle.yellowDots,
    ),
    JournalStickyNoteElement(
      id: _uid('sticky', r),
      x: (mirror ? shift(204) : shift(22)).toDouble(),
      y: shift(378).toDouble(),
      width: 184,
      rotation: tilt(mirror ? 2.1 : -2.1),
      zIndex: 18,
      text: trip.stickyQuote,
      tone: v == 1
          ? JournalStickyTone.yellow
          : (v == 2 ? JournalStickyTone.mint : JournalStickyTone.cream),
      tapeStyle: JournalTapeStyle.sageKraft,
    ),
    JournalDoodleElement(
      id: _uid('doodle-arrow', r),
      x: mirror ? 142 : 256,
      y: 454,
      width: 52,
      rotation: tilt(mirror ? 6 : -6),
      zIndex: 21,
      kind: JournalDoodleKind.arrow,
      color: '#1F2924',
    ),
    JournalTicketElement(
      id: _uid('ticket', r),
      x: shift(24).toDouble(),
      y: shift(578).toDouble(),
      width: 156,
      rotation: tilt(-2.2),
      zIndex: 20,
      title: trip.ticketTitle,
      serial: trip.ticketNo,
    ),
    JournalTornNoteElement(
      id: _uid('torn', r),
      x: shift(206).toDouble(),
      y: shift(584).toDouble(),
      width: 188,
      rotation: tilt(1.6),
      zIndex: 22,
      text: trip.tornNote,
    ),
  ]);
  return _clampElementsToSafeBounds(els);
}
