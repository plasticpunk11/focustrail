import '../models/journal_models.dart';
import '../models/milestone.dart';
import '../models/narrative.dart';
import '../models/route.dart';
import '../models/terrain_profile.dart';
import 'journal_generation_copy.dart';

/// TripData = f(Route, 叙事段, 会话历史) 的纯函数工厂（执行计划 §5）。
///
/// 原则：对任意路线可工作（路线 36→N 扩充不改代码）；文案走「模板 + 参数」，
/// 叙事段缺失时用路线结构字段兜底，不阻断。

/// 该路线的用户会话历史摘要（工厂输入，与存储层解耦）。
class JournalTripHistory {
  const JournalTripHistory({
    required this.sessionCount,
    this.lastSessionEndedAt,
  });

  /// 该路线已完成的专注会话次数。
  final int sessionCount;

  /// 最近一次会话结束时间（无会话为 null → 待出发）。
  final DateTime? lastSessionEndedAt;
}

/// 从路线派生手账 TripData。
TripData buildJournalTripData(
  Route route, {
  List<NarrativeSegment> segments = const <NarrativeSegment>[],
  JournalTripHistory history = const JournalTripHistory(sessionCount: 0),
  required JournalGenerationCopy copy,
}) {
  final double totalKm = route.distanceKm;
  final NarrativeSegment s0 = segments.isNotEmpty
      ? segments.first
      : _kEmptySegment;
  final NarrativeSegment s1 = segments.length > 1 ? segments[1] : s0;
  final NarrativeSegment s2 = segments.length > 2 ? segments[2] : s0;

  return TripData(
    id: route.id,
    title: route.name,
    location: route.region,
    regionTag: route.mountainRange,
    coordinates: _formatCoordinates(route),
    weatherNote: s0.weatherPool.isNotEmpty
        ? s0.weatherPool.first
        : route.bestSeason,
    dayNumber: _dayNumber(history),
    dateLabel: _dateLabel(history, copy),
    stampMain: _stampMain(route),
    stampSub: _stampSub(route),
    routeDistance: _routeDistance(route, copy),
    routeStops: _routeStops(route, totalKm),
    mapTowns: _mapTowns(route, totalKm),
    mapTerrain: _mapTerrain(route),
    highlightsTitle: copy.highlightsTitle,
    highlights: _highlights(route, totalKm, copy),
    schedule: _schedule(route),
    editorialHeading: s0.journalTitles.isNotEmpty
        ? s0.journalTitles.first
        : route.name,
    editorialProse: _editorialProse(route, s0, s1),
    minimalCaption: s0.photoCaptions.isNotEmpty
        ? s0.photoCaptions.first
        : (s0.reflectionHooks.isNotEmpty
              ? s0.reflectionHooks.first
              : _fallbackCaption(route, copy)),
    stickyQuote: s0.reflectionHooks.isNotEmpty
        ? s0.reflectionHooks.first
        : _fallbackQuote(route, copy),
    tornNote: s0.weatherPool.isNotEmpty
        ? copy.weatherSlowNote(s0.weatherPool.first)
        : copy.slowNote,
    ticketTitle: '${route.mountainRange} · ${copy.hike}',
    ticketNo: _ticketNo(route),
    photos: _photos(route, s0, s1, s2),
  );
}

const NarrativeSegment _kEmptySegment = NarrativeSegment(
  placeLabel: '',
  weatherPool: <String>[],
  journalTitles: <String>[],
  sensoryDetails: <String>[],
  reflectionHooks: <String>[],
  photoUrl: '',
  photoCaptions: <String>[],
);

String _dayNumber(JournalTripHistory history) {
  final int count = history.sessionCount < 1 ? 1 : history.sessionCount;
  return '$count';
}

String _dateLabel(JournalTripHistory history, JournalGenerationCopy copy) {
  final DateTime? endedAt = history.lastSessionEndedAt;
  if (endedAt == null) return copy.pendingDate;
  final String mm = endedAt.month.toString().padLeft(2, '0');
  final String dd = endedAt.day.toString().padLeft(2, '0');
  return '${endedAt.year}.$mm.$dd';
}

