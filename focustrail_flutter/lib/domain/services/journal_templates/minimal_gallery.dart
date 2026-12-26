part of '../journal_layout_engine.dart';

/// 极简画廊（Minimal Gallery，3 子样式）。
List<JournalElement> _generateMinimalGalleryLayout(
  _JournalTemplateContext ctx,
) {
  final TripData trip = ctx.trip;
  final int v = ctx.v;
  final math.Random r = ctx.r;
  final JournalTripPhoto p0 = ctx.p0;
  final JournalTripPhoto p1 = ctx.p1;
  final JournalTripPhoto p2 = ctx.p2;
  final JournalTripPhoto p3 = ctx.p3;
  final List<JournalElement> els = <JournalElement>[];

  final bool flipVertical = v == 1;
  final JournalPhotoFrameStyle frame = v == 2
      ? JournalPhotoFrameStyle.polaroid
      : JournalPhotoFrameStyle.editorialMat;

  if (flipVertical) {
    els.addAll(<JournalElement>[
      JournalHeaderElement(
        id: _uid('header', r),
        x: 20,
        y: 26,
        width: 380,
        rotation: 0,
        zIndex: 14,
        dayNumber: trip.dayNumber,
        title: trip.title,
        subtitle: '${trip.location} · ${trip.dateLabel}',
        variant: JournalHeaderVariant.minimal,
        kicker: trip.coordinates,
      ),
      JournalPhotoElement(
        id: _uid('photo-1', r),
        x: 22,
        y: 112,
        width: 181,
        height: 172,
        rotation: 0,
        zIndex: 13,
        src: p1.src,
        alt: p1.alt,
        caption: p1.caption,
        frameStyle: frame,
        tapeStyle: JournalTapeStyle.sageKraft,
      ),
      JournalPhotoElement(
        id: _uid('photo-2', r),
        x: 217,
        y: 112,
        width: 181,
        height: 172,
        rotation: 0,
        zIndex: 14,
        src: p3.src,
        alt: p3.alt,
        caption: p3.caption,
        frameStyle: frame,
        tapeStyle: JournalTapeStyle.sageKraft,
      ),
      JournalPhotoElement(
        id: _uid('photo-3', r),
        x: 22,
        y: 300,
        width: 376,
        height: 204,
        rotation: 0,
        zIndex: 12,
        src: p2.src,
        alt: p2.alt,
        caption: p2.caption,
        frameStyle: frame,
        tapeStyle: JournalTapeStyle.sageKraft,
      ),
      JournalMinimalCaptionElement(
        id: _uid('caption', r),
        x: 34,
        y: 544,
        width: 352,
        rotation: 0,
        zIndex: 18,
        text: trip.minimalCaption,
        meta: '${trip.regionTag} · ${trip.weatherNote}',
        showRule: true,
        align: JournalCaptionAlign.center,
      ),
    ]);
  } else {
    final JournalTripPhoto topP = v == 2 ? p1 : p0;
    final JournalTripPhoto leftP = v == 2 ? p0 : p2;
    final JournalTripPhoto rightP = p3;
    els.addAll(<JournalElement>[
      JournalHeaderElement(
        id: _uid('header', r),
        x: 20,
        y: 26,
        width: 380,
        rotation: 0,
        zIndex: 14,
        dayNumber: trip.dayNumber,
        title: trip.title,
        subtitle: '${trip.location} · ${trip.dateLabel}',
        variant: JournalHeaderVariant.minimal,
        kicker: trip.coordinates,
      ),
      JournalPhotoElement(
        id: _uid('photo-1', r),
        x: 22,
        y: 112,
        width: 376,
        height: 204,
        rotation: 0,
        zIndex: 12,
        src: topP.src,
        alt: topP.alt,
        caption: topP.caption,
        frameStyle: frame,
        tapeStyle: JournalTapeStyle.sageKraft,
      ),
      JournalPhotoElement(
        id: _uid('photo-2', r),
        x: 22,
        y: 332,
        width: 181,
        height: 172,
        rotation: 0,
        zIndex: 13,
        src: leftP.src,
        alt: leftP.alt,
        caption: leftP.caption,
        frameStyle: frame,
        tapeStyle: JournalTapeStyle.sageKraft,
      ),
      JournalPhotoElement(
        id: _uid('photo-3', r),
        x: 217,
        y: 332,
        width: 181,
        height: 172,
        rotation: 0,
        zIndex: 14,
        src: rightP.src,
        alt: rightP.alt,
        caption: rightP.caption,
        frameStyle: frame,
        tapeStyle: JournalTapeStyle.sageKraft,
      ),
      JournalMinimalCaptionElement(
        id: _uid('caption', r),
        x: 34,
        y: 544,
        width: 352,
        rotation: 0,
        zIndex: 18,
        text: trip.minimalCaption,
        meta: '${trip.regionTag} · ${trip.weatherNote}',
        showRule: true,
        align: JournalCaptionAlign.center,
      ),
    ]);
  }
  return _clampElementsToSafeBounds(els);
}
