import 'equality.dart';
import 'json_utils.dart';
import 'roam_encounter.dart';
import 'roam_place.dart';
import 'roam_session.dart';

/// 漫游手账重建快照（写入 `JournalRenderRef.roam` / `TripData.roam`）。
///
/// 切语言重建时只需要本快照 + 领域文案接口，不依赖 `RoamCatalog` 或
/// `TrailCatalog`，因此离线/历史页也能按当前语言重算路过句子。
class RoamJournalSnapshot {
  const RoamJournalSnapshot({
    required this.routeId,
    required this.placeId,
    required this.placeName,
    required this.placeRegion,
    required this.seed,
    required this.startedAt,
    required this.endedAt,
    required this.distanceM,
    required this.durationMinutes,
    required this.timerMode,
    this.sessionId,
    this.encounters = const <RoamEncounter>[],
    this.routeSnapshotJson,
  });

  factory RoamJournalSnapshot.fromSession(
    RoamSession session, {
    required RoamPlace place,
    String? placeName,
    String? placeRegion,
  }) => RoamJournalSnapshot(
    routeId: session.routeId,
    placeId: session.placeId,
    placeName: placeName ?? place.name,
    placeRegion: placeRegion ?? place.region,
    seed: session.seed,
    startedAt: session.startedAt,
    endedAt: session.endedAt,
    distanceM: session.distanceM,
    durationMinutes: session.durationMinutes,
    timerMode: session.timerMode,
    sessionId: session.id,
    encounters: session.encounters,
    routeSnapshotJson: session.routeSnapshotJson,
  );

  factory RoamJournalSnapshot.fromJson(Map<String, dynamic> json) =>
      RoamJournalSnapshot(
        routeId: jsonString(json['routeId'], 'roamJournal.routeId'),
        placeId: jsonString(json['placeId'], 'roamJournal.placeId'),
        placeName: jsonString(json['placeName'], 'roamJournal.placeName'),
        placeRegion: jsonString(json['placeRegion'], 'roamJournal.placeRegion'),
        seed: jsonString(json['seed'], 'roamJournal.seed'),
        startedAt: jsonString(json['startedAt'], 'roamJournal.startedAt'),
        endedAt: jsonString(json['endedAt'], 'roamJournal.endedAt'),
        distanceM: jsonDouble(json['distanceM'], 'roamJournal.distanceM'),
        durationMinutes: jsonInt(
          json['durationMinutes'],
          'roamJournal.durationMinutes',
        ),
        timerMode: jsonString(json['timerMode'], 'roamJournal.timerMode'),
        sessionId: jsonStringOrNull(
          json['sessionId'],
          'roamJournal.sessionId',
        ),
        encounters:
            jsonListOrNull(json['encounters'], 'roamJournal.encounters')
                ?.map(
                  (Object? e) => RoamEncounter.fromJson(
                    jsonMap(e, 'roamJournal.encounters[]'),
                  ),
                )
                .toList(growable: false) ??
            const <RoamEncounter>[],
        routeSnapshotJson: jsonStringOrNull(
          json['routeSnapshotJson'],
          'roamJournal.routeSnapshotJson',
        ),
      );

  final String routeId;
  final String placeId;
  final String placeName;
  final String placeRegion;
  final String seed;
  final String startedAt;
  final String endedAt;
  final double distanceM;
  final int durationMinutes;
  final String timerMode;

  /// 对应 `roam_sessions.id`（用于回写 `journalPageId`）。
  final String? sessionId;
  final List<RoamEncounter> encounters;
  final String? routeSnapshotJson;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'routeId': routeId,
    'placeId': placeId,
    'placeName': placeName,
    'placeRegion': placeRegion,
    'seed': seed,
    'startedAt': startedAt,
    'endedAt': endedAt,
    'distanceM': distanceM,
    'durationMinutes': durationMinutes,
    'timerMode': timerMode,
    if (sessionId != null) 'sessionId': sessionId,
    'encounters': encounters.map((RoamEncounter e) => e.toJson()).toList(),
    if (routeSnapshotJson != null) 'routeSnapshotJson': routeSnapshotJson,
  };

  @override
  bool operator ==(Object other) =>
      other is RoamJournalSnapshot &&
      other.routeId == routeId &&
      other.placeId == placeId &&
      other.placeName == placeName &&
      other.placeRegion == placeRegion &&
      other.seed == seed &&
      other.startedAt == startedAt &&
      other.endedAt == endedAt &&
      other.distanceM == distanceM &&
      other.durationMinutes == durationMinutes &&
      other.timerMode == timerMode &&
      other.sessionId == sessionId &&
      deepListEquals(other.encounters, encounters) &&
      other.routeSnapshotJson == routeSnapshotJson;

  @override
  int get hashCode => deepHash(<Object?>[
    routeId,
    placeId,
    placeName,
    placeRegion,
    seed,
    startedAt,
    endedAt,
    distanceM,
    durationMinutes,
    timerMode,
    sessionId,
    encounters,
    routeSnapshotJson,
  ]);
}
