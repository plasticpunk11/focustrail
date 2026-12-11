import '../services/plan_text.dart';
import 'equality.dart';
import 'recurrence_rule.dart';

/// 一条日程条目（可重复；纯 Dart，禁 import Flutter）。
///
/// [startMinute] 为 null 表示弹性待办（无具体时刻）。
/// 具体某一天的执行状态在 PlanOccurrenceOverride 中保存。
class PlanItem {
  const PlanItem({
    required this.id,
    this.title,
    this.notes,
    this.tagId,
    required this.startDate,
    this.startMinute,
    required this.durationMinutes,
    this.recurrence = RecurrenceRule.once,
    this.reminderMinutesBefore,
    this.enabled = true,
    required this.createdAt,
  });

  final String id;
  final String? title;
  final String? notes;
  final String? tagId;

  /// 重复规则的锚点日期 yyyy-MM-dd。
  final String startDate;

  /// 0..1439；null = 弹性待办。
  final int? startMinute;
  final int durationMinutes;
  final RecurrenceRule recurrence;

  /// 提前提醒分钟数；null=按类型回退，-1=关闭。
  final int? reminderMinutesBefore;
  final bool enabled;

  /// ISO 时间；弹性待办排序用。
  final String createdAt;

  bool get isFlexible => startMinute == null;

  bool get repeats => recurrence.repeats;

  int? get endMinute =>
      startMinute == null ? null : startMinute! + durationMinutes;

  /// 固定时段未显式设置时默认开始时提醒；弹性待办默认不提醒。
  int? get effectiveReminderMinutes {
    if (isFlexible) return null;
    return reminderMinutesBefore ?? 0;
  }

  bool get reminderEnabled {
    final int? value = effectiveReminderMinutes;
    return value != null && value >= 0;
  }

  /// 显示标题；调用方传入已解析的标签名与兜底文案。
  ///
  /// 领域层不持有展示串：无标题且无标签时返回 [fallback]（由 UI 用 ARB 提供）。
  String displayTitle(String? tagName, {required String fallback}) =>
      resolvePlanTitle(title: title, tagName: tagName, fallback: fallback);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'notes': notes,
    'tagId': tagId,
    'startDate': startDate,
    'startMinute': startMinute,
    'durationMinutes': durationMinutes,
    'recurrence': recurrence.toJson(),
    'reminderMinutesBefore': reminderMinutesBefore,
    'enabled': enabled,
    'createdAt': createdAt,
  };

  PlanItem copyWith({
    String? id,
    String? title,
    bool clearTitle = false,
    String? notes,
    bool clearNotes = false,
    String? tagId,
    bool clearTagId = false,
    String? startDate,
    int? startMinute,
    bool clearStartMinute = false,
    int? durationMinutes,
    RecurrenceRule? recurrence,
    int? reminderMinutesBefore,
    bool clearReminderMinutesBefore = false,
    bool? enabled,
    String? createdAt,
  }) => PlanItem(
    id: id ?? this.id,
    title: clearTitle ? null : (title ?? this.title),
    notes: clearNotes ? null : (notes ?? this.notes),
    tagId: clearTagId ? null : (tagId ?? this.tagId),
    startDate: startDate ?? this.startDate,
    startMinute: clearStartMinute ? null : (startMinute ?? this.startMinute),
    durationMinutes: durationMinutes ?? this.durationMinutes,
    recurrence: recurrence ?? this.recurrence,
    reminderMinutesBefore: clearReminderMinutesBefore
        ? null
        : (reminderMinutesBefore ?? this.reminderMinutesBefore),
    enabled: enabled ?? this.enabled,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  bool operator ==(Object other) =>
      other is PlanItem &&
      other.id == id &&
      other.title == title &&
      other.notes == notes &&
      other.tagId == tagId &&
      other.startDate == startDate &&
      other.startMinute == startMinute &&
      other.durationMinutes == durationMinutes &&
      other.recurrence == recurrence &&
      other.reminderMinutesBefore == reminderMinutesBefore &&
      other.enabled == enabled &&
      other.createdAt == createdAt;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    title,
    notes,
    tagId,
    startDate,
    startMinute,
    durationMinutes,
    recurrence,
    reminderMinutesBefore,
    enabled,
    createdAt,
  ]);
}
