part of '../journal_layout_engine.dart';

/// 四宫格剪贴簿（Quad Scrapbook，3 子样式）。
List<JournalElement> _generateQuadScrapbookLayout(_JournalTemplateContext ctx) {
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

  final List<JournalTripPhoto> order = v == 0
      ? <JournalTripPhoto>[p0, p1, p2, p3]
      : (v == 1
            ? <JournalTripPhoto>[p2, p3, p0, p1]
            : <JournalTripPhoto>[p3, p2, p1, p0]);
  final List<JournalPhotoFrameStyle> frames = v == 0
      ? const <JournalPhotoFrameStyle>[
          JournalPhotoFrameStyle.polaroid,
          JournalPhotoFrameStyle.washiTape,
          JournalPhotoFrameStyle.roundClip,
          JournalPhotoFrameStyle.dieCut,
        ]
      : (v == 1
            ? const <JournalPhotoFrameStyle>[
                JournalPhotoFrameStyle.filmStrip,
                JournalPhotoFrameStyle.filmStrip,
                JournalPhotoFrameStyle.polaroid,
                JournalPhotoFrameStyle.filmStrip,
              ]
            : const <JournalPhotoFrameStyle>[
                JournalPhotoFrameStyle.editorialMat,
                JournalPhotoFrameStyle.washiTape,
                JournalPhotoFrameStyle.postcard,
                JournalPhotoFrameStyle.roundClip,
              ]);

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
      variant: v == 1
          ? JournalHeaderVariant.darkroom
          : JournalHeaderVariant.badge,
      kicker: v == 1 ? 'QUAD CONTACT · ${trip.dateLabel}' : null,
    ),
    JournalStampElement(
      id: _uid('stamp', r),
      x: shift(298).toDouble(),
      y: shift(18).toDouble(),
      width: 88,
      rotation: tilt(-10),
      zIndex: 26,
      mainText: trip.stampMain,
      subText: trip.stampSub,
      color: v == 1 ? '#E4C07A' : '#C83E37',
    ),
    JournalPhotoElement(
      id: _uid('photo-1', r),
      x: shift(20).toDouble(),
      y: shift(90).toDouble(),
      width: 180,
      height: 142,
      rotation: tilt(-2.1),
      zIndex: 14,
      src: order[0].src,
      alt: order[0].alt,
      caption: order[0].caption,
      frameStyle: frames[0],
      tapeStyle: v == 2
          ? JournalTapeStyle.crimsonGingham
          : JournalTapeStyle.yellowDots,
      filmCode: '01A',
    ),
    JournalPhotoElement(
      id: _uid('photo-2', r),
      x: shift(216).toDouble(),
      y: shift(94).toDouble(),
      width: 180,
      height: 138,
      rotation: tilt(2.3),
      zIndex: 15,
      src: order[1].src,
      alt: order[1].alt,
      caption: order[1].caption,
      frameStyle: frames[1],
      tapeStyle: JournalTapeStyle.blueStripes,
      filmCode: '02A',
    ),
    JournalPhotoElement(
      id: _uid('photo-3', r),
      x: shift(24).toDouble(),
      y: shift(254).toDouble(),
      width: 170,
      height: 162,
      rotation: tilt(-1.8),
      zIndex: 16,
      src: order[2].src,
      alt: order[2].alt,
      caption: order[2].caption,
      frameStyle: frames[2],
      tapeStyle: JournalTapeStyle.sageKraft,
      filmCode: '03A',
    ),
    JournalPhotoElement(
      id: _uid('photo-4', r),
      x: shift(210).toDouble(),
      y: shift(260).toDouble(),
      width: 184,
      height: 148,
      rotation: tilt(1.9),
      zIndex: 17,
      src: order[3].src,
      alt: order[3].alt,
      caption: order[3].caption,
      frameStyle: frames[3],
      tapeStyle: JournalTapeStyle.crimsonGingham,
      filmCode: '04A',
    ),
    JournalStickyNoteElement(
      id: _uid('sticky', r),
      x: shift(24).toDouble(),
      y: shift(444).toDouble(),
      width: 204,
      rotation: tilt(-1.3),
      zIndex: 19,
      text: trip.minimalCaption,
      tone: v == 1
          ? JournalStickyTone.yellow
          : (v == 2 ? JournalStickyTone.cream : JournalStickyTone.mint),
      tapeStyle: JournalTapeStyle.yellowDots,
    ),
    JournalTicketElement(
      id: _uid('ticket', r),
      x: shift(242).toDouble(),
      y: shift(454).toDouble(),
      width: 154,
      rotation: tilt(2.8),
      zIndex: 20,
      title: trip.ticketTitle,
      serial: trip.ticketNo,
    ),
    JournalTornNoteElement(
      id: _uid('torn', r),
      x: shift(112).toDouble(),
      y: shift(598).toDouble(),
      width: 194,
      rotation: tilt(-1.2),
      zIndex: 22,
      text: trip.tornNote,
    ),
    JournalDoodleElement(
      id: _uid('doodle-spark', r),
      x: 344,
      y: 556,
      width: 38,
      rotation: tilt(8),
      zIndex: 24,
      kind: JournalDoodleKind.spark,
      color: v == 1 ? '#E4C07A' : '#D97724',
    ),
    JournalDoodleElement(
      id: _uid('doodle-heart', r),
      x: 34,
      y: 586,
      width: 38,
      rotation: tilt(-8),
      zIndex: 24,
      kind: JournalDoodleKind.heart,
      color: '#D14545',
    ),
  ]);
  return _clampElementsToSafeBounds(els);
}