String _stampMain(Route route) {
  // 英文名去空格拼大写后截 8 字符（'Tre Cime' → 'TRECIME'，同源 wandernote 单词章风格）。
  final String joined = route.englishName.toUpperCase().replaceAll(' ', '');
  return joined.length > 8 ? joined.substring(0, 8) : joined;
}

String _stampSub(Route route) {
  final String code = route.resolvedCountryCode;
  return code.isEmpty ? 'TRAIL' : code.toUpperCase();
}

String _routeDistance(Route route, JournalGenerationCopy copy) {
  final double km = route.distanceKm;
  final String kmText = _kmText(km);
  return copy.routeDistance(kmText, route.elevationGainM);
}

/// 里程碑 → 手账地图途经点：x 按里程比例铺开（留 8% 边距），y 锯齿交错。
List<JournalRouteStop> _routeStops(Route route, double totalKm) {
  final List<String> sides = <String>['top', 'bottom', 'left', 'right'];
  final List<JournalRouteStop> stops = <JournalRouteStop>[];
  for (int i = 0; i < route.milestones.length; i++) {
    final Milestone m = route.milestones[i];
    stops.add(
      JournalRouteStop(
        num: i + 1,
        name: m.name,
        x: _stopX(m.km, totalKm),
        y: i.isEven ? 42 : 60,
        labelSide: sides[i % sides.length],
      ),
    );
  }
  return stops;
}

/// 里程碑 → 手账地图城镇点（前 4 个，纵向三档交错）。
List<JournalMapTown> _mapTowns(Route route, double totalKm) {
  final List<JournalMapTown> towns = <JournalMapTown>[];
  final int count = route.milestones.length < 4 ? route.milestones.length : 4;
  for (int i = 0; i < count; i++) {
    final Milestone m = route.milestones[i];
    towns.add(
      JournalMapTown(
        name: m.name,
        x: _stopX(m.km, totalKm),
        y: 18.0 + (i % 3) * 28,
      ),
    );
  }
  return towns;
}

double _stopX(double km, double totalKm) {
  if (totalKm <= 0) return 8;
  final double ratio = (km / totalKm).clamp(0.0, 1.0);
  return 8 + 84 * ratio;
}

/// 地形标签 → 手账地图三档地形。
TripMapTerrain _mapTerrain(Route route) {
  final List<TerrainTag> tags = route.terrain;
  const Set<TerrainTag> alpineLike = <TerrainTag>{
    TerrainTag.alpine,
    TerrainTag.peak,
    TerrainTag.snow,
    TerrainTag.pass,
    TerrainTag.scree,
  };
  const Set<TerrainTag> riverLike = <TerrainTag>{
    TerrainTag.creek,
    TerrainTag.meadow,
    TerrainTag.forest,
    TerrainTag.lowland,
    TerrainTag.village,
    TerrainTag.camp,
  };
  if (tags.any(alpineLike.contains)) return TripMapTerrain.alpine;
  if (tags.any(riverLike.contains)) return TripMapTerrain.riverHills;
  return TripMapTerrain.alpine;
}

List<String> _highlights(
  Route route,
  double totalKm,
  JournalGenerationCopy copy,
) {
  return <String>[
    copy.bestSeason(route.bestSeason),
    copy.totalDistance(_kmText(totalKm), route.elevationGainM),
    if (route.milestones.isNotEmpty)
      copy.viaMilestones(
        route.milestones
            .map((Milestone m) => m.name)
            .join(copy.milestoneSeparator),
      ),
  ];
}

List<JournalScheduleItem> _schedule(Route route) {
  return route.milestones
      .map(
        (Milestone m) => JournalScheduleItem(
          time:
              '${m.km == m.km.roundToDouble() ? m.km.round() : m.km.toStringAsFixed(1)} km',
          title: m.name,
          sub: m.note,
        ),
      )
      .toList();
}

