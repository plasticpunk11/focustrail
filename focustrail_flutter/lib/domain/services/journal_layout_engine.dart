import 'dart:math' as math;

import '../models/journal_models.dart';
import 'journal_generation_copy.dart';

/// wandernote `layoutEngine.ts` 的逐行移植（纯函数，随机源可注入以便对拍）。
///
/// 随机对齐约定：TS 侧 `Math.random` 由测试脚本 monkeypatch 为同种子 mulberry32；
/// Dart 侧注入 [Mulberry32] 同种子实例，两边消耗随机数的次数与顺序一致
/// （`uid`/`jitter`/`pickRandom` 各消耗 1 次），从而保证逐字段一致。
/// 元素 `id` 因 JS `toString(36)` 无法精确复刻，对拍时两侧剔除。

/// 可种子化的随机源（mulberry32），供黄金对拍复现 TS 侧随机序列。
class Mulberry32 implements math.Random {
  factory Mulberry32(int seed) => Mulberry32._(seed & 0xFFFFFFFF);

  Mulberry32._(int seed) : _a = seed;

  int _a;

  @override
  double nextDouble() {
    _a = (_a + 0x6D2B79F5) & 0xFFFFFFFF;
    int t = _a;
    t = _imul(t ^ (t >> 15), t | 1);
    t = (t ^ ((t + _imul(t ^ (t >> 7), t | 1)) & 0xFFFFFFFF)) & 0xFFFFFFFF;
    final int r = (t ^ (t >> 14)) & 0xFFFFFFFF;
    return r / 4294967296;
  }

  @override
  int nextInt(int max) => (nextDouble() * max).floor();

  @override
  bool nextBool() => nextDouble() < 0.5;

  static int _imul(int a, int b) => (a * b) & 0xFFFFFFFF;
}

math.Random _rngOf(math.Random? rng) =>
    rng ?? Mulberry32(DateTime.now().microsecondsSinceEpoch);

/// 与 JS `Math.round` 一致（Dart `round()` 对 -0.5 行为不同）。
double _tsRound(double v) => (v + 0.5).floorToDouble();

/// JS `Math.min`（限定 double）。
double _tsMin(double a, double b) => a < b ? a : b;

/// JS `Math.max`（限定 double）。
double _tsMax(double a, double b) => a > b ? a : b;

/// 与 TS `Number(x.toFixed(1))` 一致。
double _toFixed1(double v) => double.parse(v.toStringAsFixed(1));

String _uid(String prefix, math.Random rng) {
  final int v = (rng.nextDouble() * 2176782336).floor();
  return '$prefix-${v.toRadixString(36).padLeft(6, '0')}';
}

double _jitter(double amount, math.Random rng) =>
    _tsRound((rng.nextDouble() * 2 - 1) * amount * 10) / 10;

T _pickRandom<T>(List<T> list, math.Random rng) =>
    list[(rng.nextDouble() * list.length).floor()];

/// `postcard-cutout` 是展示别名，引擎内归一化为 `vintage-postcard`。
JournalTemplateId normalizeJournalTemplateId(JournalTemplateId id) =>
    id == JournalTemplateId.postcardCutout
    ? JournalTemplateId.vintagePostcard
    : id;

JournalTemplateBlueprint getJournalTemplateBlueprint(JournalTemplateId id) {
  final JournalTemplateId normalized = normalizeJournalTemplateId(id);
  return kJournalLayoutTemplates.firstWhere(
    (JournalTemplateBlueprint t) => t.id == normalized,
    orElse: () => kJournalLayoutTemplates.first,
  );
}

/// 模板变体的纸张/字体主题。
class JournalVariantTheme {
  const JournalVariantTheme({
    required this.paperStyle,
    required this.fontStyle,
    required this.label,
  });

  final JournalPaperStyle paperStyle;
  final JournalFontStyle fontStyle;
  final String label;

