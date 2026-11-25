import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 专注过程中触发、待结算时生成内容的「时刻」。
class PendingMoment {
  const PendingMoment({
    required this.id,
    required this.kind,
    required this.triggerMeters,
    required this.milestoneName,
    required this.elevationM,
    required this.weather,
    required this.briefHint,
    required this.segmentIndex,
    required this.triggeredAtIso,
    this.momentIndex = -1,
    this.triggerEffectiveSeconds = -1,
  });

  factory PendingMoment.fromJson(Map<String, dynamic> json) => PendingMoment(
    id: jsonString(json['id'], 'moment.id'),
    kind: MomentKind.fromWire(jsonString(json['kind'], 'moment.kind')),
    triggerMeters: jsonDouble(json['triggerMeters'], 'moment.triggerMeters'),
    milestoneName: jsonString(json['milestoneName'], 'moment.milestoneName'),
    elevationM: jsonDouble(json['elevationM'], 'moment.elevationM'),
    weather: jsonString(json['weather'], 'moment.weather'),
    briefHint: jsonString(json['briefHint'], 'moment.briefHint'),
    segmentIndex: jsonInt(json['segmentIndex'], 'moment.segmentIndex'),
    triggeredAtIso: jsonString(json['triggeredAtIso'], 'moment.triggeredAtIso'),
    momentIndex: json['momentIndex'] == null
        ? -1
        : jsonInt(json['momentIndex'], 'moment.momentIndex'),
    triggerEffectiveSeconds: json['triggerEffectiveSeconds'] == null
        ? -1
        : jsonDouble(
            json['triggerEffectiveSeconds'],
            'moment.triggerEffectiveSeconds',
          ),
  );

  final String id;
  final MomentKind kind;
  final double triggerMeters;
  final String milestoneName;
  final double elevationM;
  final String weather;
  final String briefHint;
  final int segmentIndex;
  final String triggeredAtIso;

  /// 本次专注内的拾光序号（0 起）；旧快照缺省为 -1。
  final int momentIndex;

  /// 触发时的有效专注秒数；用于控制两段拾光的最小间隔，旧快照缺省为 -1。
  final double triggerEffectiveSeconds;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'kind': kind.wire,
    'triggerMeters': triggerMeters,
    'milestoneName': milestoneName,
    'elevationM': elevationM,
    'weather': weather,
    'briefHint': briefHint,
    'segmentIndex': segmentIndex,
    'triggeredAtIso': triggeredAtIso,
    if (momentIndex >= 0) 'momentIndex': momentIndex,
    if (triggerEffectiveSeconds >= 0)
      'triggerEffectiveSeconds': triggerEffectiveSeconds,
  };

  PendingMoment copyWith({
    String? id,
    MomentKind? kind,
    double? triggerMeters,
    String? milestoneName,
    double? elevationM,
    String? weather,
    String? briefHint,
    int? segmentIndex,
    String? triggeredAtIso,
    int? momentIndex,
    double? triggerEffectiveSeconds,
  }) => PendingMoment(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    triggerMeters: triggerMeters ?? this.triggerMeters,
    milestoneName: milestoneName ?? this.milestoneName,
    elevationM: elevationM ?? this.elevationM,
    weather: weather ?? this.weather,
    briefHint: briefHint ?? this.briefHint,
    segmentIndex: segmentIndex ?? this.segmentIndex,
    triggeredAtIso: triggeredAtIso ?? this.triggeredAtIso,
    momentIndex: momentIndex ?? this.momentIndex,
    triggerEffectiveSeconds:
        triggerEffectiveSeconds ?? this.triggerEffectiveSeconds,
  );

  @override
  bool operator ==(Object other) =>
      other is PendingMoment &&
      other.id == id &&
      other.kind == kind &&
      other.triggerMeters == triggerMeters &&
      other.milestoneName == milestoneName &&
      other.elevationM == elevationM &&
      other.weather == weather &&
      other.briefHint == briefHint &&
      other.segmentIndex == segmentIndex &&
      other.triggeredAtIso == triggeredAtIso &&
      other.momentIndex == momentIndex &&
      other.triggerEffectiveSeconds == triggerEffectiveSeconds;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    kind,
    triggerMeters,
    milestoneName,
    elevationM,
    weather,
    briefHint,
    segmentIndex,
    triggeredAtIso,
    momentIndex,
    triggerEffectiveSeconds,
  ]);
}
