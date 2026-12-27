import '../models/journal_models.dart';
import '../models/roam_encounter.dart';
import '../models/roam_journal.dart';
import '../models/roam_place.dart';
import '../models/roam_session.dart';
import '../models/route.dart';
import 'roam_journal_composer.dart';
import 'roam_journal_copy.dart';

/// 把一次漫游会话映射为手账 `TripData`（复用现有版式引擎与画布）。
///
/// 与官方路线手账的区别：没有里程碑/爬升/终点叙事，改用路过列表与已走轨迹；
/// `TripData.roam` 保存重建快照，切语言时可由 `RoamJournalComposer` 重算。
TripData buildRoamJournalTripData({
  required RoamPlace place,
  required RoamSession session,
  required RoamJournalDraft draft,
  required RoamJournalCopy copy,
  String? placeName,
  String? placeRegion,
}) {
  final String resolvedPlaceName = placeName ?? place.name;
  final String resolvedPlaceRegion = placeRegion ?? place.region;
  final RoamJournalSnapshot snapshot = RoamJournalSnapshot.fromSession(
    session,
    place: place,
    placeName: resolvedPlaceName,
    placeRegion: resolvedPlaceRegion,
  );
  final double totalM = session.distanceM <= 0 ? 1 : session.distanceM;
  final String kmText = (session.distanceM / 1000).toStringAsFixed(1);
  final List<RoamEncounter> encounters = draft.encounters;
  const List<String> sides = <String>['top', 'bottom', 'left', 'right'];

  final List<JournalRouteStop> routeStops = <JournalRouteStop>[
    for (int i = 0; i < encounters.length; i += 1)
      JournalRouteStop(
        num: i + 1,
        name: encounters[i].name,
        x: _stopX(encounters[i].atM, totalM),
        y: i.isEven ? 42 : 60,
        labelSide: sides[i % sides.length],
      ),
  ];

  final int townCount = encounters.length < 4 ? encounters.length : 4;
  final List<JournalMapTown> mapTowns = <JournalMapTown>[
    for (int i = 0; i < townCount; i += 1)
      JournalMapTown(
        name: encounters[i].name,
        x: _stopX(encounters[i].atM, totalM),
        y: 18.0 + (i % 3) * 28,
      ),
  ];

  final List<JournalScheduleItem> schedule = <JournalScheduleItem>[
    for (final RoamEncounter encounter in encounters)
      JournalScheduleItem(
        time: '${(encounter.atM / 1000).toStringAsFixed(1)} km',
        title: encounter.name,
        sub: copy.categoryLabels[encounter.category] ?? encounter.category.wire,
      ),
  ];

  final List<String> highlights = <String>[
    copy.totalDistanceLabel(kmText, encounters.length),
    ...draft.encounterLines.take(2),
  ];

  return TripData(
    id: session.routeId,
    title: draft.title,
    location: resolvedPlaceRegion,
    regionTag: place.country,
    coordinates: _formatCoordinates(draft.routeCoordinates),
    weatherNote: copy.weatherDefault,
    dayNumber: '1',
    dateLabel: _dateLabel(session.endedAt),
    stampMain: _stampMain(place.englishName),
    stampSub: (place.countryCode ?? 'ROAM').toUpperCase(),
    routeDistance: copy.routeDistanceLabel(kmText),
    routeStops: routeStops,
    mapTowns: mapTowns,
    mapTerrain: TripMapTerrain.riverHills,
    highlightsTitle: copy.highlightsTitle,
    highlights: highlights,
    schedule: schedule,
    editorialHeading: draft.title,
    editorialProse: draft.fullText,
    minimalCaption: draft.encounterLines.isNotEmpty
        ? draft.encounterLines.first
        : draft.opening,
    stickyQuote: draft.closing,
    tornNote: copy.weatherDefault,
    ticketTitle: copy.ticketTitleTemplate.replaceAll(
      '{region}',
      resolvedPlaceRegion,
    ),
    ticketNo: _ticketNo(session.routeId),
    photos: <JournalTripPhoto>[
      JournalTripPhoto(
        id: '${session.routeId}-cover',
        src: place.coverAsset,
        alt: resolvedPlaceName,
        caption: draft.title,
        aspect: JournalPhotoAspect.square,
      ),
    ],
    roam: snapshot,
  );
}

double _stopX(double atM, double totalM) {
  if (totalM <= 0) return 8;
  final double ratio = (atM / totalM).clamp(0.0, 1.0);
  return 8 + 84 * ratio;
}

String _dateLabel(String endedAtIso) {
  final DateTime? endedAt = DateTime.tryParse(endedAtIso)?.toLocal();
  if (endedAt == null) return '';
  final String mm = endedAt.month.toString().padLeft(2, '0');
  final String dd = endedAt.day.toString().padLeft(2, '0');
  return '${endedAt.year}.$mm.$dd';
}

String _stampMain(String englishName) {
  final String joined = englishName.toUpperCase().replaceAll(' ', '');
  return joined.length > 8 ? joined.substring(0, 8) : joined;
}

String _ticketNo(String routeId) {
  int h = 0;
  for (final int c in routeId.codeUnits) {
    h = (h * 31 + c) & 0x7FFFFFFF;
  }
  return 'No. ${(h % 10000).toString().padLeft(4, '0')}';
}

String _formatCoordinates(List<LatLngPoint> coordinates) {
  if (coordinates.isEmpty) return '';
  final double lat = coordinates.first.lat;
  final double lng = coordinates.first.lng;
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
