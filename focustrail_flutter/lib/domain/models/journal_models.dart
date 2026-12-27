import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';
import 'roam_journal.dart';

/// 手账逻辑画布宽高（px），与 wandernote 源一致。
const double kJournalCanvasWidth = 420;
const double kJournalCanvasHeight = 700;

/// 纸张样式（10 种，wire 对齐源 `PaperStyle`）。
enum JournalPaperStyle implements WireEnum {
  mintDots('mint-dots'),
  creamDots('cream-dots'),
  kraftDots('kraft-dots'),
  linenGrid('linen-grid'),
  darkFilm('dark-film'),
  sageMatte('sage-matte'),
  newsprint('newsprint'),
  parchmentMap('parchment-map'),
  cyanotypeStar('cyanotype-star'),
  sakuraLetter('sakura-letter');

  const JournalPaperStyle(this.wire);

  @override
  final String wire;

  static JournalPaperStyle fromWire(String value) =>
      _journalByWire(values, value, 'JournalPaperStyle');
}

/// 字体风格（4 种）。
enum JournalFontStyle implements WireEnum {
  handwriting('handwriting'),
  literary('literary'),
  playful('playful'),
  retro('retro');

  const JournalFontStyle(this.wire);

  @override
  final String wire;

  static JournalFontStyle fromWire(String value) =>
      _journalByWire(values, value, 'JournalFontStyle');
}

/// 照片相框样式（7 种）。
enum JournalPhotoFrameStyle implements WireEnum {
  polaroid('polaroid'),
  washiTape('washi-tape'),
  roundClip('round-clip'),
  dieCut('die-cut'),
  filmStrip('film-strip'),
  postcard('postcard'),
  editorialMat('editorial-mat');

  const JournalPhotoFrameStyle(this.wire);

  @override
  final String wire;

  static JournalPhotoFrameStyle fromWire(String value) =>
      _journalByWire(values, value, 'JournalPhotoFrameStyle');
}

/// 胶带样式（4 种）。
enum JournalTapeStyle implements WireEnum {
  yellowDots('yellow-dots'),
  blueStripes('blue-stripes'),
  sageKraft('sage-kraft'),
  crimsonGingham('crimson-gingham');

  const JournalTapeStyle(this.wire);

  @override
  final String wire;

  static JournalTapeStyle fromWire(String value) =>
      _journalByWire(values, value, 'JournalTapeStyle');
}

/// 版式模板（10 种；`postcardCutout` 会被引擎归一化为 `vintagePostcard`）。
enum JournalTemplateId implements WireEnum {
  routeGuide('route-guide'),
  fieldAtlas('field-atlas'),
  editorialSpread('editorial-spread'),
  minimalGallery('minimal-gallery'),
  filmDarkroom('film-darkroom'),
  vintagePostcard('vintage-postcard'),
  polaroidMosaic('polaroid-mosaic'),
  quadScrapbook('quad-scrapbook'),
  timelineNotes('timeline-notes'),
  postcardCutout('postcard-cutout');

  const JournalTemplateId(this.wire);

  @override
  final String wire;

  static JournalTemplateId fromWire(String value) =>
      _journalByWire(values, value, 'JournalTemplateId');
}

/// 模板流派（反相似洗牌用）。
enum JournalTemplateGenre implements WireEnum {
  mapGuide('map-guide'),
  editorial('editorial'),
  film('film'),
  scrapbook('scrapbook');

  const JournalTemplateGenre(this.wire);

  @override
  final String wire;

  static JournalTemplateGenre fromWire(String value) =>
      _journalByWire(values, value, 'JournalTemplateGenre');
}

/// 标题徽章变体。
enum JournalHeaderVariant implements WireEnum {
  badge('badge'),
  editorial('editorial'),
  minimal('minimal'),
  darkroom('darkroom');

  const JournalHeaderVariant(this.wire);

  @override
  final String wire;

  static JournalHeaderVariant fromWire(String value) =>
      _journalByWire(values, value, 'JournalHeaderVariant');
}

/// 涂鸦/贴纸图案（11 种）。
enum JournalDoodleKind implements WireEnum {
  heart('heart'),
  star('star'),
  arrow('arrow'),
  compass('compass'),
  spark('spark'),
  pin('pin'),
  waxSeal('wax-seal'),
  boardingPass('boarding-pass'),
  daisy('daisy'),
  postPigeon('post-pigeon'),
  starOrbit('star-orbit');

  const JournalDoodleKind(this.wire);

  @override
  final String wire;

  static JournalDoodleKind fromWire(String value) =>
      _journalByWire(values, value, 'JournalDoodleKind');
}

/// 手账地图地形（影响 RouteMapCard 的程序化底纹）。
enum TripMapTerrain implements WireEnum {
  alpine('alpine'),
  riverHills('river-hills'),
  coastalCliffs('coastal-cliffs');

  const TripMapTerrain(this.wire);

  @override
  final String wire;

  static TripMapTerrain fromWire(String value) =>
      _journalByWire(values, value, 'TripMapTerrain');
}

/// 看点列表的项目符号。
enum JournalBulletStyle implements WireEnum {
  star('star'),
  dash('dash'),
  dot('dot');

  const JournalBulletStyle(this.wire);

  @override
  final String wire;

  static JournalBulletStyle fromWire(String value) =>
      _journalByWire(values, value, 'JournalBulletStyle');
}

/// 极简短句对齐方式。
enum JournalCaptionAlign implements WireEnum {
  left('left'),
  center('center');

  const JournalCaptionAlign(this.wire);

  @override
  final String wire;

  static JournalCaptionAlign fromWire(String value) =>
      _journalByWire(values, value, 'JournalCaptionAlign');
}

/// 便签底色。
enum JournalStickyTone implements WireEnum {
  yellow('yellow'),
  cream('cream'),
  mint('mint');

  const JournalStickyTone(this.wire);

  @override
  final String wire;

  static JournalStickyTone fromWire(String value) =>
      _journalByWire(values, value, 'JournalStickyTone');
}

/// 照片纵横比。
enum JournalPhotoAspect implements WireEnum {
  landscape('landscape'),
  square('square');

  const JournalPhotoAspect(this.wire);

  @override
  final String wire;

  static JournalPhotoAspect fromWire(String value) =>
      _journalByWire(values, value, 'JournalPhotoAspect');
}

