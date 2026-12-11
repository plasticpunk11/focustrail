import '../models/plan_item.dart';
import '../models/plan_occurrence_override.dart';
import '../models/recurrence_rule.dart';
import '../models/schedule_date.dart';
import 'occurrence_key.dart';

/// 「本次及以后」的拆分结果（纯数据，由调用方一次性写入事务）。
class PlanItemSplit {
  const PlanItemSplit({
    required this.updatedOld,
    required this.newItem,
    required this.upsertOverrides,
    required this.deleteOverrideIds,
  });

  /// 被截断的旧系列。
  final PlanItem updatedOld;

  /// 从拆分日起生效的新系列。
  final PlanItem newItem;

  /// 迁移到新系列的单次覆盖（含拆分实例本身的改动）。
  final List<PlanOccurrenceOverride> upsertOverrides;

  /// 旧系列中需要删除的覆盖 ID。
  final List<String> deleteOverrideIds;
}

/// 在 [splitDate]（该实例的原日期）处把系列一分为二。
///
/// - 旧系列结束于拆分日前一天；
/// - 新系列从拆分日起，使用 [startMinute] / [durationMinutes]；
/// - 拆分日及之后的单次覆盖迁移到新系列，保留完成/跳过状态；
/// - 拆分实例若被改到 [scheduledDate]，写入新系列的日期覆盖。
///
/// 拆分日不晚于系列首日、或晚于系列结束日时返回 null，
/// 调用方应退回「全部系列」。
PlanItemSplit? splitPlanItemAt({
  required PlanItem item,
  required DateTime splitDate,
  required String newItemId,
  required String stamp,
  int? startMinute,
  int? durationMinutes,
  DateTime? scheduledDate,
  List<PlanOccurrenceOverride> overrides = const <PlanOccurrenceOverride>[],
}) {
  final DateTime day = dateOnly(splitDate);
  final DateTime? anchor = tryParseDateKey(item.startDate);
  if (anchor == null || !day.isAfter(anchor)) return null;

  final DateTime? seriesEnd = tryParseDateKey(item.recurrence.endDate);
  if (seriesEnd != null && seriesEnd.isBefore(day)) return null;

  final String splitKey = dateKey(day);
  final int? nextStart = startMinute ?? item.startMinute;
  final int nextDuration = durationMinutes ?? item.durationMinutes;

  final PlanItem updatedOld = item.copyWith(
    recurrence: item.recurrence.copyWith(endDate: dateKey(addDays(day, -1))),
  );

  final RecurrenceRule nextRule =
      item.recurrence.frequency == RecurrenceFrequency.weekly
      ? item.recurrence.copyWith(weekdays: item.recurrence.weekdaysFor(anchor))
      : item.recurrence;

  final PlanItem newItem = item.copyWith(
    id: newItemId,
    startDate: splitKey,
    startMinute: nextStart,
    clearStartMinute: nextStart == null,
    durationMinutes: nextDuration,
    recurrence: nextRule,
    createdAt: stamp,
  );

  final List<PlanOccurrenceOverride> upserts = <PlanOccurrenceOverride>[];
  final List<String> deletes = <String>[];
  for (final PlanOccurrenceOverride override in overrides) {
    if (override.itemId != item.id) continue;
    final DateTime? original = tryParseDateKey(override.originalDate);
    if (original == null || original.isBefore(day)) continue;

    final bool isSplitInstance = override.originalDate == splitKey;
    final bool moved =
        isSplitInstance &&
        scheduledDate != null &&
        !isSameDate(scheduledDate, day);

    deletes.add(override.id);
    upserts.add(
      PlanOccurrenceOverride(
        itemId: newItemId,
        originalDate: override.originalDate,
        scheduledDate: moved
            ? dateKey(dateOnly(scheduledDate))
            : override.scheduledDate,
        startMinute: isSplitInstance ? (nextStart ?? -1) : override.startMinute,
        durationMinutes: isSplitInstance
            ? nextDuration
            : override.durationMinutes,
        title: override.title,
        tagId: override.tagId,
        reminderMinutesBefore: override.reminderMinutesBefore,
        skippedAt: override.skippedAt,
        completionOverride: override.completionOverride,
        completionChangedAt: override.completionChangedAt,
        deletedAt: override.deletedAt,
        updatedAt: stamp,
      ),
    );
  }

  return PlanItemSplit(
    updatedOld: updatedOld,
    newItem: newItem,
    upsertOverrides: upserts,
    deleteOverrideIds: deletes,
  );
}

/// 系列级改动（时间 / 时长 / 日期 / 重复规则）后需要清理的覆盖。
class OverrideCleanup {
  const OverrideCleanup({required this.upserts, required this.deletes});

  final List<PlanOccurrenceOverride> upserts;
  final List<String> deletes;
}

/// 清掉「日期 / 时间 / 时长 / 标题」类单次覆盖，
/// 只保留完成、跳过、删除、标签与提醒等跨系列状态。
///
/// [shiftDays] 为「整个系列」改期时锚点的平移量（天）。覆盖键
/// `itemId@originalDate` 携带日期语义，系列平移后必须跟着迁移，否则旧键
/// 对应的日期不再展开，完成/跳过/标签/提醒覆盖会静默失效（A3-schedule-03）。
OverrideCleanup cleanSeriesOverrides({
  required List<PlanOccurrenceOverride> overrides,
  required String itemId,
  required String stamp,
  int shiftDays = 0,
}) {
  final Map<String, PlanOccurrenceOverride> upserts =
      <String, PlanOccurrenceOverride>{};
  final List<String> deletes = <String>[];
  for (final PlanOccurrenceOverride override in overrides) {
    if (override.itemId != itemId) continue;
    if (!hasTimingOverride(override)) continue;
    final PlanOccurrenceOverride cleared = override.copyWith(
      clearScheduledDate: true,
      clearStartMinute: true,
      clearDurationMinutes: true,
      clearTitle: true,
      updatedAt: stamp,
    );
    if (!_retainsState(cleared)) {
      deletes.add(override.id);
      continue;
    }
    if (shiftDays == 0) {
      upserts[cleared.id] = cleared;
      continue;
    }
    final DateTime? original = tryParseDateKey(override.originalDate);
    if (original == null) {
      upserts[cleared.id] = cleared;
      continue;
    }
    final String shiftedDate = dateKey(addDays(original, shiftDays));
    if (shiftedDate == override.originalDate) {
      upserts[cleared.id] = cleared;
      continue;
    }
    // 旧键不再展开：删除原行、写入平移后的新键。
    deletes.add(override.id);
    upserts[occurrenceKey(itemId: itemId, date: shiftedDate)] = cleared
        .copyWith(originalDate: shiftedDate);
  }
  return OverrideCleanup(
    upserts: upserts.values.toList(growable: false),
    deletes: deletes,
  );
}

/// 该覆盖是否改动了「什么时候 / 多久 / 叫什么」。
bool hasTimingOverride(PlanOccurrenceOverride override) =>
    override.scheduledDate != null ||
    override.startMinute != null ||
    override.durationMinutes != null ||
    override.title != null;

/// 清理后是否仍有需要保留的状态。
bool _retainsState(PlanOccurrenceOverride override) =>
    override.skippedAt != null ||
    override.completionOverride != null ||
    override.deletedAt != null ||
    override.tagId != null ||
    override.reminderMinutesBefore != null;
