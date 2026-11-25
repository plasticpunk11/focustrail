import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 一条路线上的徒步进度记录。
class Trek {
  const Trek({
    required this.id,
    required this.routeId,
    required this.status,
    required this.walkedMeters,
    required this.focusSecondsTotal,
    required this.distractionCount,
    required this.abandonCount,
    required this.startedAt,
    required this.updatedAt,
    required this.hitMilestoneIndices,
    this.finishedAt,
  });

  factory Trek.fromJson(Map<String, dynamic> json) => Trek(
    id: jsonString(json['id'], 'trek.id'),
    routeId: jsonString(json['routeId'], 'trek.routeId'),
    status: TrekStatus.fromWire(jsonString(json['status'], 'trek.status')),
    walkedMeters: jsonDouble(json['walkedMeters'], 'trek.walkedMeters'),
    focusSecondsTotal: jsonDouble(
      json['focusSecondsTotal'],
      'trek.focusSecondsTotal',
    ),
    distractionCount: jsonInt(
      json['distractionCount'],
      'trek.distractionCount',
    ),
    abandonCount: jsonInt(json['abandonCount'], 'trek.abandonCount'),
    startedAt: jsonString(json['startedAt'], 'trek.startedAt'),
    updatedAt: jsonString(json['updatedAt'], 'trek.updatedAt'),
    finishedAt: jsonNullableString(json, 'finishedAt'),
    hitMilestoneIndices:
        jsonList(json['hitMilestoneIndices'], 'trek.hitMilestoneIndices')
            .map((Object? e) => jsonInt(e, 'trek.hitMilestoneIndices[]'))
            .toList(growable: false),
  );

  final String id;
  final String routeId;
  final TrekStatus status;
  final double walkedMeters;
  final double focusSecondsTotal;
  final int distractionCount;
  final int abandonCount;
  final String startedAt;
  final String updatedAt;
  final String? finishedAt;
  final List<int> hitMilestoneIndices;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'routeId': routeId,
    'status': status.wire,
    'walkedMeters': walkedMeters,
    'focusSecondsTotal': focusSecondsTotal,
    'distractionCount': distractionCount,
    'abandonCount': abandonCount,
    'startedAt': startedAt,
    'updatedAt': updatedAt,
    if (finishedAt != null) 'finishedAt': finishedAt,
    'hitMilestoneIndices': hitMilestoneIndices,
  };

  Trek copyWith({
    String? id,
    String? routeId,
    TrekStatus? status,
    double? walkedMeters,
    double? focusSecondsTotal,
    int? distractionCount,
    int? abandonCount,
    String? startedAt,
    String? updatedAt,
    String? finishedAt,
    List<int>? hitMilestoneIndices,
    bool clearFinishedAt = false,
  }) => Trek(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    status: status ?? this.status,
    walkedMeters: walkedMeters ?? this.walkedMeters,
    focusSecondsTotal: focusSecondsTotal ?? this.focusSecondsTotal,
    distractionCount: distractionCount ?? this.distractionCount,
    abandonCount: abandonCount ?? this.abandonCount,
    startedAt: startedAt ?? this.startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    finishedAt: clearFinishedAt ? null : (finishedAt ?? this.finishedAt),
    hitMilestoneIndices: hitMilestoneIndices ?? this.hitMilestoneIndices,
  );

  @override
  bool operator ==(Object other) =>
      other is Trek &&
      other.id == id &&
      other.routeId == routeId &&
      other.status == status &&
      other.walkedMeters == walkedMeters &&
      other.focusSecondsTotal == focusSecondsTotal &&
      other.distractionCount == distractionCount &&
      other.abandonCount == abandonCount &&
      other.startedAt == startedAt &&
      other.updatedAt == updatedAt &&
      other.finishedAt == finishedAt &&
      deepListEquals<int>(other.hitMilestoneIndices, hitMilestoneIndices);

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    routeId,
    status,
    walkedMeters,
    focusSecondsTotal,
    distractionCount,
    abandonCount,
    startedAt,
    updatedAt,
    finishedAt,
    hitMilestoneIndices,
  ]);
}