/// 模板线框骨架（蓝图元数据）。
enum JournalTemplateWireframe implements WireEnum {
  mapHero('map-hero'),
  atlasSplit('atlas-split'),
  magazine('magazine'),
  triptych('triptych'),
  film('film'),
  postcard('postcard'),
  mosaic('mosaic'),
  quad('quad'),
  timeline('timeline');

  const JournalTemplateWireframe(this.wire);

  @override
  final String wire;

  static JournalTemplateWireframe fromWire(String value) =>
      _journalByWire(values, value, 'JournalTemplateWireframe');
}

T _journalByWire<T extends Enum>(List<T> values, String wire, String label) {
  for (final T value in values) {
    final String candidate = switch (value) {
      final WireEnum e => e.wire,
      _ => value.name,
    };
    if (candidate == wire) return value;
  }
  throw FormatException('$label 未定义取值: $wire'); // i18n-ignore: 内部异常消息
}

// ---------------------------------------------------------------------------
// TripData（wandernote TripPreset 的 FocusTrail 派生形态，见执行计划 §5）
// ---------------------------------------------------------------------------

/// 手账地图上的途经点。
class JournalRouteStop {
  const JournalRouteStop({
    required this.num,
    required this.name,
    required this.x,
    required this.y,
    this.labelSide,
  });

  factory JournalRouteStop.fromJson(Map<String, dynamic> json) =>
      JournalRouteStop(
        num: jsonInt(json['num'], 'routeStop.num'),
        name: jsonString(json['name'], 'routeStop.name'),
        x: jsonDouble(json['x'], 'routeStop.x'),
        y: jsonDouble(json['y'], 'routeStop.y'),
        labelSide: jsonStringOrNull(json['labelSide'], 'routeStop.labelSide'),
      );

  final int num;
  final String name;

  /// SVG viewBox 内的百分比坐标（0..100）。
  final double x;
  final double y;

  /// 标签方位（top/bottom/left/right，可空）。
  final String? labelSide;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'num': num,
    'name': name,
    'x': x,
    'y': y,
    if (labelSide != null) 'labelSide': labelSide,
  };

  @override
  bool operator ==(Object other) =>
      other is JournalRouteStop &&
      other.num == num &&
      other.name == name &&
      other.x == x &&
      other.y == y &&
      other.labelSide == labelSide;

  @override
  int get hashCode => deepHash(<Object?>[num, name, x, y, labelSide]);
}

/// 手账地图上的城镇点。
class JournalMapTown {
  const JournalMapTown({required this.name, required this.x, required this.y});

  factory JournalMapTown.fromJson(Map<String, dynamic> json) => JournalMapTown(
    name: jsonString(json['name'], 'mapTown.name'),
    x: jsonDouble(json['x'], 'mapTown.x'),
    y: jsonDouble(json['y'], 'mapTown.y'),
  );

  final String name;
  final double x;
  final double y;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'name': name,
    'x': x,
    'y': y,
  };

  @override
  bool operator ==(Object other) =>
      other is JournalMapTown &&
      other.name == name &&
      other.x == x &&
      other.y == y;

  @override
  int get hashCode => deepHash(<Object?>[name, x, y]);
}

/// 日程条目。
class JournalScheduleItem {
  const JournalScheduleItem({
    required this.time,
    required this.title,
    required this.sub,
  });

  factory JournalScheduleItem.fromJson(Map<String, dynamic> json) =>
      JournalScheduleItem(
        time: jsonString(json['time'], 'scheduleItem.time'),
        title: jsonString(json['title'], 'scheduleItem.title'),
        sub: jsonString(json['sub'], 'scheduleItem.sub'),
      );

  final String time;
  final String title;
  final String sub;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'time': time,
    'title': title,
    'sub': sub,
  };

  @override
  bool operator ==(Object other) =>
      other is JournalScheduleItem &&
      other.time == time &&
      other.title == title &&
      other.sub == sub;

  @override
  int get hashCode => deepHash(<Object?>[time, title, sub]);
}

/// 手账照片素材（封面派生，见执行计划 §5）。
class JournalTripPhoto {
  const JournalTripPhoto({
    required this.id,
    required this.src,
    required this.alt,
    required this.caption,
    required this.aspect,
  });

  factory JournalTripPhoto.fromJson(Map<String, dynamic> json) =>
      JournalTripPhoto(
        id: jsonString(json['id'], 'tripPhoto.id'),
        src: jsonString(json['src'], 'tripPhoto.src'),
        alt: jsonString(json['alt'], 'tripPhoto.alt'),
        caption: jsonString(json['caption'], 'tripPhoto.caption'),
        aspect: JournalPhotoAspect.fromWire(
          jsonString(json['aspect'], 'tripPhoto.aspect'),
        ),
      );

  final String id;
  final String src;
  final String alt;
  final String caption;
  final JournalPhotoAspect aspect;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'src': src,
    'alt': alt,
    'caption': caption,
    'aspect': aspect.wire,
  };

  @override
  bool operator ==(Object other) =>
      other is JournalTripPhoto &&
      other.id == id &&
      other.src == src &&
      other.alt == alt &&
      other.caption == caption &&
      other.aspect == aspect;

  @override
  int get hashCode => deepHash(<Object?>[id, src, alt, caption, aspect]);
}

/// 一次「旅程」的完整数据（排版引擎与画布的输入）。
class TripData {
  const TripData({
    required this.id,
    required this.title,
    required this.location,
    required this.regionTag,
    required this.coordinates,
    required this.weatherNote,
    required this.dayNumber,
    required this.dateLabel,
    required this.stampMain,
    required this.stampSub,
    required this.routeDistance,
    required this.routeStops,
    required this.mapTowns,
    required this.mapTerrain,
    required this.highlightsTitle,
    required this.highlights,
    required this.schedule,
    required this.editorialHeading,
    required this.editorialProse,
    required this.minimalCaption,
    required this.stickyQuote,
    required this.tornNote,
    required this.ticketTitle,
    required this.ticketNo,
    required this.photos,
    this.roam,
  });

