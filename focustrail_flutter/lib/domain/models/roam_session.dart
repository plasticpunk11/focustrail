import 'equality.dart';
import 'json_utils.dart';
import 'roam_encounter.dart';
import 'route.dart';

const String kRoamAlgorithmVersion = 'roam-walk-v1';
const String kRoamGraphVersion = 'roam-graph-v1';

/// 运行期生成的漫游路线（由 `RoamWalkGenerator` 产出）。
class RoamRoute {
  const RoamRoute({
    required this.id,
    required this.placeId,
    required this.seed,
    required this.targetM,
    required this.coordinates,
    required this.distanceM,
    required this.edgeIds,
    required this.nodeIds,
    required this.encounters,
    this.graphVersion,
    this.algorithmVersion,
  });

  factory RoamRoute.fromJson(Map<String, dynamic> json) => RoamRoute(
    id: jsonString(json['id'], 'roamRoute.id'),
    placeId: jsonString(json['placeId'], 'roamRoute.placeId'),
    seed: jsonString(json['seed'], 'roamRoute.seed'),
    targetM: jsonDouble(json['targetM'], 'roamRoute.targetM'),
    coordinates: jsonList(json['coordinates'], 'roamRoute.coordinates')
        .map(
          (Object? e) =>
              LatLngPoint.fromJson(jsonMap(e, 'roamRoute.coordinates[]')),
        )
        .toList(growable: false),
    distanceM: jsonDouble(json['distanceM'], 'roamRoute.distanceM'),
    edgeIds: jsonList(json['edgeIds'], 'roamRoute.edgeIds')
        .map((Object? e) => jsonString(e, 'roamRoute.edgeIds[]'))
        .toList(growable: false),
    nodeIds: jsonList(json['nodeIds'], 'roamRoute.nodeIds')
        .map((Object? e) => jsonString(e, 'roamRoute.nodeIds[]'))
        .toList(growable: false),
    encounters:
        jsonListOrNull(json['encounters'], 'roamRoute.encounters')
            ?.map(
              (Object? e) => RoamEncounterSeed.fromJson(
                jsonMap(e, 'roamRoute.encounters[]'),
              ),
            )
            .toList(growable: false) ??
        const <RoamEncounterSeed>[],
    graphVersion: jsonStringOrNull(
      json['graphVersion'],
      'roamRoute.graphVersion',
    ),
    algorithmVersion: jsonStringOrNull(
      json['algorithmVersion'],
      'roamRoute.algorithmVersion',
    ),
  );

  final String id;
  final String placeId;
  final String seed;
  final double targetM;
  final List<LatLngPoint> coordinates;
  final double distanceM;
  final List<String> edgeIds;
  final List<String> nodeIds;
  final List<RoamEncounterSeed> encounters;
  final String? graphVersion;
  final String? algorithmVersion;

  RoamRoute copyWith({
    String? id,
    String? placeId,
    String? seed,
    double? targetM,
    List<LatLngPoint>? coordinates,
    double? distanceM,
    List<String>? edgeIds,
    List<String>? nodeIds,
    List<RoamEncounterSeed>? encounters,
    String? graphVersion,
    String? algorithmVersion,
  }) => RoamRoute(
    id: id ?? this.id,
    placeId: placeId ?? this.placeId,
    seed: seed ?? this.seed,
    targetM: targetM ?? this.targetM,
    coordinates: coordinates ?? this.coordinates,
    distanceM: distanceM ?? this.distanceM,
    edgeIds: edgeIds ?? this.edgeIds,
    nodeIds: nodeIds ?? this.nodeIds,
    encounters: encounters ?? this.encounters,
    graphVersion: graphVersion ?? this.graphVersion,
    algorithmVersion: algorithmVersion ?? this.algorithmVersion,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'placeId': placeId,
    'seed': seed,
    'targetM': targetM,
    'coordinates': coordinates.map((LatLngPoint p) => p.toJson()).toList(),
    'distanceM': distanceM,
    'edgeIds': edgeIds,
    'nodeIds': nodeIds,
    'encounters': encounters.map((RoamEncounterSeed e) => e.toJson()).toList(),
    if (graphVersion != null) 'graphVersion': graphVersion,
    if (algorithmVersion != null) 'algorithmVersion': algorithmVersion,
  };

