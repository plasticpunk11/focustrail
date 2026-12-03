import 'equality.dart';

/// 课表条目类型：计划（定时提醒）/ 自由（只记时长）。
enum PlanBlockKind {
  plan('plan'),
  free('free');

  const PlanBlockKind(this.wire);

  final String wire;

  static PlanBlockKind fromWire(String value) =>
      value == free.wire ? free : plan;
}

/// 课表条目（统一存 plan / free 两类，纯 Dart，禁 import Flutter）。
class PlanBlock {
  const PlanBlock({
    required this.id,
    required this.kind,
    required this.weekday,
    this.startMinute,
    required this.durationMinutes,
    this.tagId,
    this.groupId,
    this.enabled = true,
    required this.createdAt,
    this.done = false,
  });

  final String id;
  final PlanBlockKind kind;

  /// 1=周一 … 7=周日。
  final int weekday;

  /// 计划条目必填（如 20:00=1200）；自由条目为 null。
  final int? startMinute;
  final int durationMinutes;
  final String? tagId;

  /// 重复组 id；null=独立条目。
  final String? groupId;
  final bool enabled;

  /// ISO 时间；自由条目排序用。
  final String createdAt;

  /// 自由条目「做了」勾选状态。
  final bool done;

  bool get isPlan => kind == PlanBlockKind.plan;

  int? get endMinute =>
      startMinute == null ? null : startMinute! + durationMinutes;

  PlanBlock copyWith({
    String? id,
    PlanBlockKind? kind,
    int? weekday,
    int? startMinute,
    bool clearStartMinute = false,
    int? durationMinutes,
    String? tagId,
    bool clearTagId = false,
    String? groupId,
    bool clearGroupId = false,
    bool? enabled,
    String? createdAt,
    bool? done,
  }) => PlanBlock(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    weekday: weekday ?? this.weekday,
    startMinute: clearStartMinute ? null : (startMinute ?? this.startMinute),
    durationMinutes: durationMinutes ?? this.durationMinutes,
    tagId: clearTagId ? null : (tagId ?? this.tagId),
    groupId: clearGroupId ? null : (groupId ?? this.groupId),
    enabled: enabled ?? this.enabled,
    createdAt: createdAt ?? this.createdAt,
    done: done ?? this.done,
  );

  @override
  bool operator ==(Object other) =>
      other is PlanBlock &&
      other.id == id &&
      other.kind == kind &&
      other.weekday == weekday &&
      other.startMinute == startMinute &&
      other.durationMinutes == durationMinutes &&
      other.tagId == tagId &&
      other.groupId == groupId &&
      other.enabled == enabled &&
      other.createdAt == createdAt &&
      other.done == done;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    kind,
    weekday,
    startMinute,
    durationMinutes,
    tagId,
    groupId,
    enabled,
    createdAt,
    done,
  ]);
}