  factory TripData.fromJson(Map<String, dynamic> json) => TripData(
    id: jsonString(json['id'], 'trip.id'),
    title: jsonString(json['title'], 'trip.title'),
    location: jsonString(json['location'], 'trip.location'),
    regionTag: jsonString(json['regionTag'], 'trip.regionTag'),
    coordinates: jsonString(json['coordinates'], 'trip.coordinates'),
    weatherNote: jsonString(json['weatherNote'], 'trip.weatherNote'),
    dayNumber: jsonString(json['dayNumber'], 'trip.dayNumber'),
    dateLabel: jsonString(json['dateLabel'], 'trip.dateLabel'),
    stampMain: jsonString(json['stampMain'], 'trip.stampMain'),
    stampSub: jsonString(json['stampSub'], 'trip.stampSub'),
    routeDistance: jsonString(json['routeDistance'], 'trip.routeDistance'),
    routeStops: jsonList(json['routeStops'], 'trip.routeStops')
        .map(
          (Object? e) =>
              JournalRouteStop.fromJson(jsonMap(e, 'trip.routeStops[]')),
        )
        .toList(growable: false),
    mapTowns: jsonList(json['mapTowns'], 'trip.mapTowns')
        .map(
          (Object? e) => JournalMapTown.fromJson(jsonMap(e, 'trip.mapTowns[]')),
        )
        .toList(growable: false),
    mapTerrain: TripMapTerrain.fromWire(
      jsonString(json['mapTerrain'], 'trip.mapTerrain'),
    ),
    highlightsTitle: jsonString(
      json['highlightsTitle'],
      'trip.highlightsTitle',
    ),
    highlights: jsonList(json['highlights'], 'trip.highlights')
        .map((Object? e) => jsonString(e, 'trip.highlights[]'))
        .toList(growable: false),
    schedule: jsonList(json['schedule'], 'trip.schedule')
        .map(
          (Object? e) =>
              JournalScheduleItem.fromJson(jsonMap(e, 'trip.schedule[]')),
        )
        .toList(growable: false),
    editorialHeading: jsonString(
      json['editorialHeading'],
      'trip.editorialHeading',
    ),
    editorialProse: jsonString(json['editorialProse'], 'trip.editorialProse'),
    minimalCaption: jsonString(json['minimalCaption'], 'trip.minimalCaption'),
    stickyQuote: jsonString(json['stickyQuote'], 'trip.stickyQuote'),
    tornNote: jsonString(json['tornNote'], 'trip.tornNote'),
    ticketTitle: jsonString(json['ticketTitle'], 'trip.ticketTitle'),
    ticketNo: jsonString(json['ticketNo'], 'trip.ticketNo'),
    photos: jsonList(json['photos'], 'trip.photos')
        .map(
          (Object? e) => JournalTripPhoto.fromJson(jsonMap(e, 'trip.photos[]')),
        )
        .toList(growable: false),
    roam: json['roam'] == null
        ? null
        : RoamJournalSnapshot.fromJson(jsonMap(json['roam'], 'trip.roam')),
  );

  final String id;
  final String title;
  final String location;
  final String regionTag;
  final String coordinates;
  final String weatherNote;
  final String dayNumber;
  final String dateLabel;
  final String stampMain;
  final String stampSub;
  final String routeDistance;
  final List<JournalRouteStop> routeStops;
  final List<JournalMapTown> mapTowns;
  final TripMapTerrain mapTerrain;
  final String highlightsTitle;
  final List<String> highlights;
  final List<JournalScheduleItem> schedule;
  final String editorialHeading;
  final String editorialProse;
  final String minimalCaption;
  final String stickyQuote;
  final String tornNote;
  final String ticketTitle;
  final String ticketNo;
  final List<JournalTripPhoto> photos;

  /// 漫游手账快照；普通路线手账为 null。
  final RoamJournalSnapshot? roam;

  @override
  bool operator ==(Object other) =>
      other is TripData &&
      other.id == id &&
      other.title == title &&
      other.location == location &&
      other.regionTag == regionTag &&
      other.coordinates == coordinates &&
      other.weatherNote == weatherNote &&
      other.dayNumber == dayNumber &&
      other.dateLabel == dateLabel &&
      other.stampMain == stampMain &&
      other.stampSub == stampSub &&
      other.routeDistance == routeDistance &&
      deepListEquals<JournalRouteStop>(other.routeStops, routeStops) &&
      deepListEquals<JournalMapTown>(other.mapTowns, mapTowns) &&
      other.mapTerrain == mapTerrain &&
      other.highlightsTitle == highlightsTitle &&
      deepListEquals<String>(other.highlights, highlights) &&
      deepListEquals<JournalScheduleItem>(other.schedule, schedule) &&
      other.editorialHeading == editorialHeading &&
      other.editorialProse == editorialProse &&
      other.minimalCaption == minimalCaption &&
      other.stickyQuote == stickyQuote &&
      other.tornNote == tornNote &&
      other.ticketTitle == ticketTitle &&
      other.ticketNo == ticketNo &&
      deepListEquals<JournalTripPhoto>(other.photos, photos) &&
      other.roam == roam;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    title,
    location,
    regionTag,
    coordinates,
    weatherNote,
    dayNumber,
    dateLabel,
    stampMain,
    stampSub,
    routeDistance,
    routeStops,
    mapTowns,
    mapTerrain,
    highlightsTitle,
    highlights,
    schedule,
    editorialHeading,
    editorialProse,
    minimalCaption,
    stickyQuote,
    tornNote,
    ticketTitle,
    ticketNo,
    photos,
    roam,
  ]);

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'location': location,
    'regionTag': regionTag,
    'coordinates': coordinates,
    'weatherNote': weatherNote,
    'dayNumber': dayNumber,
    'dateLabel': dateLabel,
    'stampMain': stampMain,
    'stampSub': stampSub,
    'routeDistance': routeDistance,
    'routeStops': routeStops.map((JournalRouteStop e) => e.toJson()).toList(),
    'mapTowns': mapTowns.map((JournalMapTown e) => e.toJson()).toList(),
    'mapTerrain': mapTerrain.wire,
    'highlightsTitle': highlightsTitle,
    'highlights': highlights,
    'schedule': schedule.map((JournalScheduleItem e) => e.toJson()).toList(),
    'editorialHeading': editorialHeading,
    'editorialProse': editorialProse,
    'minimalCaption': minimalCaption,
    'stickyQuote': stickyQuote,
    'tornNote': tornNote,
    'ticketTitle': ticketTitle,
    'ticketNo': ticketNo,
    'photos': photos.map((JournalTripPhoto e) => e.toJson()).toList(),
    if (roam != null) 'roam': roam!.toJson(),
  };
}

// ---------------------------------------------------------------------------
// 版式蓝图（wandernote data/trips.ts 的 LAYOUT_TEMPLATES）
// ---------------------------------------------------------------------------

