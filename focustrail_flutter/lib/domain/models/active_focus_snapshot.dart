import 'departure_config.dart';
import 'equality.dart';
import 'json_utils.dart';
import 'pending_moment.dart';
import 'roam_encounter.dart';

/// 已保存的专注快照（用于杀进程恢复）。
class ActiveFocusSnapshot {
  const ActiveFocusSnapshot({
    required this.routeId,
    required this.config,
    required this.sessionStartedAtIso,
    required this.effectiveSeconds,
    required this.pauseSeconds,
    required this.distractSeconds,
    required this.distractCount,
    required this.savedAtMs,
    this.pendingMoments = const <PendingMoment>[],
    this.baseEffectiveSeconds = 0,
    this.baseMetersEarned = 0,
    this.pomodoroPhase = 'focus',
    this.pomodoroPhaseSeconds = 0,
    this.pomodoroCycle = 0,
    this.isPaused = false,
    this.overtimeAccepted = false,
    this.placeId,
    this.seed,
    this.graphVersion,
    this.algorithmVersion,
    this.roamWalkedMeters,
    this.currentNodeId,
    this.visitedEdgeIds = const <String>[],
    this.encounters = const <RoamEncounter>[],
    this.routeSnapshotJson,
  });

  factory ActiveFocusSnapshot.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> configJson = jsonMap(
      json['config'],
      'snapshot.config',
    );
    final double effectiveSeconds = jsonDouble(
      json['effectiveSeconds'],
      'snapshot.effectiveSeconds',
    );
    final bool hasBaseMeters =
        json['baseEffectiveSeconds'] != null ||
        json['baseMetersEarned'] != null;
    final Object? legacyRate = configJson['convertRate'];
    final double baseEffectiveSeconds = hasBaseMeters
        ? jsonDouble(
            json['baseEffectiveSeconds'] ?? 0,
            'snapshot.baseEffectiveSeconds',
          )
        : legacyRate == null
        ? 0
        : effectiveSeconds;
    final double baseMetersEarned = hasBaseMeters
        ? jsonDouble(json['baseMetersEarned'] ?? 0, 'snapshot.baseMetersEarned')
        : legacyRate == null
        ? 0
        : effectiveSeconds /
              60 *
              jsonDouble(legacyRate, 'snapshot.config.convertRate');