  @override
  bool operator ==(Object other) =>
      other is RoamRoute &&
      other.id == id &&
      other.placeId == placeId &&
      other.seed == seed &&
      other.targetM == targetM &&
      deepListEquals(other.coordinates, coordinates) &&
      other.distanceM == distanceM &&
      deepListEquals(other.edgeIds, edgeIds) &&
      deepListEquals(other.nodeIds, nodeIds) &&
      deepListEquals(other.encounters, encounters) &&
      other.graphVersion == graphVersion &&
      other.algorithmVersion == algorithmVersion;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    placeId,
    seed,
    targetM,
    coordinates,
    distanceM,
    edgeIds,
    nodeIds,
    encounters,
    graphVersion,
    algorithmVersion,
  ]);
}

/// 可选精选路线（v1 可为空；字段与运行期路线对齐）。
class RoamRouteSeed {
  const RoamRouteSeed({
    required this.id,
    required this.name,
    required this.seed,
    this.durationMinutes,
    required this.targetM,
    required this.coordinates,
    required this.distanceM,
    this.encounters = const <RoamEncounterSeed>[],
  });

  factory RoamRouteSeed.fromJson(Map<String, dynamic> json) => RoamRouteSeed(
    id: jsonString(json['id'], 'roamRouteSeed.id'),
    name: jsonString(json['name'], 'roamRouteSeed.name'),
    seed: jsonString(json['seed'], 'roamRouteSeed.seed'),
    durationMinutes: jsonIntOrNull(
      json['durationMinutes'],
      'roamRouteSeed.durationMinutes',
    ),
    targetM: jsonDouble(json['targetM'], 'roamRouteSeed.targetM'),
    coordinates: jsonList(json['coordinates'], 'roamRouteSeed.coordinates')
        .map(
          (Object? e) =>
              LatLngPoint.fromJson(jsonMap(e, 'roamRouteSeed.coordinates[]')),
        )
        .toList(growable: false),
    distanceM: jsonDouble(json['distanceM'], 'roamRouteSeed.distanceM'),
    encounters:
        jsonListOrNull(json['encounters'], 'roamRouteSeed.encounters')
            ?.map(
              (Object? e) => RoamEncounterSeed.fromJson(
                jsonMap(e, 'roamRouteSeed.encounters[]'),
              ),
            )
            .toList(growable: false) ??
        const <RoamEncounterSeed>[],
  );

  final String id;
  final String name;
  final String seed;
  final int? durationMinutes;
  final double targetM;
  final List<LatLngPoint> coordinates;
  final double distanceM;
  final List<RoamEncounterSeed> encounters;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'seed': seed,
    if (durationMinutes != null) 'durationMinutes': durationMinutes,
    'targetM': targetM,
    'coordinates': coordinates.map((LatLngPoint p) => p.toJson()).toList(),
    'distanceM': distanceM,
    'encounters': encounters.map((RoamEncounterSeed e) => e.toJson()).toList(),
  };

  @override
  bool operator ==(Object other) =>
      other is RoamRouteSeed &&
      other.id == id &&
      other.name == name &&
      other.seed == seed &&
      other.durationMinutes == durationMinutes &&
      other.targetM == targetM &&
      deepListEquals(other.coordinates, coordinates) &&
      other.distanceM == distanceM &&
      deepListEquals(other.encounters, encounters);

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    name,
    seed,
    durationMinutes,
    targetM,
    coordinates,
    distanceM,
    encounters,
  ]);
}

/// 漫游会话持久化模型（`roam_sessions` 表 / 结算 / 手账 / 统计）。
class RoamSession {
  const RoamSession({
    required this.id,
    required this.routeId,
    required this.placeId,
    required this.seed,
    this.graphVersion,
    this.algorithmVersion,
    required this.startedAt,
    required this.endedAt,
    required this.distanceM,
    required this.effectiveSeconds,
    required this.durationMinutes,
    required this.timerMode,
    this.encounters = const <RoamEncounter>[],
    this.journalPageId,
    this.trekId,
    this.sessionId,
    this.routeSnapshotJson,
  });