/// 一个版式模板的元信息（选择器展示与反相似洗牌共用）。
class JournalTemplateBlueprint {
  const JournalTemplateBlueprint({
    required this.id,
    required this.genre,
    required this.label,
    required this.desc,
    required this.photoCount,
    required this.hasMap,
    required this.defaultPaper,
    required this.defaultFont,
    required this.accentSwatch,
    required this.paperSwatch,
    required this.wireframe,
  });

  final JournalTemplateId id;
  final JournalTemplateGenre genre;
  final String label;
  final String desc;
  final int photoCount;
  final bool hasMap;
  final JournalPaperStyle defaultPaper;
  final JournalFontStyle defaultFont;
  final String accentSwatch;
  final String paperSwatch;
  final JournalTemplateWireframe wireframe;

  @override
  bool operator ==(Object other) =>
      other is JournalTemplateBlueprint && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// 9 个版式蓝图（顺序与源一致；`postcard-cutout` 只是展示别名，不设蓝图）。
const List<JournalTemplateBlueprint> kJournalLayoutTemplates =
    <JournalTemplateBlueprint>[
      JournalTemplateBlueprint(
        id: JournalTemplateId.routeGuide,
        genre: JournalTemplateGenre.mapGuide,
        label: 'journalTplRouteGuide',
        desc: 'journalTplRouteGuideDesc',
        photoCount: 2,
        hasMap: true,
        defaultPaper: JournalPaperStyle.mintDots,
        defaultFont: JournalFontStyle.handwriting,
        accentSwatch: '#C83E37',
        paperSwatch: '#F1F6F2',
        wireframe: JournalTemplateWireframe.mapHero,
      ),
      JournalTemplateBlueprint(
        id: JournalTemplateId.fieldAtlas,
        genre: JournalTemplateGenre.mapGuide,
        label: 'journalTplFieldAtlas',
        desc: 'journalTplFieldAtlasDesc',
        photoCount: 1,
        hasMap: true,
        defaultPaper: JournalPaperStyle.sageMatte,
        defaultFont: JournalFontStyle.literary,
        accentSwatch: '#395A4F',
        paperSwatch: '#E6ECE7',
        wireframe: JournalTemplateWireframe.atlasSplit,
      ),
      JournalTemplateBlueprint(
        id: JournalTemplateId.editorialSpread,
        genre: JournalTemplateGenre.editorial,
        label: 'journalTplEditorial',
        desc: 'journalTplEditorialDesc',
        photoCount: 1,
        hasMap: false,
        defaultPaper: JournalPaperStyle.newsprint,
        defaultFont: JournalFontStyle.literary,
        accentSwatch: '#1F2924',
        paperSwatch: '#F6F3EC',
        wireframe: JournalTemplateWireframe.magazine,
      ),
      JournalTemplateBlueprint(
        id: JournalTemplateId.minimalGallery,
        genre: JournalTemplateGenre.editorial,
        label: 'journalTplGallery',
        desc: 'journalTplGalleryDesc',
        photoCount: 3,
        hasMap: false,
        defaultPaper: JournalPaperStyle.linenGrid,
        defaultFont: JournalFontStyle.retro,
        accentSwatch: '#3C403D',
        paperSwatch: '#FCFBF8',
        wireframe: JournalTemplateWireframe.triptych,
      ),
      JournalTemplateBlueprint(
        id: JournalTemplateId.filmDarkroom,
        genre: JournalTemplateGenre.film,
        label: 'journalTplFilm',
        desc: 'journalTplFilmDesc',
        photoCount: 3,
        hasMap: false,
        defaultPaper: JournalPaperStyle.darkFilm,
        defaultFont: JournalFontStyle.retro,
        accentSwatch: '#E4C07A',
        paperSwatch: '#212423',
        wireframe: JournalTemplateWireframe.film,
      ),
      JournalTemplateBlueprint(
        id: JournalTemplateId.vintagePostcard,
        genre: JournalTemplateGenre.film,
        label: 'journalTplPostcard',
        desc: 'journalTplPostcardDesc',
        photoCount: 2,
        hasMap: false,
        defaultPaper: JournalPaperStyle.kraftDots,
        defaultFont: JournalFontStyle.literary,
        accentSwatch: '#9E3A33',
        paperSwatch: '#EFE5D4',
        wireframe: JournalTemplateWireframe.postcard,
      ),
      JournalTemplateBlueprint(
        id: JournalTemplateId.polaroidMosaic,
        genre: JournalTemplateGenre.scrapbook,
        label: 'journalTplPolaroid',
        desc: 'journalTplPolaroidDesc',
        photoCount: 3,
        hasMap: false,
        defaultPaper: JournalPaperStyle.creamDots,
        defaultFont: JournalFontStyle.handwriting,
        accentSwatch: '#D97724',
        paperSwatch: '#FAF6EE',
        wireframe: JournalTemplateWireframe.mosaic,
      ),
      JournalTemplateBlueprint(
        id: JournalTemplateId.quadScrapbook,
        genre: JournalTemplateGenre.scrapbook,
        label: 'journalTplQuad',
        desc: 'journalTplQuadDesc',
        photoCount: 4,
        hasMap: false,
        defaultPaper: JournalPaperStyle.creamDots,
        defaultFont: JournalFontStyle.playful,
        accentSwatch: '#C83E37',
        paperSwatch: '#FAF6EE',
        wireframe: JournalTemplateWireframe.quad,
      ),
      JournalTemplateBlueprint(
        id: JournalTemplateId.timelineNotes,
        genre: JournalTemplateGenre.scrapbook,
        label: 'journalTplTimeline',
        desc: 'journalTplTimelineDesc',
        photoCount: 2,
        hasMap: false,
        defaultPaper: JournalPaperStyle.mintDots,
        defaultFont: JournalFontStyle.playful,
        accentSwatch: '#395A4F',
        paperSwatch: '#F1F6F2',
        wireframe: JournalTemplateWireframe.timeline,
      ),
    ];

/// 「多元混排」快速组合预设（T4 工具坞选择器用）。
class JournalDiverseMixPreset {
  const JournalDiverseMixPreset({
    required this.id,
    required this.label,
    required this.desc,
    required this.photoCount,
    required this.textCount,
    required this.includeMap,
    required this.includeTicket,
  });

