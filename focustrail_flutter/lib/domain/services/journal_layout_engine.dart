import 'dart:math' as math;

import '../models/journal_models.dart';
import 'journal_generation_copy.dart';

part 'journal_templates/journal_content_bag.dart';
part 'journal_templates/journal_layout_geometry.dart';
part 'journal_templates/route_guide.dart';
part 'journal_templates/field_atlas.dart';
part 'journal_templates/editorial_spread.dart';
part 'journal_templates/minimal_gallery.dart';
part 'journal_templates/film_darkroom.dart';
part 'journal_templates/vintage_postcard.dart';
part 'journal_templates/polaroid_mosaic.dart';
part 'journal_templates/quad_scrapbook.dart';
part 'journal_templates/timeline_notes.dart';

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

/// 单个模板函数共享的上下文；局部变量别名保持原实现逐行可读。
class _JournalTemplateContext {
  _JournalTemplateContext({
    required this.trip,
    required this.v,
    required this.r,
    required this.randomizeVariation,
    required this.copy,
  });

  final TripData trip;
  final int v;
  final math.Random r;
  final bool randomizeVariation;
  final JournalGenerationCopy copy;

  JournalTripPhoto get p0 => trip.photos[0];
  JournalTripPhoto get p1 => trip.photos.length > 1 ? trip.photos[1] : p0;
  JournalTripPhoto get p2 => trip.photos.length > 2 ? trip.photos[2] : p0;
  JournalTripPhoto get p3 => trip.photos.length > 3 ? trip.photos[3] : p1;

  double tilt(double base) =>
      randomizeVariation ? _toFixed1(base + _jitter(1.2, r)) : base;

  int shift(double base, [int max = 3]) => randomizeVariation
      ? _tsRound(base + _jitter(max.toDouble(), r)).toInt()
      : base.toInt();
}

/// 蓝图驱动的整页版式生成（9 模板 × 3 变体，对应源 `generateLayoutElements`）。
///
/// 具体模板实现按职责拆至 `journal_templates/<template>.dart`，本入口只做分发。
List<JournalElement> generateJournalLayoutElements(
  TripData trip,
  JournalTemplateId rawTemplateId, {
  bool randomizeVariation = false,
  int styleVariant = 0,
  math.Random? rng,
  required JournalGenerationCopy copy,
}) {
  final _JournalTemplateContext context = _JournalTemplateContext(
    trip: trip,
    v: ((styleVariant % 3) + 3) % 3,
    r: _rngOf(rng),
    randomizeVariation: randomizeVariation,
    copy: copy,
  );
  switch (normalizeJournalTemplateId(rawTemplateId)) {
    case JournalTemplateId.routeGuide:
      return _generateRouteGuideLayout(context);
    case JournalTemplateId.fieldAtlas:
      return _generateFieldAtlasLayout(context);
    case JournalTemplateId.editorialSpread:
      return _generateEditorialSpreadLayout(context);
    case JournalTemplateId.minimalGallery:
      return _generateMinimalGalleryLayout(context);
    case JournalTemplateId.filmDarkroom:
      return _generateFilmDarkroomLayout(context);
    case JournalTemplateId.vintagePostcard:
    case JournalTemplateId.postcardCutout:
      return _generateVintagePostcardLayout(context);
    case JournalTemplateId.polaroidMosaic:
      return _generatePolaroidMosaicLayout(context);
    case JournalTemplateId.quadScrapbook:
      return _generateQuadScrapbookLayout(context);
    case JournalTemplateId.timelineNotes:
      return _generateTimelineNotesLayout(context);
  }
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
