part of '../journal_layout_engine.dart';

int _estimateTextHeight(JournalElement block) {
  if (block is JournalScheduleElement) {
    return 32 + block.items.length * 44;
  }
  if (block is JournalHighlightsElement) {
    return 30 + block.items.length * 36;
  }
  if (block is JournalStickyNoteElement) {
    final int lines = (block.text.length / 13).ceil();
    return 28 + (lines < 2 ? 2 : lines) * 22;
  }
  if (block is JournalEditorialProseElement) {
    final int charsPerLine = (block.width / 14).floor() < 14
        ? 14
        : (block.width / 14).floor();
    final int lines = (block.body.length / charsPerLine).ceil();
    return 44 + lines * 21 + (block.pullQuote != null ? 52 : 0);
  }
  if (block is JournalMinimalCaptionElement) {
    final String? meta = block.meta;
    return (meta != null && meta.isNotEmpty) ? 48 : 30;
  }
  return 46; // torn-note
}

/// TS `Array.prototype.slice` 的安全切片（start/end 越界时静默收敛，与 JS 语义一致）。
List<T> _slice<T>(List<T> list, int start, [int? end]) {
  int from = start;
  if (from < 0) from = 0;
  if (from > list.length) from = list.length;
  int to = end ?? list.length;
  if (to < from) to = from;
  if (to > list.length) to = list.length;
  return list.sublist(from, to);
}

/// 把元素坐标钳制进 420×700 逻辑画布安全边距。
List<JournalElement> _clampElementsToSafeBounds(List<JournalElement> elements) {
  const double safeMargin = 12;
  return elements.map((JournalElement el) {
    const double maxW = kJournalCanvasWidth - safeMargin * 2;
    final double width = el.width < maxW ? el.width : maxW;
    final double xMax = kJournalCanvasWidth - width - safeMargin;
    final double x = el.x < safeMargin
        ? safeMargin
        : (el.x > xMax ? xMax : el.x);
    final double approxH = switch (el) {
      final JournalPhotoElement e => e.height,
      final JournalMapElement e => e.height,
      JournalStampElement _ || JournalDoodleElement _ => width,
      JournalHeaderElement _ => 64,
      JournalTicketElement _ => 72,
      _ => _estimateTextHeight(el).toDouble(),
    };
    final double yMax = kJournalCanvasHeight - approxH - safeMargin;
    final double y = el.y < safeMargin
        ? safeMargin
        : (el.y > yMax ? yMax : el.y);
    return _withGeometry(
      el,
      x: x,
      y: y,
      width: width,
      rotation: el.rotation,
      zIndex: el.zIndex,
    );
  }).toList();
}

/// 重建同内容元素但替换几何字段（对应 TS 的 `{ ...el, x, y, width }`）。
JournalElement _withGeometry(
  JournalElement el, {
  required double x,
  required double y,
  required double width,
  required double rotation,
  required int zIndex,
}) {
  return switch (el) {
    final JournalHeaderElement e => JournalHeaderElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      dayNumber: e.dayNumber,
      title: e.title,
      subtitle: e.subtitle,
      variant: e.variant,
      kicker: e.kicker,
    ),
    final JournalMapElement e => JournalMapElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      tripId: e.tripId,
      height: e.height,
    ),
    final JournalPhotoElement e => JournalPhotoElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      src: e.src,
      alt: e.alt,
      caption: e.caption,
      frameStyle: e.frameStyle,
      tapeStyle: e.tapeStyle,
      height: e.height,
      filmCode: e.filmCode,
    ),
    final JournalHighlightsElement e => JournalHighlightsElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      heading: e.heading,
      items: e.items,
      bulletStyle: e.bulletStyle,
    ),
    final JournalScheduleElement e => JournalScheduleElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      dayLabel: e.dayLabel,
      items: e.items,
    ),
    final JournalEditorialProseElement e => JournalEditorialProseElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      kicker: e.kicker,
      heading: e.heading,
      body: e.body,
      pullQuote: e.pullQuote,
    ),
    final JournalMinimalCaptionElement e => JournalMinimalCaptionElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      text: e.text,
      meta: e.meta,
      showRule: e.showRule,
      align: e.align,
    ),
    final JournalStickyNoteElement e => JournalStickyNoteElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      text: e.text,
      tone: e.tone,
      tapeStyle: e.tapeStyle,
    ),
    final JournalTornNoteElement e => JournalTornNoteElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      text: e.text,
    ),
    final JournalTicketElement e => JournalTicketElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      title: e.title,
      serial: e.serial,
    ),
    final JournalStampElement e => JournalStampElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      mainText: e.mainText,
      subText: e.subText,
      color: e.color,
    ),
    final JournalDoodleElement e => JournalDoodleElement(
      id: e.id,
      x: x,
      y: y,
      width: width,
      rotation: rotation,
      zIndex: zIndex,
      kind: e.kind,
      color: e.color,
    ),
  };
}

JournalMapElement _relocateMap(
  JournalMapElement e, {
  required double x,
  required double y,
  required double width,
  required double height,
  required int zIndex,
}) {
  return JournalMapElement(
    id: e.id,
    x: x,
    y: y,
    width: width,
    rotation: 0,
    zIndex: zIndex,
    tripId: e.tripId,
    height: height,
  );
}

JournalPhotoElement _relocatePhoto(
  JournalPhotoElement e, {
  required double x,
  required double y,
  required double width,
  required double height,
  required double rotation,
  required int zIndex,
  required JournalPhotoFrameStyle frameStyle,
  required JournalTapeStyle tapeStyle,
}) {
  return JournalPhotoElement(
    id: e.id,
    x: x,
    y: y,
    width: width,
    rotation: rotation,
    zIndex: zIndex,
    src: e.src,
    alt: e.alt,
    caption: e.caption,
    frameStyle: frameStyle,
    tapeStyle: tapeStyle,
    height: height,
    filmCode: e.filmCode,
  );
}