  final String id;
  final String label;
  final String desc;
  final int photoCount;
  final int textCount;
  final bool includeMap;
  final bool includeTicket;
}

/// 4 个多元混排预设（顺序与源一致）。
const List<JournalDiverseMixPreset> kJournalDiverseMixPresets =
    <JournalDiverseMixPreset>[
      JournalDiverseMixPreset(
        id: 'mix-1p-3t',
        label: 'journalMix1p',
        desc: 'journalMix1pDesc',
        photoCount: 1,
        textCount: 3,
        includeMap: false,
        includeTicket: false,
      ),
      JournalDiverseMixPreset(
        id: 'mix-2p-map',
        label: 'journalMix2p',
        desc: 'journalMix2pDesc',
        photoCount: 2,
        textCount: 2,
        includeMap: true,
        includeTicket: false,
      ),
      JournalDiverseMixPreset(
        id: 'mix-3p-2t',
        label: 'journalMix3p',
        desc: 'journalMix3pDesc',
        photoCount: 3,
        textCount: 2,
        includeMap: false,
        includeTicket: true,
      ),
      JournalDiverseMixPreset(
        id: 'mix-4p-1t',
        label: 'journalMix4p',
        desc: 'journalMix4pDesc',
        photoCount: 4,
        textCount: 1,
        includeMap: false,
        includeTicket: true,
      ),
    ];

// ---------------------------------------------------------------------------
// 画布元素（wandernote types/journal.ts 的 JournalElement）
// ---------------------------------------------------------------------------

/// 手账元素的公共几何字段（420×700 逻辑画布 px）。
sealed class JournalElement {
  const JournalElement({
    required this.id,
    required this.x,
    required this.y,
    required this.width,
    required this.rotation,
    required this.zIndex,
  });

  factory JournalElement.fromJson(Map<String, dynamic> json) {
    final String type = jsonString(json['type'], 'element.type');
    final double x = jsonDouble(json['x'], 'element.x');
    final double y = jsonDouble(json['y'], 'element.y');
    final double width = jsonDouble(json['width'], 'element.width');
    final double rotation = jsonDouble(json['rotation'], 'element.rotation');
    final int zIndex = jsonInt(json['zIndex'], 'element.zIndex');
    final String id = jsonString(json['id'], 'element.id');
    switch (type) {
      case 'header':
        return JournalHeaderElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          dayNumber: jsonString(json['dayNumber'], 'header.dayNumber'),
          title: jsonString(json['title'], 'header.title'),
          subtitle: jsonString(json['subtitle'], 'header.subtitle'),
          variant: _journalWireOrNull(
            JournalHeaderVariant.values,
            json['variant'],
          ),
          kicker: jsonStringOrNull(json['kicker'], 'header.kicker'),
        );
      case 'map':
        return JournalMapElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          tripId: jsonString(json['tripId'], 'map.tripId'),
          height: jsonDouble(json['height'], 'map.height'),
        );
      case 'photo':
        return JournalPhotoElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          src: jsonString(json['src'], 'photo.src'),
          alt: jsonString(json['alt'], 'photo.alt'),
          caption: jsonString(json['caption'], 'photo.caption'),
          frameStyle: JournalPhotoFrameStyle.fromWire(
            jsonString(json['frameStyle'], 'photo.frameStyle'),
          ),
          tapeStyle: JournalTapeStyle.fromWire(
            jsonString(json['tapeStyle'], 'photo.tapeStyle'),
          ),
          height: jsonDouble(json['height'], 'photo.height'),
          filmCode: jsonStringOrNull(json['filmCode'], 'photo.filmCode'),
        );
      case 'highlights':
        return JournalHighlightsElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          heading: jsonString(json['heading'], 'highlights.heading'),
          items: jsonList(json['items'], 'highlights.items')
              .map((Object? e) => jsonString(e, 'highlights.items[]'))
              .toList(growable: false),
          bulletStyle: _journalWireOrNull(
            JournalBulletStyle.values,
            json['bulletStyle'],
          ),
        );
      case 'schedule':
        return JournalScheduleElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          dayLabel: jsonString(json['dayLabel'], 'schedule.dayLabel'),
          items: jsonList(json['items'], 'schedule.items')
              .map(
                (Object? e) => JournalScheduleItem.fromJson(
                  jsonMap(e, 'schedule.items[]'),
                ),
              )
              .toList(growable: false),
        );
      case 'editorial-prose':
        return JournalEditorialProseElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          kicker: jsonStringOrNull(json['kicker'], 'prose.kicker'),
          heading: jsonString(json['heading'], 'prose.heading'),
          body: jsonString(json['body'], 'prose.body'),
          pullQuote: jsonStringOrNull(json['pullQuote'], 'prose.pullQuote'),
        );
      case 'minimal-caption':
        return JournalMinimalCaptionElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          text: jsonString(json['text'], 'caption.text'),
          meta: jsonStringOrNull(json['meta'], 'caption.meta'),
          showRule: json['showRule'] == null
              ? null
              : jsonBool(json['showRule'], 'caption.showRule'),
          align: _journalWireOrNull(JournalCaptionAlign.values, json['align']),
        );
      case 'sticky-note':
        return JournalStickyNoteElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          text: jsonString(json['text'], 'sticky.text'),
          tone: JournalStickyTone.fromWire(
            jsonString(json['tone'], 'sticky.tone'),
          ),
          tapeStyle: JournalTapeStyle.fromWire(
            jsonString(json['tapeStyle'], 'sticky.tapeStyle'),
          ),
        );
      case 'torn-note':
        return JournalTornNoteElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          text: jsonString(json['text'], 'torn.text'),
        );
      case 'ticket':
        return JournalTicketElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          title: jsonString(json['title'], 'ticket.title'),
          serial: jsonString(json['serial'], 'ticket.serial'),
        );
      case 'stamp':
        return JournalStampElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          mainText: jsonString(json['mainText'], 'stamp.mainText'),
          subText: jsonString(json['subText'], 'stamp.subText'),
          color: jsonString(json['color'], 'stamp.color'),
        );
      case 'doodle':
        return JournalDoodleElement(
          id: id,
          x: x,
          y: y,
          width: width,
          rotation: rotation,
          zIndex: zIndex,
          kind: JournalDoodleKind.fromWire(
            jsonString(json['kind'], 'doodle.kind'),
          ),
          color: jsonString(json['color'], 'doodle.color'),
        );
      default:
        throw FormatException(
          'element.type 未定义取值: $type', // i18n-ignore: 内部异常消息
        );
    }
  }

  String get type;
  Map<String, dynamic> toJson();

  Map<String, dynamic> _geometryJson() => <String, dynamic>{
    'id': id,
    'x': x,
    'y': y,
    'width': width,
    'rotation': rotation,
    'zIndex': zIndex,
  };

  final String id;
  final double x;
  final double y;
  final double width;
  final double rotation;
  final int zIndex;

  /// 几何更新通过完整 JSON 重建具体子类，避免 12 个子类重复 copyWith。
  JournalElement copyWithGeometry({
    double? x,
    double? y,
    double? width,
    double? rotation,
    int? zIndex,
  }) {
    final Map<String, dynamic> json = toJson();
    if (x != null) json['x'] = x;
    if (y != null) json['y'] = y;
    if (width != null) json['width'] = width;
    if (rotation != null) json['rotation'] = rotation;
    if (zIndex != null) json['zIndex'] = zIndex;
    return JournalElement.fromJson(json);
  }

  JournalElement copyWithPosition({required double x, required double y}) =>
      copyWithGeometry(x: x, y: y);

  JournalElement copyWithZIndex(int value) => copyWithGeometry(zIndex: value);

  JournalElement copyWithRotation(double value) =>
      copyWithGeometry(rotation: value);

  @override
  bool operator ==(Object other) =>
      other is JournalElement &&
      other.type == type &&
      deepJsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => deepHash(<Object?>[toJson()]);
}