  factory RoamSession.fromJson(Map<String, dynamic> json) => RoamSession(
    id: jsonString(json['id'], 'roamSession.id'),
    routeId: jsonString(json['routeId'], 'roamSession.routeId'),
    placeId: jsonString(json['placeId'], 'roamSession.placeId'),
    seed: jsonString(json['seed'], 'roamSession.seed'),
    graphVersion: jsonStringOrNull(
      json['graphVersion'],
      'roamSession.graphVersion',
    ),
    algorithmVersion: jsonStringOrNull(
      json['algorithmVersion'],
      'roamSession.algorithmVersion',
    ),
    startedAt: jsonString(json['startedAt'], 'roamSession.startedAt'),
    endedAt: jsonString(json['endedAt'], 'roamSession.endedAt'),
    distanceM: jsonDouble(json['distanceM'], 'roamSession.distanceM'),
    effectiveSeconds: jsonDouble(
      json['effectiveSeconds'],
      'roamSession.effectiveSeconds',
    ),
    durationMinutes: jsonInt(
      json['durationMinutes'],
      'roamSession.durationMinutes',
    ),
    timerMode: jsonString(json['timerMode'], 'roamSession.timerMode'),
    encounters:
        jsonListOrNull(json['encounters'], 'roamSession.encounters')
            ?.map(
              (Object? e) => RoamEncounter.fromJson(
                jsonMap(e, 'roamSession.encounters[]'),
              ),
            )
            .toList(growable: false) ??
        const <RoamEncounter>[],
    journalPageId: jsonStringOrNull(
      json['journalPageId'],
      'roamSession.journalPageId',
    ),
    trekId: jsonStringOrNull(json['trekId'], 'roamSession.trekId'),
    sessionId: jsonStringOrNull(json['sessionId'], 'roamSession.sessionId'),
    routeSnapshotJson: jsonStringOrNull(
      json['routeSnapshotJson'],
      'roamSession.routeSnapshotJson',
    ),
  );

  final String id;
  final String routeId;
  final String placeId;
  final String seed;
  final String? graphVersion;
  final String? algorithmVersion;
  final String startedAt;
  final String endedAt;
  final double distanceM;
  final double effectiveSeconds;
  final int durationMinutes;
  final String timerMode;
  final List<RoamEncounter> encounters;
  final String? journalPageId;
  final String? trekId;
  final String? sessionId;
  final String? routeSnapshotJson;

  RoamSession copyWith({
    String? id,
    String? routeId,
    String? placeId,
    String? seed,
    String? graphVersion,
    String? algorithmVersion,
    String? startedAt,
    String? endedAt,
    double? distanceM,
    double? effectiveSeconds,
    int? durationMinutes,
    String? timerMode,
    List<RoamEncounter>? encounters,
    String? journalPageId,
    String? trekId,
    String? sessionId,
    String? routeSnapshotJson,
  }) => RoamSession(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    placeId: placeId ?? this.placeId,
    seed: seed ?? this.seed,
    graphVersion: graphVersion ?? this.graphVersion,
    algorithmVersion: algorithmVersion ?? this.algorithmVersion,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    distanceM: distanceM ?? this.distanceM,
    effectiveSeconds: effectiveSeconds ?? this.effectiveSeconds,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    timerMode: timerMode ?? this.timerMode,
    encounters: encounters ?? this.encounters,
    journalPageId: journalPageId ?? this.journalPageId,
    trekId: trekId ?? this.trekId,
    sessionId: sessionId ?? this.sessionId,
    routeSnapshotJson: routeSnapshotJson ?? this.routeSnapshotJson,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'routeId': routeId,
    'placeId': placeId,
    'seed': seed,
    if (graphVersion != null) 'graphVersion': graphVersion,
    if (algorithmVersion != null) 'algorithmVersion': algorithmVersion,
    'startedAt': startedAt,
    'endedAt': endedAt,
    'distanceM': distanceM,
    'effectiveSeconds': effectiveSeconds,
    'durationMinutes': durationMinutes,
    'timerMode': timerMode,
    'encounters': encounters.map((RoamEncounter e) => e.toJson()).toList(),
    if (journalPageId != null) 'journalPageId': journalPageId,
    if (trekId != null) 'trekId': trekId,
    if (sessionId != null) 'sessionId': sessionId,
    if (routeSnapshotJson != null) 'routeSnapshotJson': routeSnapshotJson,
  };

  @override
  bool operator ==(Object other) =>
      other is RoamSession &&
      other.id == id &&
      other.routeId == routeId &&
      other.placeId == placeId &&
      other.seed == seed &&
      other.graphVersion == graphVersion &&
      other.algorithmVersion == algorithmVersion &&
      other.startedAt == startedAt &&
      other.endedAt == endedAt &&
      other.distanceM == distanceM &&
      other.effectiveSeconds == effectiveSeconds &&
      other.durationMinutes == durationMinutes &&
      other.timerMode == timerMode &&
      deepListEquals(other.encounters, encounters) &&
      other.journalPageId == journalPageId &&
      other.trekId == trekId &&
      other.sessionId == sessionId &&
      other.routeSnapshotJson == routeSnapshotJson;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    routeId,
    placeId,
    seed,
    graphVersion,
    algorithmVersion,
    startedAt,
    endedAt,
    distanceM,
    effectiveSeconds,
    durationMinutes,
    timerMode,
    encounters,
    journalPageId,
    trekId,
    sessionId,
    routeSnapshotJson,
  ]);
}