  @override
  bool operator ==(Object other) =>
      other is JournalVariantTheme &&
      other.paperStyle == paperStyle &&
      other.fontStyle == fontStyle &&
      other.label == label;

  @override
  int get hashCode => Object.hash(paperStyle, fontStyle, label);
}

const Map<JournalTemplateId, List<JournalVariantTheme>>
_kJournalTemplateVariantThemes = <JournalTemplateId, List<JournalVariantTheme>>{
  JournalTemplateId.routeGuide: <JournalVariantTheme>[
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.mintDots,
      fontStyle: JournalFontStyle.handwriting,
      label: 'journalVarMintJournal',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.kraftDots,
      fontStyle: JournalFontStyle.retro,
      label: 'journalVarKraftRetro',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.sageMatte,
      fontStyle: JournalFontStyle.literary,
      label: 'journalVarSageGuide',
    ),
  ],
  JournalTemplateId.fieldAtlas: <JournalVariantTheme>[
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.sageMatte,
      fontStyle: JournalFontStyle.literary,
      label: 'journalVarSageAtlas',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.creamDots,
      fontStyle: JournalFontStyle.retro,
      label: 'journalVarCreamMirror',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.newsprint,
      fontStyle: JournalFontStyle.handwriting,
      label: 'journalVarNewsNotes',
    ),
  ],
  JournalTemplateId.editorialSpread: <JournalVariantTheme>[
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.newsprint,
      fontStyle: JournalFontStyle.literary,
      label: 'journalVarNewsDay',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.darkFilm,
      fontStyle: JournalFontStyle.retro,
      label: 'journalVarDarkIssue',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.linenGrid,
      fontStyle: JournalFontStyle.literary,
      label: 'journalVarLinenGrid',
    ),
  ],
  JournalTemplateId.minimalGallery: <JournalVariantTheme>[
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.linenGrid,
      fontStyle: JournalFontStyle.retro,
      label: 'journalVarWhiteGallery',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.darkFilm,
      fontStyle: JournalFontStyle.literary,
      label: 'journalVarDarkGallery',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.newsprint,
      fontStyle: JournalFontStyle.literary,
      label: 'journalVarNewsInstant',
    ),
  ],
  JournalTemplateId.filmDarkroom: <JournalVariantTheme>[
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.darkFilm,
      fontStyle: JournalFontStyle.retro,
      label: 'journalVarDarkRoom',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.kraftDots,
      fontStyle: JournalFontStyle.retro,
      label: 'journalVarKraftProof',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.linenGrid,
      fontStyle: JournalFontStyle.literary,
      label: 'journalVarWhitePrint',
    ),
  ],
  JournalTemplateId.vintagePostcard: <JournalVariantTheme>[
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.kraftDots,
      fontStyle: JournalFontStyle.literary,
      label: 'journalVarKraftAir',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.creamDots,
      fontStyle: JournalFontStyle.handwriting,
      label: 'journalVarCreamMail',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.mintDots,
      fontStyle: JournalFontStyle.retro,
      label: 'journalVarMintBreeze',
    ),
  ],
  JournalTemplateId.polaroidMosaic: <JournalVariantTheme>[
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.creamDots,
      fontStyle: JournalFontStyle.handwriting,
      label: 'journalVarCreamCollage',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.mintDots,
      fontStyle: JournalFontStyle.playful,
      label: 'journalVarMintMirror',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.kraftDots,
      fontStyle: JournalFontStyle.retro,
      label: 'journalVarKraftMail',
    ),
  ],
  JournalTemplateId.quadScrapbook: <JournalVariantTheme>[
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.creamDots,
      fontStyle: JournalFontStyle.playful,
      label: 'journalVarCreamQuad',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.darkFilm,
      fontStyle: JournalFontStyle.retro,
      label: 'journalVarDarkWall',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.sageMatte,
      fontStyle: JournalFontStyle.handwriting,
      label: 'journalVarSageMix',
    ),
  ],
  JournalTemplateId.timelineNotes: <JournalVariantTheme>[
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.mintDots,
      fontStyle: JournalFontStyle.playful,
      label: 'journalVarMintSchedule',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.creamDots,
      fontStyle: JournalFontStyle.handwriting,
      label: 'journalVarCreamSymmetry',
    ),
    JournalVariantTheme(
      paperStyle: JournalPaperStyle.newsprint,
      fontStyle: JournalFontStyle.literary,
      label: 'journalVarNewsDocumentary',
    ),
  ],
};