T? _journalWireOrNull<T extends Enum>(List<T> values, Object? wire) {
  if (wire == null) return null;
  for (final T value in values) {
    final String candidate = switch (value) {
      final WireEnum e => e.wire,
      _ => value.name,
    };
    if (candidate == wire) return value;
  }
  throw FormatException('$T 未定义取值: $wire'); // i18n-ignore: 内部异常消息
}

/// 对 JSON 形态数据（Map/List/num/String/bool/null）做深度相等比较。
bool deepJsonEquals(Object? a, Object? b) {
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final Object? key in a.keys) {
      if (!b.containsKey(key) || !deepJsonEquals(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i += 1) {
      if (!deepJsonEquals(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

/// 标题徽章。
class JournalHeaderElement extends JournalElement {
  const JournalHeaderElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    required this.dayNumber,
    required this.title,
    required this.subtitle,
    this.variant,
    this.kicker,
  });

  final String dayNumber;
  final String title;
  final String subtitle;
  final JournalHeaderVariant? variant;
  final String? kicker;

  @override
  String get type => 'header';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    'dayNumber': dayNumber,
    'title': title,
    'subtitle': subtitle,
    if (variant != null) 'variant': variant!.wire,
    if (kicker != null) 'kicker': kicker,
  };
}

/// 手绘地图卡。
class JournalMapElement extends JournalElement {
  const JournalMapElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    required this.tripId,
    required this.height,
  });

  final String tripId;
  final double height;

  @override
  String get type => 'map';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    'tripId': tripId,
    'height': height,
  };
}

/// 照片。
class JournalPhotoElement extends JournalElement {
  const JournalPhotoElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    required this.src,
    required this.alt,
    required this.caption,
    required this.frameStyle,
    required this.tapeStyle,
    required this.height,
    this.filmCode,
  });

  final String src;
  final String alt;
  final String caption;
  final JournalPhotoFrameStyle frameStyle;
  final JournalTapeStyle tapeStyle;
  final double height;
  final String? filmCode;

  @override
  String get type => 'photo';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    'src': src,
    'alt': alt,
    'caption': caption,
    'frameStyle': frameStyle.wire,
    'tapeStyle': tapeStyle.wire,
    'height': height,
    if (filmCode != null) 'filmCode': filmCode,
  };
}

/// 看点列表。
class JournalHighlightsElement extends JournalElement {
  const JournalHighlightsElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    required this.heading,
    required this.items,
    this.bulletStyle,
  });

  final String heading;
  final List<String> items;
  final JournalBulletStyle? bulletStyle;

  @override
  String get type => 'highlights';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    'heading': heading,
    'items': items,
    if (bulletStyle != null) 'bulletStyle': bulletStyle!.wire,
  };
}

/// 日程块。
class JournalScheduleElement extends JournalElement {
  const JournalScheduleElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    required this.dayLabel,
    required this.items,
  });

  final String dayLabel;
  final List<JournalScheduleItem> items;

  @override
  String get type => 'schedule';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    'dayLabel': dayLabel,
    'items': items.map((JournalScheduleItem e) => e.toJson()).toList(),
  };
}

/// 杂志长随笔。
class JournalEditorialProseElement extends JournalElement {
  const JournalEditorialProseElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    this.kicker,
    required this.heading,
    required this.body,
    this.pullQuote,
  });

  final String? kicker;
  final String heading;
  final String body;
  final String? pullQuote;

  @override
  String get type => 'editorial-prose';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    if (kicker != null) 'kicker': kicker,
    'heading': heading,
    'body': body,
    if (pullQuote != null) 'pullQuote': pullQuote,
  };
}

/// 极简短句。
class JournalMinimalCaptionElement extends JournalElement {
  const JournalMinimalCaptionElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    required this.text,
    this.meta,
    this.showRule,
    this.align,
  });

  final String text;
  final String? meta;
  final bool? showRule;
  final JournalCaptionAlign? align;

  @override
  String get type => 'minimal-caption';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    'text': text,
    if (meta != null) 'meta': meta,
    if (showRule != null) 'showRule': showRule,
    if (align != null) 'align': align!.wire,
  };
}

/// 便签。
class JournalStickyNoteElement extends JournalElement {
  const JournalStickyNoteElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    required this.text,
    required this.tone,
    required this.tapeStyle,
  });

  final String text;
  final JournalStickyTone tone;
  final JournalTapeStyle tapeStyle;

  @override
  String get type => 'sticky-note';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    'text': text,
    'tone': tone.wire,
    'tapeStyle': tapeStyle.wire,
  };
}

/// 撕纸短句。
class JournalTornNoteElement extends JournalElement {
  const JournalTornNoteElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    required this.text,
  });

  final String text;

  @override
  String get type => 'torn-note';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    'text': text,
  };
}

/// 复古票根。
class JournalTicketElement extends JournalElement {
  const JournalTicketElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    required this.title,
    required this.serial,
  });

  final String title;
  final String serial;

  @override
  String get type => 'ticket';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    'title': title,
    'serial': serial,
  };
}

/// 旅行邮戳圆章。
class JournalStampElement extends JournalElement {
  const JournalStampElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    required this.mainText,
    required this.subText,
    required this.color,
  });

  final String mainText;
  final String subText;
  final String color;

  @override
  String get type => 'stamp';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    'mainText': mainText,
    'subText': subText,
    'color': color,
  };
}