    return ActiveFocusSnapshot(
      routeId: jsonString(json['routeId'], 'snapshot.routeId'),
      config: DepartureConfig.fromJson(configJson),
      sessionStartedAtIso: jsonString(
        json['sessionStartedAtIso'],
        'snapshot.sessionStartedAtIso',
      ),
      effectiveSeconds: effectiveSeconds,
      pauseSeconds: jsonDouble(json['pauseSeconds'], 'snapshot.pauseSeconds'),
      distractSeconds: jsonDouble(
        json['distractSeconds'],
        'snapshot.distractSeconds',
      ),
      distractCount: jsonInt(json['distractCount'], 'snapshot.distractCount'),
      savedAtMs: jsonInt(json['savedAtMs'], 'snapshot.savedAtMs'),
      pendingMoments: json['pendingMoments'] == null
          ? const <PendingMoment>[]
          : jsonList(json['pendingMoments'], 'snapshot.pendingMoments')
                .map(
                  (Object? e) => PendingMoment.fromJson(jsonMap(e, 'moment')),
                )
                .toList(growable: false),
      baseEffectiveSeconds: baseEffectiveSeconds,
      baseMetersEarned: baseMetersEarned,
      pomodoroPhase: json['pomodoroPhase'] == null
          ? 'focus'
          : jsonString(json['pomodoroPhase'], 'snapshot.pomodoroPhase'),
      pomodoroPhaseSeconds: json['pomodoroPhaseSeconds'] == null
          ? 0
          : jsonDouble(
              json['pomodoroPhaseSeconds'],
              'snapshot.pomodoroPhaseSeconds',
            ),
      pomodoroCycle: json['pomodoroCycle'] == null
          ? 0
          : jsonInt(json['pomodoroCycle'], 'snapshot.pomodoroCycle'),
      // 向后兼容：旧快照没有该字段，默认 false（与旧行为一致）。
      isPaused: json['isPaused'] == true,
      overtimeAccepted: json['overtimeAccepted'] == true,
      placeId: jsonStringOrNull(json['placeId'], 'snapshot.placeId'),
      seed: jsonStringOrNull(json['seed'], 'snapshot.seed'),
      graphVersion: jsonStringOrNull(
        json['graphVersion'],
        'snapshot.graphVersion',
      ),
      algorithmVersion: jsonStringOrNull(
        json['algorithmVersion'],
        'snapshot.algorithmVersion',
      ),
      roamWalkedMeters: json['roamWalkedMeters'] == null
          ? null
          : jsonDouble(json['roamWalkedMeters'], 'snapshot.roamWalkedMeters'),
      currentNodeId: jsonStringOrNull(
        json['currentNodeId'],
        'snapshot.currentNodeId',
      ),
      visitedEdgeIds:
          jsonListOrNull(json['visitedEdgeIds'], 'snapshot.visitedEdgeIds')
              ?.map((Object? e) => jsonString(e, 'snapshot.visitedEdgeIds[]'))
              .toList(growable: false) ??
          const <String>[],
      encounters:
          jsonListOrNull(json['encounters'], 'snapshot.encounters')
              ?.map(
                (Object? e) =>
                    RoamEncounter.fromJson(jsonMap(e, 'snapshot.encounters[]')),
              )
              .toList(growable: false) ??
          const <RoamEncounter>[],
      routeSnapshotJson: jsonStringOrNull(
        json['routeSnapshotJson'],
        'snapshot.routeSnapshotJson',
      ),
    );
  }

  final String routeId;
  final DepartureConfig config;
  final String sessionStartedAtIso;
  final double effectiveSeconds;
  final double pauseSeconds;
  final double distractSeconds;
  final int distractCount;
  final int savedAtMs;
  final List<PendingMoment> pendingMoments;

  /// 旧档位快照的迁移基准：已累计有效秒与对应里程。
  final double baseEffectiveSeconds;
  final double baseMetersEarned;

  /// 番茄计时阶段（'focus' / 'shortBreak' / 'longBreak'）。
  final String pomodoroPhase;
  final double pomodoroPhaseSeconds;
  final int pomodoroCycle;

  /// 保存时是否处于暂停态（恢复后保持暂停，不偷跑计时）。
  final bool isPaused;

  /// 是否已确认「继续超时」：恢复后不再重新弹出达标询问（A3-focus-04）。
  final bool overtimeAccepted;

  /// 漫游会话：地点 id / 种子 / 图与算法版本 / 已走里程 / 当前节点与已走边 /
  /// 已触发 encounter / 路线快照（版本变化时用存下的坐标兜底）。
  final String? placeId;
  final String? seed;
  final String? graphVersion;
  final String? algorithmVersion;
  final double? roamWalkedMeters;
  final String? currentNodeId;
  final List<String> visitedEdgeIds;
  final List<RoamEncounter> encounters;
  final String? routeSnapshotJson;

  bool get isRoam => placeId != null || routeId.startsWith('roam:');

  Map<String, dynamic> toJson() => <String, dynamic>{
    'routeId': routeId,
    'config': config.toJson(),
    'sessionStartedAtIso': sessionStartedAtIso,
    'effectiveSeconds': effectiveSeconds,
    'pauseSeconds': pauseSeconds,
    'distractSeconds': distractSeconds,
    'distractCount': distractCount,
    'savedAtMs': savedAtMs,
    'pendingMoments': pendingMoments
        .map((PendingMoment m) => m.toJson())
        .toList(),
    if (baseEffectiveSeconds > 0 || baseMetersEarned > 0) ...<String, Object?>{
      'baseEffectiveSeconds': baseEffectiveSeconds,
      'baseMetersEarned': baseMetersEarned,
    },
    if (pomodoroCycle > 0 ||
        pomodoroPhaseSeconds > 0 ||
        pomodoroPhase != 'focus') ...<String, Object?>{
      'pomodoroPhase': pomodoroPhase,
      'pomodoroPhaseSeconds': pomodoroPhaseSeconds,
      'pomodoroCycle': pomodoroCycle,
    },
    if (isPaused) 'isPaused': true,
    if (overtimeAccepted) 'overtimeAccepted': true,
    if (placeId != null) 'placeId': placeId,
    if (seed != null) 'seed': seed,
    if (graphVersion != null) 'graphVersion': graphVersion,
    if (algorithmVersion != null) 'algorithmVersion': algorithmVersion,
    if (roamWalkedMeters != null) 'roamWalkedMeters': roamWalkedMeters,
    if (currentNodeId != null) 'currentNodeId': currentNodeId,
    if (visitedEdgeIds.isNotEmpty) 'visitedEdgeIds': visitedEdgeIds,
    if (encounters.isNotEmpty)
      'encounters': encounters.map((RoamEncounter e) => e.toJson()).toList(),
    if (routeSnapshotJson != null) 'routeSnapshotJson': routeSnapshotJson,
  };

  ActiveFocusSnapshot copyWith({
    String? routeId,
    DepartureConfig? config,
    String? sessionStartedAtIso,
    double? effectiveSeconds,
    double? pauseSeconds,
    double? distractSeconds,
    int? distractCount,
    int? savedAtMs,
    List<PendingMoment>? pendingMoments,
    double? baseEffectiveSeconds,
    double? baseMetersEarned,
    String? pomodoroPhase,
    double? pomodoroPhaseSeconds,
    int? pomodoroCycle,
    bool? isPaused,
    bool? overtimeAccepted,
    String? placeId,
    String? seed,
    String? graphVersion,
    String? algorithmVersion,
    double? roamWalkedMeters,
    String? currentNodeId,
    List<String>? visitedEdgeIds,
    List<RoamEncounter>? encounters,
    String? routeSnapshotJson,
  }) => ActiveFocusSnapshot(
    routeId: routeId ?? this.routeId,
    config: config ?? this.config,
    sessionStartedAtIso: sessionStartedAtIso ?? this.sessionStartedAtIso,
    effectiveSeconds: effectiveSeconds ?? this.effectiveSeconds,
    pauseSeconds: pauseSeconds ?? this.pauseSeconds,
    distractSeconds: distractSeconds ?? this.distractSeconds,
    distractCount: distractCount ?? this.distractCount,
    savedAtMs: savedAtMs ?? this.savedAtMs,
    pendingMoments: pendingMoments ?? this.pendingMoments,
    baseEffectiveSeconds: baseEffectiveSeconds ?? this.baseEffectiveSeconds,
    baseMetersEarned: baseMetersEarned ?? this.baseMetersEarned,
    pomodoroPhase: pomodoroPhase ?? this.pomodoroPhase,
    pomodoroPhaseSeconds: pomodoroPhaseSeconds ?? this.pomodoroPhaseSeconds,
    pomodoroCycle: pomodoroCycle ?? this.pomodoroCycle,
    isPaused: isPaused ?? this.isPaused,
    overtimeAccepted: overtimeAccepted ?? this.overtimeAccepted,
    placeId: placeId ?? this.placeId,
    seed: seed ?? this.seed,
    graphVersion: graphVersion ?? this.graphVersion,
    algorithmVersion: algorithmVersion ?? this.algorithmVersion,
    roamWalkedMeters: roamWalkedMeters ?? this.roamWalkedMeters,
    currentNodeId: currentNodeId ?? this.currentNodeId,
    visitedEdgeIds: visitedEdgeIds ?? this.visitedEdgeIds,
    encounters: encounters ?? this.encounters,
    routeSnapshotJson: routeSnapshotJson ?? this.routeSnapshotJson,
  );

  @override
  bool operator ==(Object other) =>
      other is ActiveFocusSnapshot &&
      other.routeId == routeId &&
      other.config == config &&
      other.sessionStartedAtIso == sessionStartedAtIso &&
      other.effectiveSeconds == effectiveSeconds &&
      other.pauseSeconds == pauseSeconds &&
      other.distractSeconds == distractSeconds &&
      other.distractCount == distractCount &&
      other.savedAtMs == savedAtMs &&
      deepListEquals<PendingMoment>(other.pendingMoments, pendingMoments) &&
      other.baseEffectiveSeconds == baseEffectiveSeconds &&
      other.baseMetersEarned == baseMetersEarned &&
      other.pomodoroPhase == pomodoroPhase &&
      other.pomodoroPhaseSeconds == pomodoroPhaseSeconds &&
      other.pomodoroCycle == pomodoroCycle &&
      other.isPaused == isPaused &&
      other.overtimeAccepted == overtimeAccepted &&
      other.placeId == placeId &&
      other.seed == seed &&
      other.graphVersion == graphVersion &&
      other.algorithmVersion == algorithmVersion &&
      other.roamWalkedMeters == roamWalkedMeters &&
      other.currentNodeId == currentNodeId &&
      deepListEquals<String>(other.visitedEdgeIds, visitedEdgeIds) &&
      deepListEquals<RoamEncounter>(other.encounters, encounters) &&
      other.routeSnapshotJson == routeSnapshotJson;

  @override
  int get hashCode => deepHash(<Object?>[
    routeId,
    config,
    sessionStartedAtIso,
    effectiveSeconds,
    pauseSeconds,
    distractSeconds,
    distractCount,
    savedAtMs,
    pendingMoments,
    baseEffectiveSeconds,
    baseMetersEarned,
    pomodoroPhase,
    pomodoroPhaseSeconds,
    pomodoroCycle,
    isPaused,
    overtimeAccepted,
    placeId,
    seed,
    graphVersion,
    algorithmVersion,
    roamWalkedMeters,
    currentNodeId,
    visitedEdgeIds,
    encounters,
    routeSnapshotJson,
  ]);
}
