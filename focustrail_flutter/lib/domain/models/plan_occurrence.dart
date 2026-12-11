import '../services/occurrence_key.dart';
import '../services/plan_text.dart';
import 'plan_item.dart';
import 'plan_occurrence_override.dart';
import 'schedule_date.dart' as dates;

enum PlanOccurrenceStatus { pending, partial, completed, skipped }

/// 已展开并应用单次例外的具体日程实例。
class PlanOccurrence {
  const PlanOccurrence({
    required this.item,
    required this.originalDate,
    required this.date,
    this.override,
    this.actualSeconds = 0,
  });

  final PlanItem item;
  final DateTime originalDate;

  /// 改期后的实际日期；未改期时与 [originalDate] 相同。
  final DateTime date;
  final PlanOccurrenceOverride? override;

  /// 多次关联会话的有效秒数之和。
  final double actualSeconds;

  String get occurrenceId =>
      occurrenceKey(itemId: item.id, date: dates.dateKey(originalDate));

  String get itemId => item.id;
  String get originalDateKey => dates.dateKey(originalDate);

  String get scheduledDateKey =>
      override?.scheduledDate ?? dates.dateKey(originalDate);

  bool get isRescheduled => override?.scheduledDate != null;

  int? get startMinute {
    final int? value = override?.startMinute;
    if (value == -1) return null;
    return value ?? item.startMinute;
  }

  int get durationMinutes => override?.durationMinutes ?? item.durationMinutes;

  String? get tagId {
    final String? value = override?.tagId;
    if (value == null) return item.tagId;
    return value.isEmpty ? null : value;
  }

  /// 空字符串表示本次显式清除标题，回退到标签名。
  String? get explicitTitle => override?.title ?? item.title;

  String? get notes => item.notes;

  int? get reminderMinutesBefore {
    final int? value = override?.reminderMinutesBefore;
    if (value == -1) return null;
    if (value != null) return value;
    return item.effectiveReminderMinutes;
  }

  bool get hasTime => startMinute != null;

  bool get isFlexible => startMinute == null;

  int? get endMinute {
    final int? start = startMinute;
    return start == null ? null : start + durationMinutes;
  }

  int get actualMinutes => (actualSeconds / 60).round();

  bool get isSkipped => override?.isSkipped ?? false;

  /// 手动完成覆盖：null=自动判定，true/false=用户显式指定。
  bool? get completionOverride => override?.completionOverride;

  bool get hasCompletionOverride => override?.completionOverride != null;

  bool get isManuallyCompleted => override?.completionOverride == true;

  bool get hasEnoughFocus => actualSeconds >= durationMinutes * 60;

  /// 完成态优先级见执行计划 5.11：
  /// 跳过 > 手动完成/取消 > 实际专注达标 > 部分完成 > 待执行。
  PlanOccurrenceStatus get status {
    if (isSkipped) return PlanOccurrenceStatus.skipped;
    final bool? manual = override?.completionOverride;
    if (manual == true) return PlanOccurrenceStatus.completed;
    if (manual == false) return PlanOccurrenceStatus.pending;
    if (hasEnoughFocus) return PlanOccurrenceStatus.completed;
    if (actualSeconds > 0) return PlanOccurrenceStatus.partial;
    return PlanOccurrenceStatus.pending;
  }

  bool get isCompleted => status == PlanOccurrenceStatus.completed;

  /// 显示标题；调用方传入已解析的标签名与兜底文案。
  ///
  /// 领域层不持有展示串：无标题且无标签时返回 [fallback]（由 UI 用 ARB 提供）。
  String titleFor(String? tagName, {required String fallback}) =>
      resolvePlanTitle(
        title: explicitTitle,
        tagName: tagName,
        fallback: fallback,
      );

  /// 当前时刻相对该实例的时间相位；弹性待办始终为 [OccurrenceTimePhase.anytime]。
  OccurrenceTimePhase timePhase(DateTime now) {
    final int? start = startMinute;
    if (start == null) return OccurrenceTimePhase.anytime;
    if (!dates.isSameDate(date, now)) {
      final DateTime today = dates.dateOnly(now);
      if (date.isBefore(today)) return OccurrenceTimePhase.past;
      if (date.isAfter(today)) return OccurrenceTimePhase.future;
    }
    final int nowMinute = now.hour * 60 + now.minute;
    final int end = start + durationMinutes;
    if (nowMinute >= end) return OccurrenceTimePhase.past;
    if (nowMinute >= start) return OccurrenceTimePhase.now;
    return OccurrenceTimePhase.upcoming;
  }

  PlanOccurrence copyWith({double? actualSeconds}) => PlanOccurrence(
    item: item,
    originalDate: originalDate,
    date: date,
    override: override,
    actualSeconds: actualSeconds ?? this.actualSeconds,
  );
}

enum OccurrenceTimePhase { past, now, upcoming, future, anytime }
