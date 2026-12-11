import '../services/occurrence_key.dart';
import 'equality.dart';

/// 某一次日程安排的例外。
///
/// [originalDate] 是它在重复规则中的原日期；改期只修改 [scheduledDate]。
/// 所有可空覆盖字段为 null 时沿用 PlanItem 的系列值。
class PlanOccurrenceOverride {
  const PlanOccurrenceOverride({
    required this.itemId,
    required this.originalDate,
    this.scheduledDate,
    this.startMinute,
    this.durationMinutes,
    this.title,
    this.tagId,
    this.reminderMinutesBefore,
    this.skippedAt,
    this.completionOverride,
    this.completionChangedAt,
    this.deletedAt,
    required this.updatedAt,
  });

  /// 系列/模板 ID。
  final String itemId;

  /// 原计划日期 yyyy-MM-dd；与 [itemId] 组成稳定 occurrenceId。
  final String originalDate;

  /// 实际出现日期 yyyy-MM-dd；null 表示未改期。
  final String? scheduledDate;

  final int? startMinute;
  final int? durationMinutes;
  final String? title;
  final String? tagId;
  final int? reminderMinutesBefore;
  final String? skippedAt;

  /// 手动完成覆盖：null=自动判定，true=完成，false=未完成。
  final bool? completionOverride;
  final String? completionChangedAt;

  /// 单次删除标记；列表默认隐藏，撤销时清空。
  final String? deletedAt;
  final String updatedAt;

  String get id => occurrenceKey(itemId: itemId, date: originalDate);

  bool get isSkipped => skippedAt != null;
  bool get isDeleted => deletedAt != null;

  PlanOccurrenceOverride copyWith({
    String? itemId,
    String? originalDate,
    String? scheduledDate,
    bool clearScheduledDate = false,
    int? startMinute,
    bool clearStartMinute = false,
    int? durationMinutes,
    bool clearDurationMinutes = false,
    String? title,
    bool clearTitle = false,
    String? tagId,
    bool clearTagId = false,
    int? reminderMinutesBefore,
    bool clearReminderMinutesBefore = false,
    String? skippedAt,
    bool clearSkippedAt = false,
    bool? completionOverride,
    bool clearCompletionOverride = false,
    String? completionChangedAt,
    bool clearCompletionChangedAt = false,
    String? deletedAt,
    bool clearDeletedAt = false,
    String? updatedAt,
  }) => PlanOccurrenceOverride(
    itemId: itemId ?? this.itemId,
    originalDate: originalDate ?? this.originalDate,
    scheduledDate: clearScheduledDate
        ? null
        : (scheduledDate ?? this.scheduledDate),
    startMinute: clearStartMinute ? null : (startMinute ?? this.startMinute),
    durationMinutes: clearDurationMinutes
        ? null
        : (durationMinutes ?? this.durationMinutes),
    title: clearTitle ? null : (title ?? this.title),
    tagId: clearTagId ? null : (tagId ?? this.tagId),
    reminderMinutesBefore: clearReminderMinutesBefore
        ? null
        : (reminderMinutesBefore ?? this.reminderMinutesBefore),
    skippedAt: clearSkippedAt ? null : (skippedAt ?? this.skippedAt),
    completionOverride: clearCompletionOverride
        ? null
        : (completionOverride ?? this.completionOverride),
    completionChangedAt: clearCompletionChangedAt
        ? null
        : (completionChangedAt ?? this.completionChangedAt),
    deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'originalDate': originalDate,
    'scheduledDate': scheduledDate,
    'startMinute': startMinute,
    'durationMinutes': durationMinutes,
    'title': title,
    'tagId': tagId,
    'reminderMinutesBefore': reminderMinutesBefore,
    'skippedAt': skippedAt,
    'completionOverride': completionOverride,
    'completionChangedAt': completionChangedAt,
    'deletedAt': deletedAt,
    'updatedAt': updatedAt,
  };

  factory PlanOccurrenceOverride.fromJson(Map<String, Object?> json) =>
      PlanOccurrenceOverride(
        itemId: json['itemId']! as String,
        originalDate: json['originalDate']! as String,
        scheduledDate: json['scheduledDate'] as String?,
        startMinute: json['startMinute'] as int?,
        durationMinutes: json['durationMinutes'] as int?,
        title: json['title'] as String?,
        tagId: json['tagId'] as String?,
        reminderMinutesBefore: json['reminderMinutesBefore'] as int?,
        skippedAt: json['skippedAt'] as String?,
        completionOverride: json['completionOverride'] as bool?,
        completionChangedAt: json['completionChangedAt'] as String?,
        deletedAt: json['deletedAt'] as String?,
        updatedAt: (json['updatedAt'] ?? '') as String,
      );

  @override
  bool operator ==(Object other) =>
      other is PlanOccurrenceOverride &&
      other.itemId == itemId &&
      other.originalDate == originalDate &&
      other.scheduledDate == scheduledDate &&
      other.startMinute == startMinute &&
      other.durationMinutes == durationMinutes &&
      other.title == title &&
      other.tagId == tagId &&
      other.reminderMinutesBefore == reminderMinutesBefore &&
      other.skippedAt == skippedAt &&
      other.completionOverride == completionOverride &&
      other.completionChangedAt == completionChangedAt &&
      other.deletedAt == deletedAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => deepHash(<Object?>[
    itemId,
    originalDate,
    scheduledDate,
    startMinute,
    durationMinutes,
    title,
    tagId,
    reminderMinutesBefore,
    skippedAt,
    completionOverride,
    completionChangedAt,
    deletedAt,
    updatedAt,
  ]);
}
