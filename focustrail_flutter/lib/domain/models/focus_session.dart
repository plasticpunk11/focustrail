import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 一次专注会话（结算后落库）。
class FocusSession {
  const FocusSession({
    required this.id,
    required this.trekId,
    required this.routeId,
    required this.startedAt,
    required this.endedAt,
    required this.effectiveSeconds,
    required this.metersEarned,
    required this.pauseSeconds,
    required this.distractSeconds,
    required this.distractCount,
    required this.convertRate,
    this.tagId,
    this.planOccurrenceId,
    this.timerMode,
    this.plannedSeconds,
  });

  factory FocusSession.fromJson(Map<String, dynamic> json) => FocusSession(
    id: jsonString(json['id'], 'session.id'),
    trekId: jsonString(json['trekId'], 'session.trekId'),
    routeId: jsonString(json['routeId'], 'session.routeId'),
    startedAt: jsonString(json['startedAt'], 'session.startedAt'),
    endedAt: jsonString(json['endedAt'], 'session.endedAt'),
    effectiveSeconds: jsonDouble(
      json['effectiveSeconds'],
      'session.effectiveSeconds',
    ),
    metersEarned: jsonDouble(json['metersEarned'], 'session.metersEarned'),
    pauseSeconds: jsonDouble(json['pauseSeconds'], 'session.pauseSeconds'),
    distractSeconds: jsonDouble(
      json['distractSeconds'],
      'session.distractSeconds',
    ),
    distractCount: jsonInt(json['distractCount'], 'session.distractCount'),
    convertRate: ConvertRate.fromWire(
      jsonInt(json['convertRate'], 'session.convertRate'),
    ),
    tagId: jsonNullableString(json, 'tagId'),
    planOccurrenceId: jsonNullableString(json, 'planOccurrenceId'),
    timerMode: json['timerMode'] == null
        ? null
        : TimerMode.fromWire(
            jsonString(json['timerMode'], 'session.timerMode'),
          ),
    plannedSeconds: json['plannedSeconds'] == null
        ? null
        : jsonDouble(json['plannedSeconds'], 'session.plannedSeconds'),
  );

  final String id;
  final String trekId;
  final String routeId;
  final String startedAt;
  final String endedAt;
  final double effectiveSeconds;
  final double metersEarned;
  final double pauseSeconds;
  final double distractSeconds;
  final int distractCount;

  /// 历史会话换算率；新会话统一记录 100 米/分钟。
  final ConvertRate convertRate;
  final String? tagId;
  final String? planOccurrenceId;
  final TimerMode? timerMode;
  final double? plannedSeconds;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'trekId': trekId,
    'routeId': routeId,
    'startedAt': startedAt,
    'endedAt': endedAt,
    'effectiveSeconds': effectiveSeconds,
    'metersEarned': metersEarned,
    'pauseSeconds': pauseSeconds,
    'distractSeconds': distractSeconds,
    'distractCount': distractCount,
    'convertRate': convertRate.metersPerMinute,
    if (tagId != null) 'tagId': tagId,
    if (planOccurrenceId != null) 'planOccurrenceId': planOccurrenceId,
    if (timerMode != null) 'timerMode': timerMode!.wire,
    if (plannedSeconds != null) 'plannedSeconds': plannedSeconds,
  };

  FocusSession copyWith({
    String? id,
    String? trekId,
    String? routeId,
    String? startedAt,
    String? endedAt,
    double? effectiveSeconds,
    double? metersEarned,
    double? pauseSeconds,
    double? distractSeconds,
    int? distractCount,
    ConvertRate? convertRate,
    String? tagId,
    String? planOccurrenceId,
    TimerMode? timerMode,
    double? plannedSeconds,
  }) => FocusSession(
    id: id ?? this.id,
    trekId: trekId ?? this.trekId,
    routeId: routeId ?? this.routeId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    effectiveSeconds: effectiveSeconds ?? this.effectiveSeconds,
    metersEarned: metersEarned ?? this.metersEarned,
    pauseSeconds: pauseSeconds ?? this.pauseSeconds,
    distractSeconds: distractSeconds ?? this.distractSeconds,
    distractCount: distractCount ?? this.distractCount,
    convertRate: convertRate ?? this.convertRate,
    tagId: tagId ?? this.tagId,
    planOccurrenceId: planOccurrenceId ?? this.planOccurrenceId,
    timerMode: timerMode ?? this.timerMode,
    plannedSeconds: plannedSeconds ?? this.plannedSeconds,
  );

  @override
  bool operator ==(Object other) =>
      other is FocusSession &&
      other.id == id &&
      other.trekId == trekId &&
      other.routeId == routeId &&
      other.startedAt == startedAt &&
      other.endedAt == endedAt &&
      other.effectiveSeconds == effectiveSeconds &&
      other.metersEarned == metersEarned &&
      other.pauseSeconds == pauseSeconds &&
      other.distractSeconds == distractSeconds &&
      other.distractCount == distractCount &&
      other.convertRate == convertRate &&
      other.tagId == tagId &&
      other.planOccurrenceId == planOccurrenceId &&
      other.timerMode == timerMode &&
      other.plannedSeconds == plannedSeconds;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    trekId,
    routeId,
    startedAt,
    endedAt,
    effectiveSeconds,
    metersEarned,
    pauseSeconds,
    distractSeconds,
    distractCount,
    convertRate,
    tagId,
    planOccurrenceId,
    timerMode,
    plannedSeconds,
  ]);
}
