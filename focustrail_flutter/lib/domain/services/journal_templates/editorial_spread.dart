part of '../journal_layout_engine.dart';

/// 杂志双栏画报（Editorial Spread，3 子样式）。
List<JournalElement> _generateEditorialSpreadLayout(
  _JournalTemplateContext ctx,
) {
  final TripData trip = ctx.trip;
  final int v = ctx.v;
  final math.Random r = ctx.r;
  final JournalGenerationCopy copy = ctx.copy;
  final JournalTripPhoto p0 = ctx.p0;
  final JournalTripPhoto p2 = ctx.p2;
  final JournalTripPhoto p3 = ctx.p3;
  final List<JournalElement> els = <JournalElement>[];

  final JournalTripPhoto heroPhoto = v == 0 ? p0 : (v == 1 ? p2 : p3);
  els.addAll(<JournalElement>[
    JournalHeaderElement(
      id: _uid('header', r),
      x: 22,
      y: 20,
      width: 376,
      rotation: 0,
      zIndex: 14,
      dayNumber: trip.dayNumber,
      title: trip.title,
      subtitle: trip.location,
      variant: v == 1
          ? JournalHeaderVariant.darkroom
          : JournalHeaderVariant.editorial,
      kicker:
          'ISSUE 0${trip.dayNumber} · ${trip.regionTag} · ${trip.dateLabel}',
    ),
    JournalPhotoElement(
      id: _uid('photo-1', r),
      x: 22,
      y: 100,
      width: 376,
      height: 236,
      rotation: 0,
      zIndex: 12,
      src: heroPhoto.src,
      alt: heroPhoto.alt,
      caption: heroPhoto.caption,
      frameStyle: v == 2
          ? JournalPhotoFrameStyle.washiTape
          : JournalPhotoFrameStyle.editorialMat,
      tapeStyle: JournalTapeStyle.sageKraft,
    ),
    JournalEditorialProseElement(
      id: _uid('prose', r),
      x: 22,
      y: 356,
      width: 376,
      rotation: 0,
      zIndex: 16,
      kicker: v == 1 ? copy.nightEditionKicker : copy.travelEssayKicker,
      heading: trip.editorialHeading,
      body: trip.editorialProse,
      pullQuote: v == 2 ? null : trip.stickyQuote,
    ),
    JournalMinimalCaptionElement(
      id: _uid('caption', r),
      x: 22,
      y: 626,
      width: 376,
      rotation: 0,
      zIndex: 18,
      text: v == 2 ? trip.stickyQuote : trip.minimalCaption,
      meta: '${trip.coordinates} · ${trip.weatherNote}',
      showRule: true,
      align: v == 2 ? JournalCaptionAlign.center : JournalCaptionAlign.left,
    ),
  ]);
  return _clampElementsToSafeBounds(els);
}
