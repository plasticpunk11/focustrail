part of '../journal_layout_engine.dart';

/// 从既有元素中分类抽取内容（多元混排编排的输入）。
class JournalExtractedContentBag {
  const JournalExtractedContentBag({
    required this.header,
    required this.map,
    required this.photos,
    required this.textBlocks,
    required this.tickets,
    required this.stamps,
    required this.doodles,
  });

  final JournalHeaderElement header;
  final JournalMapElement? map;
  final List<JournalPhotoElement> photos;
  final List<JournalElement> textBlocks;
  final List<JournalTicketElement> tickets;
  final List<JournalStampElement> stamps;
  final List<JournalDoodleElement> doodles;
}

JournalExtractedContentBag extractJournalContentFromElements(
  List<JournalElement> elements,
  TripData fallbackTrip, {
  math.Random? rng,
}) {
  final math.Random r = _rngOf(rng);

  final Iterable<JournalHeaderElement> headers = elements
      .whereType<JournalHeaderElement>();
  final JournalHeaderElement header = headers.isNotEmpty
      ? headers.first
      : JournalHeaderElement(
          id: _uid('header', r),
          x: 20,
          y: 18,
          width: 248,
          rotation: 0,
          zIndex: 14,
          dayNumber: fallbackTrip.dayNumber,
          title: fallbackTrip.title,
          subtitle: fallbackTrip.location,
          variant: JournalHeaderVariant.badge,
        );

  final Iterable<JournalMapElement> maps = elements
      .whereType<JournalMapElement>();
  final JournalMapElement? map = maps.isNotEmpty ? maps.first : null;

  final List<JournalPhotoElement> photos = elements
      .whereType<JournalPhotoElement>()
      .toList(growable: false);
  final List<JournalElement> textBlocks = elements
      .where(
        (JournalElement e) =>
            e is JournalHighlightsElement ||
            e is JournalScheduleElement ||
            e is JournalStickyNoteElement ||
            e is JournalTornNoteElement ||
            e is JournalEditorialProseElement ||
            e is JournalMinimalCaptionElement,
      )
      .toList(growable: false);
  final List<JournalTicketElement> tickets = elements
      .whereType<JournalTicketElement>()
      .toList(growable: false);
  final List<JournalStampElement> stamps = elements
      .whereType<JournalStampElement>()
      .toList(growable: false);
  final List<JournalDoodleElement> doodles = elements
      .whereType<JournalDoodleElement>()
      .toList(growable: false);

  return JournalExtractedContentBag(
    header: header,
    map: map,
    photos: photos,
    textBlocks: textBlocks,
    tickets: tickets,
    stamps: stamps,
    doodles: doodles,
  );
}