/// 涂鸦/贴纸。
class JournalDoodleElement extends JournalElement {
  const JournalDoodleElement({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.rotation,
    required super.zIndex,
    required this.kind,
    required this.color,
  });

  final JournalDoodleKind kind;
  final String color;

  @override
  String get type => 'doodle';

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ..._geometryJson(),
    'type': type,
    'kind': kind.wire,
    'color': color,
  };
}

// ---------------------------------------------------------------------------
// 笔迹与已保存页
// ---------------------------------------------------------------------------

/// 涂鸦笔迹采样点。
class JournalBrushPoint {
  const JournalBrushPoint({required this.x, required this.y});

  factory JournalBrushPoint.fromJson(Map<String, dynamic> json) =>
      JournalBrushPoint(
        x: jsonDouble(json['x'], 'brushPoint.x'),
        y: jsonDouble(json['y'], 'brushPoint.y'),
      );

  final double x;
  final double y;

  Map<String, dynamic> toJson() => <String, dynamic>{'x': x, 'y': y};

  @override
  bool operator ==(Object other) =>
      other is JournalBrushPoint && other.x == x && other.y == y;

  @override
  int get hashCode => deepHash(<Object?>[x, y]);
}

/// 一条涂鸦笔迹。
class JournalBrushStroke {
  const JournalBrushStroke({
    required this.id,
    required this.points,
    required this.color,
    required this.width,
    required this.mode,
  });

  factory JournalBrushStroke.fromJson(
    Map<String, dynamic> json,
  ) => JournalBrushStroke(
    id: jsonString(json['id'], 'brushStroke.id'),
    points: jsonList(json['points'], 'brushStroke.points')
        .map(
          (Object? e) =>
              JournalBrushPoint.fromJson(jsonMap(e, 'brushStroke.points[]')),
        )
        .toList(growable: false),
    color: jsonString(json['color'], 'brushStroke.color'),
    width: jsonDouble(json['width'], 'brushStroke.width'),
    mode: JournalBrushMode.fromWire(
      jsonString(json['mode'], 'brushStroke.mode'),
    ),
  );

  final String id;
  final List<JournalBrushPoint> points;
  final String color;
  final double width;
  final JournalBrushMode mode;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'points': points.map((JournalBrushPoint e) => e.toJson()).toList(),
    'color': color,
    'width': width,
    'mode': mode.wire,
  };

  @override
  bool operator ==(Object other) =>
      other is JournalBrushStroke &&
      other.id == id &&
      deepListEquals<JournalBrushPoint>(other.points, points) &&
      other.color == color &&
      other.width == width &&
      other.mode == mode;

  @override
  int get hashCode => deepHash(<Object?>[id, points, color, width, mode]);
}

/// 画笔模式。
enum JournalBrushMode implements WireEnum {
  highlighter('highlighter'),
  pen('pen');

  const JournalBrushMode(this.wire);

  @override
  final String wire;

  static JournalBrushMode fromWire(String value) =>
      _journalByWire(values, value, 'JournalBrushMode');
}

/// 创作台可完整恢复的编辑器快照。
///
/// [trip] 是生成时的完整路线资料，而不是 routeId 引用：目录翻译、叙事更新
/// 或后续会话变化都不能静默改写一张已经保存的手账。
class JournalEditorSnapshot {
  const JournalEditorSnapshot({
    required this.trip,
    required this.templateId,
    required this.styleVariant,
    required this.paperStyle,
    required this.fontStyle,
    required this.elements,
    required this.strokes,
  });

  factory JournalEditorSnapshot.fromJson(Map<String, dynamic> json) =>
      JournalEditorSnapshot(
        trip: TripData.fromJson(jsonMap(json['trip'], 'editor.trip')),
        templateId: JournalTemplateId.fromWire(
          jsonString(json['templateId'], 'editor.templateId'),
        ),
        styleVariant: jsonInt(json['styleVariant'], 'editor.styleVariant'),
        paperStyle: JournalPaperStyle.fromWire(
          jsonString(json['paperStyle'], 'editor.paperStyle'),
        ),
        fontStyle: JournalFontStyle.fromWire(
          jsonString(json['fontStyle'], 'editor.fontStyle'),
        ),
        elements: journalElementsFromJson(
          jsonList(json['elements'], 'editor.elements'),
        ),
        strokes: journalStrokesFromJson(
          jsonList(json['strokes'], 'editor.strokes'),
        ),
      );

  final TripData trip;
  final JournalTemplateId templateId;
  final int styleVariant;
  final JournalPaperStyle paperStyle;
  final JournalFontStyle fontStyle;
  final List<JournalElement> elements;
  final List<JournalBrushStroke> strokes;

  String get tripId => trip.id;
  String get tripTitle => trip.title;
  String get location => trip.location;
  String get dateLabel => trip.dateLabel;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'trip': trip.toJson(),
    'templateId': templateId.wire,
    'styleVariant': styleVariant,
    'paperStyle': paperStyle.wire,
    'fontStyle': fontStyle.wire,
    'elements': elements.map((JournalElement e) => e.toJson()).toList(),
    'strokes': strokes.map((JournalBrushStroke e) => e.toJson()).toList(),
  };

  JournalEditorSnapshot copyWith({
    TripData? trip,
    JournalTemplateId? templateId,
    int? styleVariant,
    JournalPaperStyle? paperStyle,
    JournalFontStyle? fontStyle,
    List<JournalElement>? elements,
    List<JournalBrushStroke>? strokes,
  }) => JournalEditorSnapshot(
    trip: trip ?? this.trip,
    templateId: templateId ?? this.templateId,
    styleVariant: styleVariant ?? this.styleVariant,
    paperStyle: paperStyle ?? this.paperStyle,
    fontStyle: fontStyle ?? this.fontStyle,
    elements: elements ?? this.elements,
    strokes: strokes ?? this.strokes,
  );

  @override
  bool operator ==(Object other) =>
      other is JournalEditorSnapshot &&
      other.trip == trip &&
      other.templateId == templateId &&
      other.styleVariant == styleVariant &&
      other.paperStyle == paperStyle &&
      other.fontStyle == fontStyle &&
      deepListEquals<JournalElement>(other.elements, elements) &&
      deepListEquals<JournalBrushStroke>(other.strokes, strokes);

  @override
  int get hashCode => deepHash(<Object?>[
    trip,
    templateId,
    styleVariant,
    paperStyle,
    fontStyle,
    elements,
    strokes,
  ]);
}

