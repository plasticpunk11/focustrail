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
    this.baseEffectiveSeconds = 0,
    this.baseMetersEarned = 0,
    this.pomodoroPhase = 'focus',
    this.pomodoroPhaseSeconds = 0,
    this.pomodoroCycle = 0,
    this.isPaused = false,
    this.overtimeAccepted = false,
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
      other.overtimeAccepted == overtimeAccepted;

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
  ]);
}
