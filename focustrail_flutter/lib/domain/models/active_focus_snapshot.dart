import 'departure_config.dart';
import 'equality.dart';
import 'json_utils.dart';
import 'pending_moment.dart';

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
  });

  factory ActiveFocusSnapshot.fromJson(Map<String, dynamic> json) =>
      ActiveFocusSnapshot(
        routeId: jsonString(json['routeId'], 'snapshot.routeId'),
        config: DepartureConfig.fromJson(
          jsonMap(json['config'], 'snapshot.config'),
        ),
        sessionStartedAtIso: jsonString(
          json['sessionStartedAtIso'],
          'snapshot.sessionStartedAtIso',
        ),
        effectiveSeconds: jsonDouble(
          json['effectiveSeconds'],
          'snapshot.effectiveSeconds',
        ),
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
      );

  final String routeId;
  final DepartureConfig config;
  final String sessionStartedAtIso;
  final double effectiveSeconds;
  final double pauseSeconds;
  final double distractSeconds;
  final int distractCount;
  final int savedAtMs;
  final List<PendingMoment> pendingMoments;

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
      deepListEquals<PendingMoment>(other.pendingMoments, pendingMoments);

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
  ]);
}