/// 已保存的手账页（对应 drift `journal_pages` 表与源 `SavedJournalPage`）。
class SavedJournalPage {
  const SavedJournalPage({
    required this.id,
    required this.trip,
    required this.templateId,
    required this.styleVariant,
    required this.paperStyle,
    required this.fontStyle,
    required this.elements,
    required this.strokes,
    required this.savedAt,
    required this.updatedAt,
  });

  factory SavedJournalPage.fromJson(Map<String, dynamic> json) {
    final JournalEditorSnapshot editor = JournalEditorSnapshot.fromJson(json);
    return SavedJournalPage(
      id: jsonString(json['id'], 'savedPage.id'),
      trip: editor.trip,
      templateId: editor.templateId,
      styleVariant: editor.styleVariant,
      paperStyle: editor.paperStyle,
      fontStyle: editor.fontStyle,
      elements: editor.elements,
      strokes: editor.strokes,
      savedAt: jsonString(json['savedAt'], 'savedPage.savedAt'),
      updatedAt: jsonString(json['updatedAt'], 'savedPage.updatedAt'),
    );
  }

  final String id;
  final TripData trip;
  final JournalTemplateId templateId;
  final int styleVariant;
  final JournalPaperStyle paperStyle;
  final JournalFontStyle fontStyle;
  final List<JournalElement> elements;
  final List<JournalBrushStroke> strokes;

  /// UTC ISO8601 字符串；展示时由 UI 转本地时区。
  final String savedAt;
  final String updatedAt;

  String get tripId => trip.id;
  String get tripTitle => trip.title;
  String get location => trip.location;
  String get dateLabel => trip.dateLabel;

  JournalEditorSnapshot get editor => JournalEditorSnapshot(
    trip: trip,
    templateId: templateId,
    styleVariant: styleVariant,
    paperStyle: paperStyle,
    fontStyle: fontStyle,
    elements: elements,
    strokes: strokes,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    ...editor.toJson(),
    'savedAt': savedAt,
    'updatedAt': updatedAt,
  };

  SavedJournalPage copyWith({
    String? id,
    TripData? trip,
    JournalTemplateId? templateId,
    int? styleVariant,
    JournalPaperStyle? paperStyle,
    JournalFontStyle? fontStyle,
    List<JournalElement>? elements,
    List<JournalBrushStroke>? strokes,
    String? savedAt,
    String? updatedAt,
  }) => SavedJournalPage(
    id: id ?? this.id,
    trip: trip ?? this.trip,
    templateId: templateId ?? this.templateId,
    styleVariant: styleVariant ?? this.styleVariant,
    paperStyle: paperStyle ?? this.paperStyle,
    fontStyle: fontStyle ?? this.fontStyle,
    elements: elements ?? this.elements,
    strokes: strokes ?? this.strokes,
    savedAt: savedAt ?? this.savedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is SavedJournalPage &&
      other.id == id &&
      other.editor == editor &&
      other.savedAt == savedAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => deepHash(<Object?>[id, editor, savedAt, updatedAt]);
}

/// 跨启动恢复的单行草稿。
class JournalDraft {
  const JournalDraft({
    required this.editor,
    required this.editingPageId,
    required this.isDirty,
    required this.updatedAt,
  });

  final JournalEditorSnapshot editor;
  final String? editingPageId;
  final bool isDirty;
  final DateTime updatedAt;

  JournalDraft copyWith({
    JournalEditorSnapshot? editor,
    String? editingPageId,
    bool clearEditingPageId = false,
    bool? isDirty,
    DateTime? updatedAt,
  }) => JournalDraft(
    editor: editor ?? this.editor,
    editingPageId: clearEditingPageId
        ? null
        : (editingPageId ?? this.editingPageId),
    isDirty: isDirty ?? this.isDirty,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

/// 创作行为累计值。只增不减，删除保存页不会回退。
class JournalCreativeStats {
  const JournalCreativeStats({
    this.remixCount = 0,
    this.usedTemplates = const <JournalTemplateId>[],
    this.strokeCountTotal = 0,
    this.stickerAddCount = 0,
    this.frameChangeCount = 0,
    this.exportCount = 0,
  });

  final int remixCount;
  final List<JournalTemplateId> usedTemplates;
  final int strokeCountTotal;
  final int stickerAddCount;
  final int frameChangeCount;
  final int exportCount;

  JournalCreativeStats copyWith({
    int? remixCount,
    List<JournalTemplateId>? usedTemplates,
    int? strokeCountTotal,
    int? stickerAddCount,
    int? frameChangeCount,
    int? exportCount,
  }) => JournalCreativeStats(
    remixCount: remixCount ?? this.remixCount,
    usedTemplates: usedTemplates ?? this.usedTemplates,
    strokeCountTotal: strokeCountTotal ?? this.strokeCountTotal,
    stickerAddCount: stickerAddCount ?? this.stickerAddCount,
    frameChangeCount: frameChangeCount ?? this.frameChangeCount,
    exportCount: exportCount ?? this.exportCount,
  );
}

/// 列表读取结果：损坏行被隔离，不让一页毁掉整本书。
class JournalPageBatch {
  const JournalPageBatch({
    required this.pages,
    this.corruptedPageIds = const <String>[],
  });

  final List<SavedJournalPage> pages;
  final List<String> corruptedPageIds;
}

/// 按字段深度比较两个画布元素（几何与内容全字段）。
bool journalElementsShallowEqual(JournalElement a, JournalElement b) => a == b;

/// 元素列表的 JSON 往返（drop-in 供 repository 序列化 elementsJson 列）。
List<Map<String, dynamic>> journalElementsToJson(
  List<JournalElement> elements,
) => elements.map((JournalElement e) => e.toJson()).toList();

/// 元素列表的 JSON 反序列化。
List<JournalElement> journalElementsFromJson(List<Object?> raw) => raw
    .map((Object? e) => JournalElement.fromJson(jsonMap(e, 'elements[]')))
    .toList();

/// 笔迹列表的 JSON 往返。
List<Map<String, dynamic>> journalStrokesToJson(
  List<JournalBrushStroke> strokes,
) => strokes.map((JournalBrushStroke e) => e.toJson()).toList();

/// 笔迹列表的 JSON 反序列化。
List<JournalBrushStroke> journalStrokesFromJson(List<Object?> raw) => raw
    .map((Object? e) => JournalBrushStroke.fromJson(jsonMap(e, 'strokes[]')))
    .toList();