JournalVariantTheme getJournalTemplateVariantTheme(
  JournalTemplateId id, [
  int variant = 0,
]) {
  final JournalTemplateId normalized = normalizeJournalTemplateId(id);
  final int idx = ((variant % 3) + 3) % 3;
  return _kJournalTemplateVariantThemes[normalized]![idx];
}

const List<JournalTapeStyle> _kJournalTapes = <JournalTapeStyle>[
  JournalTapeStyle.yellowDots,
  JournalTapeStyle.blueStripes,
  JournalTapeStyle.sageKraft,
  JournalTapeStyle.crimsonGingham,
];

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

/// 蓝图驱动的整页版式生成（9 模板 × 3 变体，对应源 `generateLayoutElements`）。
List<JournalElement> generateJournalLayoutElements(
  TripData trip,
  JournalTemplateId rawTemplateId, {
  bool randomizeVariation = false,
  int styleVariant = 0,
  math.Random? rng,
  required JournalGenerationCopy copy,
}) {
  final math.Random r = _rngOf(rng);
  final JournalTemplateId templateId = normalizeJournalTemplateId(
    rawTemplateId,
  );
  final int v = ((styleVariant % 3) + 3) % 3;
  final List<JournalTripPhoto> photos = trip.photos;
  final JournalTripPhoto p0 = photos[0];
  final JournalTripPhoto p1 = photos.length > 1 ? photos[1] : photos[0];
  final JournalTripPhoto p2 = photos.length > 2 ? photos[2] : photos[0];
  final JournalTripPhoto p3 = photos.length > 3
      ? photos[3]
      : (photos.length > 1 ? photos[1] : photos[0]);

  double tilt(double base) =>
      randomizeVariation ? _toFixed1(base + _jitter(1.2, r)) : base;
  int shift(double base, [int max = 3]) => randomizeVariation
      ? _tsRound(base + _jitter(max.toDouble(), r)).toInt()
      : base.toInt();

  final List<JournalElement> els = <JournalElement>[];

  // 1. 路线导览版 (Route Guide: 3 sub-styles)
  if (templateId == JournalTemplateId.routeGuide) {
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

  // 2. 田野手绘志 (Field Atlas: 3 sub-styles)
  if (templateId == JournalTemplateId.fieldAtlas) {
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

  // 3. 杂志双栏画报 (Editorial Spread: 3 sub-styles including dark-film night issue)
  if (templateId == JournalTemplateId.editorialSpread) {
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

  // 4. 极简画廊三联 (Minimal Gallery: 3 sub-styles)
  if (templateId == JournalTemplateId.minimalGallery) {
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

  // 5. 暗房35mm胶片 (Film Darkroom: 3 sub-styles)
  if (templateId == JournalTemplateId.filmDarkroom) {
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

  // 6. 航空明信片 (Vintage Postcard: 3 sub-styles)
  if (templateId == JournalTemplateId.vintagePostcard) {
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

  // 7. 拍立得贴纸拼贴 (Polaroid Mosaic: 3 sub-styles)
  if (templateId == JournalTemplateId.polaroidMosaic) {
    final bool mirror = v == 1;
    final JournalTripPhoto pA = v == 0 ? p0 : (v == 1 ? p2 : p1);
    final JournalTripPhoto pB = v == 0 ? p2 : (v == 1 ? p3 : p0);
    final JournalTripPhoto pC = v == 0 ? p1 : (v == 1 ? p0 : p3);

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
        variant: JournalHeaderVariant.badge,
      ),
      JournalStampElement(
        id: _uid('stamp', r),
        x: shift(296).toDouble(),
        y: shift(18).toDouble(),
        width: 90,
        rotation: tilt(-9),
        zIndex: 26,
        mainText: trip.stampMain,
        subText: trip.stampSub,
        color: v == 2 ? '#9E3A33' : '#C83E37',
      ),
      JournalPhotoElement(
        id: _uid('photo-1', r),
        x: shift(20).toDouble(),
        y: shift(92).toDouble(),
        width: mirror ? 168 : 194,
        height: mirror ? 168 : 158,
        rotation: tilt(-2.8),
        zIndex: 15,
        src: pA.src,
        alt: pA.alt,
        caption: pA.caption,
        frameStyle: mirror
            ? JournalPhotoFrameStyle.roundClip
            : (v == 2
                  ? JournalPhotoFrameStyle.postcard
                  : JournalPhotoFrameStyle.polaroid),
        tapeStyle: JournalTapeStyle.yellowDots,
      ),
      JournalPhotoElement(
        id: _uid('photo-2', r),
        x: shift(mirror ? 204 : 228).toDouble(),
        y: shift(96).toDouble(),
        width: mirror ? 192 : 168,
        height: mirror ? 156 : 168,
        rotation: tilt(2.6),
        zIndex: 16,
        src: pB.src,
        alt: pB.alt,
        caption: pB.caption,
        frameStyle: mirror
            ? JournalPhotoFrameStyle.polaroid
            : (v == 2
                  ? JournalPhotoFrameStyle.washiTape
                  : JournalPhotoFrameStyle.roundClip),
        tapeStyle: JournalTapeStyle.blueStripes,
      ),
      JournalStickyNoteElement(
        id: _uid('sticky', r),
        x: shift(mirror ? 202 : 24).toDouble(),
        y: shift(274).toDouble(),
        width: 194,
        rotation: tilt(mirror ? 1.8 : -1.8),
        zIndex: 18,
        text: trip.stickyQuote,
        tone: v == 1
            ? JournalStickyTone.mint
            : (v == 2 ? JournalStickyTone.cream : JournalStickyTone.yellow),
        tapeStyle: v == 2
            ? JournalTapeStyle.crimsonGingham
            : JournalTapeStyle.blueStripes,
      ),
      JournalPhotoElement(
        id: _uid('photo-3', r),
        x: shift(mirror ? 24 : 228).toDouble(),
        y: shift(284).toDouble(),
        width: 168,
        height: 138,
        rotation: tilt(mirror ? -2.2 : 2.2),
        zIndex: 17,
        src: pC.src,
        alt: pC.alt,
        caption: pC.caption,
        frameStyle: v == 2
            ? JournalPhotoFrameStyle.polaroid
            : JournalPhotoFrameStyle.washiTape,
        tapeStyle: JournalTapeStyle.yellowDots,
      ),
      JournalHighlightsElement(
        id: _uid('highlights', r),
        x: 24,
        y: 454,
        width: 286,
        rotation: 0,
        zIndex: 19,
        heading: trip.highlightsTitle,
        items: trip.highlights,
        bulletStyle: JournalBulletStyle.star,
      ),
      JournalTornNoteElement(
        id: _uid('torn', r),
        x: shift(218).toDouble(),
        y: shift(592).toDouble(),
        width: 178,
        rotation: tilt(2.1),
        zIndex: 23,
        text: trip.tornNote,
      ),
      JournalDoodleElement(
        id: _uid('doodle-star', r),
        x: 344,
        y: 446,
        width: 40,
        rotation: tilt(10),
        zIndex: 25,
        kind: v == 2 ? JournalDoodleKind.spark : JournalDoodleKind.star,
        color: '#E3A72F',
      ),
      JournalDoodleElement(
        id: _uid('doodle-heart', r),
        x: 36,
        y: 598,
        width: 38,
        rotation: tilt(-10),
        zIndex: 25,
        kind: JournalDoodleKind.heart,
        color: '#D14545',
      ),
    ]);
    return _clampElementsToSafeBounds(els);
  }

  // 8. 四格照片墙 (Quad Scrapbook: 3 sub-styles)
  if (templateId == JournalTemplateId.quadScrapbook) {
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

  // 9. 慢时光日程本 (Timeline Notes: 3 sub-styles)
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

/// 反相似洗牌的选中结果。
class JournalHighContrastPick {
  const JournalHighContrastPick({
    required this.template,
    required this.paperStyle,
    required this.fontStyle,
    required this.styleVariant,
  });

  final JournalTemplateBlueprint template;
  final JournalPaperStyle paperStyle;
  final JournalFontStyle fontStyle;
  final int styleVariant;
}

/// 「随机整理」的高对比反相似洗牌（对应源 `pickHighContrastTemplate`）。
JournalHighContrastPick pickHighContrastJournalTemplate(
  JournalTemplateId currentId, {
  List<JournalTemplateId> recentHistory = const <JournalTemplateId>[],
  math.Random? rng,
}) {
  final math.Random r = _rngOf(rng);
  final JournalTemplateBlueprint current = getJournalTemplateBlueprint(
    currentId,
  );
  final List<JournalTemplateId> recent = recentHistory.length > 3
      ? recentHistory.sublist(recentHistory.length - 3)
      : recentHistory;
  final Set<JournalTemplateId> recentSet = recent
      .map<JournalTemplateId>(normalizeJournalTemplateId)
      .toSet();

  List<JournalTemplateBlueprint> candidates = kJournalLayoutTemplates
      .where(
        (JournalTemplateBlueprint t) =>
            t.id != current.id &&
            t.genre != current.genre &&
            (t.photoCount != current.photoCount ||
                t.hasMap != current.hasMap) &&
            !recentSet.contains(t.id),
      )
      .toList();

  if (candidates.isEmpty) {
    candidates = kJournalLayoutTemplates
        .where(
          (JournalTemplateBlueprint t) =>
              t.id != current.id && t.genre != current.genre,
        )
        .toList();
  }

  if (candidates.isEmpty) {
    candidates = kJournalLayoutTemplates
        .where((JournalTemplateBlueprint t) => t.id != current.id)
        .toList();
  }

  final JournalTemplateBlueprint chosen = _pickRandom(candidates, r);
  final int styleVariant = (r.nextDouble() * 3).floor();
  final JournalVariantTheme theme = getJournalTemplateVariantTheme(
    chosen.id,
    styleVariant,
  );
  return JournalHighContrastPick(
    template: chosen,
    paperStyle: theme.paperStyle,
    fontStyle: theme.fontStyle,
    styleVariant: styleVariant,
  );
}

/// 「多元混排」自适应编排（1-4 张照片，对应源 `composeAdaptiveLayout`）。
List<JournalElement> composeAdaptiveJournalLayout(
  JournalExtractedContentBag bag,
  JournalTemplateId templateId, {
  bool randomizeVariation = true,
  math.Random? rng,
}) {
  final math.Random r = _rngOf(rng);
  final List<JournalElement> result = <JournalElement>[];
  double tilt(double base) =>
      randomizeVariation ? _toFixed1(base + _jitter(1.6, r)) : base;
  int shift(double base, [int max = 4]) => randomizeVariation
      ? _tsRound(base + _jitter(max.toDouble(), r)).toInt()
      : base.toInt();
  JournalTapeStyle pickTape() => randomizeVariation
      ? _pickRandom(_kJournalTapes, r)
      : JournalTapeStyle.yellowDots;

  final int nPhotos = bag.photos.length;
  final bool hasMap = bag.map != null;

  result.add(
    _withGeometry(
      bag.header,
      x: 20,
      y: 18,
      width: 248,
      rotation: 0,
      zIndex: 14,
    ),
  );

  for (int idx = 0; idx < bag.stamps.length; idx++) {
    final JournalStampElement st = bag.stamps[idx];
    result.add(
      _withGeometry(
        st,
        x: (idx == 0 ? shift(298, 5) : shift(36, 10)).toDouble(),
        y: (idx == 0 ? shift(18, 4) : shift(580, 10)).toDouble(),
        width: 90,
        rotation: tilt(idx == 0 ? -10 : 12),
        zIndex: 28 + idx,
      ),
    );
  }

  void placeTextsInZone(
    List<JournalElement> blocks,
    double startX,
    double startY,
    double width,
    double maxBottom, {
    int baseZ = 18,
  }) {
    double cursorY = startY;
    for (int idx = 0; idx < blocks.length; idx++) {
      final JournalElement blk = blocks[idx];
      final double h = _estimateTextHeight(blk).toDouble();
      if (cursorY + 36 > maxBottom && idx > 0) {
        cursorY = startY > maxBottom - h ? startY : maxBottom - h;
      }
      final double adjustedWidth = switch (blk) {
        JournalTornNoteElement _ => width < 196 ? width : 196,
        JournalStickyNoteElement _ => width < 232 ? width : 232,
        _ => width,
      };
      final double rot = switch (blk) {
        JournalStickyNoteElement _ => tilt(idx % 2 == 0 ? -1.8 : 1.6),
        JournalTornNoteElement _ => tilt(-1.5),
        _ => 0,
      };
      result.add(
        _withGeometry(
          blk,
          x: blk is JournalTornNoteElement
              ? shift(
                  _tsMin(210, startX + _tsMax(0, width - adjustedWidth) * 0.5),
                  5,
                ).toDouble()
              : startX,
          y: cursorY,
          width: adjustedWidth,
          rotation: rot,
          zIndex: baseZ + idx,
        ),
      );
      cursorY += h + 12;
    }
  }

  if (nPhotos == 0) {
    double curY = 92;
    if (bag.map != null) {
      result.add(
        _relocateMap(
          bag.map!,
          x: 16,
          y: curY,
          width: 388,
          height: 196,
          zIndex: 6,
        ),
      );
      curY += 210;
    }
    placeTextsInZone(bag.textBlocks, 24, curY, 368, 660);
  } else if (nPhotos == 1) {
    result.add(
      _relocatePhoto(
        bag.photos[0],
        x: 24,
        y: 96,
        width: 372,
        height: 224,
        rotation: 0,
        zIndex: 15,
        frameStyle: JournalPhotoFrameStyle.editorialMat,
        tapeStyle: pickTape(),
      ),
    );
    placeTextsInZone(bag.textBlocks, 24, 342, 372, 670);
  } else if (nPhotos == 2) {
    final JournalPhotoElement p1 = bag.photos[0];
    final JournalPhotoElement p2 = bag.photos[1];
    if (hasMap && bag.map != null) {
      result.add(
        _relocateMap(
          bag.map!,
          x: 16,
          y: 86,
          width: 388,
          height: 202,
          zIndex: 5,
        ),
      );
      result.add(
        _relocatePhoto(
          p1,
          x: shift(116, 5).toDouble(),
          y: shift(214, 4).toDouble(),
          width: 272,
          height: 154,
          rotation: tilt(0.8),
          zIndex: 14,
          frameStyle: JournalPhotoFrameStyle.dieCut,
          tapeStyle: pickTape(),
        ),
      );
      placeTextsInZone(
        _slice(bag.textBlocks, 0, 1),
        24,
        384,
        340,
        492,
        baseZ: 15,
      );
      result.add(
        _relocatePhoto(
          p2,
          x: shift(28, 4).toDouble(),
          y: shift(504, 4).toDouble(),
          width: 164,
          height: 138,
          rotation: tilt(-2.4),
          zIndex: 16,
          frameStyle: JournalPhotoFrameStyle.polaroid,
          tapeStyle: pickTape(),
        ),
      );
      placeTextsInZone(
        _slice(bag.textBlocks, 1),
        206,
        514,
        192,
        675,
        baseZ: 20,
      );
    } else {
      result.add(
        _relocatePhoto(
          p1,
          x: shift(22, 4).toDouble(),
          y: 94,
          width: 192,
          height: 158,
          rotation: tilt(-2.4),
          zIndex: 15,
          frameStyle: JournalPhotoFrameStyle.polaroid,
          tapeStyle: pickTape(),
        ),
      );
      result.add(
        _relocatePhoto(
          p2,
          x: shift(222, 4).toDouble(),
          y: 108,
          width: 170,
          height: 158,
          rotation: tilt(2.5),
          zIndex: 16,
          frameStyle: JournalPhotoFrameStyle.washiTape,
          tapeStyle: pickTape(),
        ),
      );
      placeTextsInZone(bag.textBlocks, 24, 286, 368, 675, baseZ: 18);
    }
  } else if (nPhotos == 3) {
    final JournalPhotoElement p1 = bag.photos[0];
    final JournalPhotoElement p2 = bag.photos[1];
    final JournalPhotoElement p3 = bag.photos[2];
    result.add(
      _relocatePhoto(
        p1,
        x: shift(20, 4).toDouble(),
        y: 92,
        width: 184,
        height: 150,
        rotation: tilt(-2.2),
        zIndex: 15,
        frameStyle: JournalPhotoFrameStyle.polaroid,
        tapeStyle: pickTape(),
      ),
    );
    result.add(
      _relocatePhoto(
        p2,
        x: shift(220, 4).toDouble(),
        y: 96,
        width: 172,
        height: 172,
        rotation: tilt(2.3),
        zIndex: 16,
        frameStyle: JournalPhotoFrameStyle.roundClip,
        tapeStyle: pickTape(),
      ),
    );
    result.add(
      _relocatePhoto(
        p3,
        x: shift(218, 4).toDouble(),
        y: 288,
        width: 178,
        height: 144,
        rotation: tilt(1.9),
        zIndex: 17,
        frameStyle: JournalPhotoFrameStyle.washiTape,
        tapeStyle: pickTape(),
      ),
    );
    placeTextsInZone(
      _slice(bag.textBlocks, 0, 1),
      24,
      276,
      182,
      444,
      baseZ: 18,
    );
    placeTextsInZone(_slice(bag.textBlocks, 1), 24, 464, 368, 675, baseZ: 19);
  } else {
    final JournalPhotoElement p1 = bag.photos[0];
    final JournalPhotoElement p2 = bag.photos[1];
    final JournalPhotoElement p3 = bag.photos[2];
    final JournalPhotoElement p4 = bag.photos[3];
    result.addAll(<JournalElement>[
      _relocatePhoto(
        p1,
        x: shift(20, 4).toDouble(),
        y: 90,
        width: 178,
        height: 138,
        rotation: tilt(-2.1),
        zIndex: 14,
        frameStyle: JournalPhotoFrameStyle.polaroid,
        tapeStyle: pickTape(),
      ),
      _relocatePhoto(
        p2,
        x: shift(216, 4).toDouble(),
        y: 94,
        width: 178,
        height: 138,
        rotation: tilt(2.1),
        zIndex: 15,
        frameStyle: JournalPhotoFrameStyle.washiTape,
        tapeStyle: pickTape(),
      ),
      _relocatePhoto(
        p3,
        x: shift(22, 4).toDouble(),
        y: 256,
        width: 166,
        height: 166,
        rotation: tilt(-1.8),
        zIndex: 16,
        frameStyle: JournalPhotoFrameStyle.roundClip,
        tapeStyle: pickTape(),
      ),
      _relocatePhoto(
        p4,
        x: shift(210, 4).toDouble(),
        y: 262,
        width: 184,
        height: 144,
        rotation: tilt(1.8),
        zIndex: 17,
        frameStyle: JournalPhotoFrameStyle.dieCut,
        tapeStyle: pickTape(),
      ),
    ]);
    placeTextsInZone(bag.textBlocks, 24, 448, 368, 675, baseZ: 18);
  }

  for (int idx = 0; idx < bag.tickets.length; idx++) {
    final JournalTicketElement tk = bag.tickets[idx];
    result.add(
      _withGeometry(
        tk,
        x: (idx == 0 ? shift(24, 5) : shift(236, 5)).toDouble(),
        y: (nPhotos >= 4 ? shift(578, 4) : shift(590, 6)).toDouble(),
        width: 152,
        rotation: tilt(-2.2),
        zIndex: 23 + idx,
      ),
    );
  }

  const List<MapEntry<double, double>> kDoodlePositions =
      <MapEntry<double, double>>[
        MapEntry<double, double>(348, 448),
        MapEntry<double, double>(342, 556),
      ];
  for (int idx = 0; idx < bag.doodles.length; idx++) {
    final JournalDoodleElement dd = bag.doodles[idx];
    final MapEntry<double, double> pos =
        kDoodlePositions[idx % kDoodlePositions.length];
    result.add(
      _withGeometry(
        dd,
        x: shift(pos.key, 6).toDouble(),
        y: shift(pos.value, 6).toDouble(),
        width: dd.width,
        rotation: tilt(dd.rotation),
        zIndex: 26 + idx,
      ),
    );
  }

  return _clampElementsToSafeBounds(result);
}

/// 多元混排的生成结果。
class JournalDiverseMixResult {
  const JournalDiverseMixResult({
    required this.elements,
    required this.templateId,
    required this.paperStyle,
    required this.fontStyle,
  });

  final List<JournalElement> elements;
  final JournalTemplateId templateId;
  final JournalPaperStyle paperStyle;
  final JournalFontStyle fontStyle;
}

/// 用 trip 自带 4 图池生成一组多元混排（对应源 `generateDiverseMixElements`）。
JournalDiverseMixResult generateJournalDiverseMixElements(
  TripData trip,
  String mixId, {
  math.Random? rng,
  required JournalGenerationCopy copy,
}) {
  final Map<String, JournalTemplateId> mixMap = <String, JournalTemplateId>{
    'mix-1p-3t': JournalTemplateId.editorialSpread,
    'mix-2p-map': JournalTemplateId.routeGuide,
    'mix-3p-2t': JournalTemplateId.polaroidMosaic,
    'mix-4p-1t': JournalTemplateId.quadScrapbook,
  };
  final JournalTemplateId targetTpl =
      mixMap[mixId] ?? JournalTemplateId.routeGuide;
  final JournalTemplateBlueprint bp = getJournalTemplateBlueprint(targetTpl);
  final List<JournalElement> elements = generateJournalLayoutElements(
    trip,
    targetTpl,
    randomizeVariation: true,
    rng: rng,
    copy: copy,
  );
  return JournalDiverseMixResult(
    elements: elements,
    templateId: targetTpl,
    paperStyle: bp.defaultPaper,
    fontStyle: bp.defaultFont,
  );
}

JournalTemplateId pickNextJournalTemplate(
  JournalTemplateId current, {
  math.Random? rng,
}) => pickHighContrastJournalTemplate(current, rng: rng).template.id;

JournalPaperStyle pickRandomJournalPaper({math.Random? rng}) =>
    _pickRandom(const <JournalPaperStyle>[
      JournalPaperStyle.mintDots,
      JournalPaperStyle.creamDots,
      JournalPaperStyle.kraftDots,
      JournalPaperStyle.linenGrid,
      JournalPaperStyle.newsprint,
      JournalPaperStyle.sageMatte,
      JournalPaperStyle.darkFilm,
    ], _rngOf(rng));

JournalFontStyle pickRandomJournalFont({math.Random? rng}) =>
    _pickRandom(const <JournalFontStyle>[
      JournalFontStyle.handwriting,
      JournalFontStyle.literary,
      JournalFontStyle.playful,
      JournalFontStyle.retro,
    ], _rngOf(rng));