String _editorialProse(Route route, NarrativeSegment s0, NarrativeSegment s1) {
  final List<String> sentences = <String>[];
  if (s0.sensoryDetails.isNotEmpty) sentences.add(s0.sensoryDetails.first);
  if (s1.sensoryDetails.isNotEmpty && s1 != s0) {
    sentences.add(s1.sensoryDetails.first);
  }
  if (sentences.length < 2) {
    // 叙事段缺失：从路线简介拆句兜底。
    final List<String> introSentences = route.intro
        .split('。')
        .where((String s) => s.trim().isNotEmpty)
        .toList();
    for (final String s in introSentences) {
      if (sentences.length >= 2) break;
      sentences.add(s.endsWith('。') ? s : '$s。');
    }
  }
  return sentences.join();
}

String _ticketNo(Route route) {
  // 路线 id 稳定哈希 → 4 位序号（同源 wandernote 'No. 0223' 风格）。
  int h = 0;
  for (final int c in route.id.codeUnits) {
    h = (h * 31 + c) & 0x7FFFFFFF;
  }
  return 'No. ${(h % 10000).toString().padLeft(4, '0')}';
}

/// 照片池：封面 + 叙事段实拍（按 src 去重，素材为项目内资产）。
List<JournalTripPhoto> _photos(
  Route route,
  NarrativeSegment s0,
  NarrativeSegment s1,
  NarrativeSegment s2,
) {
  final List<JournalTripPhoto> photos = <JournalTripPhoto>[
    JournalTripPhoto(
      id: '${route.id}-cover',
      src: route.coverImage,
      alt: route.name,
      caption: route.name,
      aspect: JournalPhotoAspect.square,
    ),
  ];
  final Set<String> usedSrc = <String>{route.coverImage};
  final List<NarrativeSegment> segs = <NarrativeSegment>[s0, s1, s2];
  final Set<NarrativeSegment> usedSegs = <NarrativeSegment>{};
  for (int i = 0; i < segs.length; i++) {
    final NarrativeSegment s = segs[i];
    if (s == _kEmptySegment || !usedSegs.add(s)) continue;
    if (s.photoCaptions.isEmpty || s.photoUrl.isEmpty) continue;
    if (!usedSrc.add(s.photoUrl)) continue;
    photos.add(
      JournalTripPhoto(
        id: '${route.id}-seg-$i',
        src: s.photoUrl,
        alt: s.placeLabel,
        caption: s.photoCaptions.first,
        aspect: JournalPhotoAspect.landscape,
      ),
    );
  }
  return photos;
}

/// 兜底图说：结构参数句（不与 intro 重复）。
String _fallbackCaption(Route route, JournalGenerationCopy copy) {
  return copy.difficultyCaption(
    route.difficulty,
    _kmText(route.distanceKm),
    route.elevationGainM,
  );
}

/// 兜底便签短句：结构参数句。
String _fallbackQuote(Route route, JournalGenerationCopy copy) {
  final String theme = route.themes.isNotEmpty ? route.themes.first : copy.hike;
  return copy.fallbackQuote(route.daysSuggested, theme);
}

String _kmText(double km) =>
    km == km.roundToDouble() ? km.round().toString() : km.toStringAsFixed(1);

String _formatCoordinates(Route route) {
  if (route.coordinates.isEmpty) return '';
  final double lat = route.coordinates.first.lat;
  final double lng = route.coordinates.first.lng;
  return '${_deg(lat)}${lat >= 0 ? 'N' : 'S'} · ${_deg(lng)}${lng >= 0 ? 'E' : 'W'}';
}

String _deg(double v) {
  final double abs = v.abs();
  final int d = abs.floor();
  final int m = ((abs - d) * 60).round();
  if (m >= 60) {
    final int dd = d + 1;
    return "$dd°0'";
  }
  return "$d°$m'";
}
