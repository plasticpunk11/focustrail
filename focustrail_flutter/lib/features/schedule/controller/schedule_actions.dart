import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../core/services/pending_schedule_departure.dart';
import '../../../data/providers.dart';
import '../../../domain/models/plan_item.dart';
import '../../../domain/models/plan_occurrence.dart';
import '../../../domain/models/plan_occurrence_override.dart';
import '../../../domain/models/recurrence_rule.dart';
import '../../../domain/models/schedule_date.dart';
import '../../../domain/services/focus_store.dart';
import '../../../domain/services/plan_item_split.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'schedule_undo.dart';

/// 撤销条文案与 locale 一致（控制器没有 BuildContext）。
AppLocalizations _l10n(WidgetRef ref) => lookupAppLocalizations(
  ref.read(catalogLocaleProvider) ?? const Locale('zh'),
);

/// 改动重复系列时的作用范围。
enum ScheduleApplyScope { single, thisAndFuture, all }

/// 单次完成/取消完成：写入 completionOverride，而不是改系列。
Future<void> setOccurrenceCompleted(
  WidgetRef ref,
  PlanOccurrence occurrence,
  bool completed,
) async {
  final DateTime now = ref.read(clockProvider)();
  final String stamp = now.toUtc().toIso8601String();
  final PlanOccurrenceOverride base =
      occurrence.override ??
      PlanOccurrenceOverride(
        itemId: occurrence.itemId,
        originalDate: occurrence.originalDateKey,
        updatedAt: stamp,
      );
  final PlanOccurrenceOverride next = base.copyWith(
    completionOverride: completed,
    completionChangedAt: stamp,
    clearSkippedAt: completed,
    updatedAt: stamp,
  );
  await _save(ref, occurrence.item, upsert: <PlanOccurrenceOverride>[next]);
  _pushUndo(
    ref,
    message: completed
        ? _l10n(ref).scheduleUndoCompleted
        : _l10n(ref).scheduleUndoUncompleted,
    item: occurrence.item,
    before: occurrence.override,
    afterId: next.id,
  );
}

/// 跳过 / 取消跳过本次。
Future<void> setOccurrenceSkipped(
  WidgetRef ref,
  PlanOccurrence occurrence,
  bool skipped,
) async {
  final DateTime now = ref.read(clockProvider)();
  final String stamp = now.toUtc().toIso8601String();
  final PlanOccurrenceOverride base =
      occurrence.override ??
      PlanOccurrenceOverride(
        itemId: occurrence.itemId,
        originalDate: occurrence.originalDateKey,
        updatedAt: stamp,
      );
  final PlanOccurrenceOverride next = base.copyWith(
    skippedAt: skipped ? stamp : null,
    clearSkippedAt: !skipped,
    updatedAt: stamp,
  );
  await _save(ref, occurrence.item, upsert: <PlanOccurrenceOverride>[next]);
  _pushUndo(
    ref,
    message: skipped
        ? _l10n(ref).scheduleUndoSkip
        : _l10n(ref).scheduleUndoRestore,
    item: occurrence.item,
    before: occurrence.override,
    afterId: next.id,
  );
}

/// 清除本次的手动完成覆盖，回到「按实际专注自动判定」。
Future<void> resetOccurrenceCompletion(
  WidgetRef ref,
  PlanOccurrence occurrence,
) async {
  final PlanOccurrenceOverride? before = occurrence.override;
  if (before == null || before.completionOverride == null) return;
  final DateTime now = ref.read(clockProvider)();
  final String stamp = now.toUtc().toIso8601String();
  final PlanOccurrenceOverride next = before.copyWith(
    clearCompletionOverride: true,
    clearCompletionChangedAt: true,
    updatedAt: stamp,
  );
  await _save(ref, occurrence.item, upsert: <PlanOccurrenceOverride>[next]);
  _pushUndo(
    ref,
    message: _l10n(ref).scheduleUndoResetAuto,
    item: occurrence.item,
    before: before,
    afterId: next.id,
  );
}

/// 「专注」：写入出发预填并抑制当天提醒；跳转由调用方负责。
Future<void> prepareFocusFromOccurrence(
  WidgetRef ref,
  PlanOccurrence occurrence,
) async {
  final DateTime now = ref.read(clockProvider)();
  ref
      .read(pendingScheduleDepartureProvider.notifier)
      .state = PendingScheduleDeparture(
    itemId: occurrence.itemId,
    planOccurrenceId: occurrence.occurrenceId,
    durationMinutes: occurrence.durationMinutes,
    tagId: occurrence.tagId,
    createdAt: now,
  );
  await ref
      .read(focusStoreProvider)
      .markPlanItemStarted(occurrence.itemId, now: now);
}

/// 拖动改期 / 改时间。
Future<void> moveScheduleOccurrence(
  WidgetRef ref,
  PlanOccurrence occurrence, {
  required DateTime date,
  int? startMinute,
  required ScheduleApplyScope scope,
}) => _applyEdit(
  ref,
  occurrence,
  scope: scope,
  date: date,
  startMinute: startMinute,
  message: _moveMessage(_l10n(ref), occurrence, date, startMinute),
);

/// 拖动底边改时长。
Future<void> resizeScheduleOccurrence(
  WidgetRef ref,
  PlanOccurrence occurrence, {
  required int durationMinutes,
  required ScheduleApplyScope scope,
}) => _applyEdit(
  ref,
  occurrence,
  scope: scope,
  durationMinutes: durationMinutes,
  message: _l10n(ref).scheduleUndoResized(durationMinutes),
);

Future<void> _applyEdit(
  WidgetRef ref,
  PlanOccurrence occurrence, {
  required ScheduleApplyScope scope,
  required String message,
  DateTime? date,
  int? startMinute,
  int? durationMinutes,
}) async {
  switch (scope) {
    case ScheduleApplyScope.single:
      await _applySingle(
        ref,
        occurrence,
        date: date,
        startMinute: startMinute,
        durationMinutes: durationMinutes,
        message: message,
      );
      break;
    case ScheduleApplyScope.all:
      await _applyAll(
        ref,
        occurrence,
        date: date,
        startMinute: startMinute,
        durationMinutes: durationMinutes,
        message: message,
      );
      break;
    case ScheduleApplyScope.thisAndFuture:
      final bool applied = await _applyThisAndFuture(
        ref,
        occurrence,
        date: date,
        startMinute: startMinute,
        durationMinutes: durationMinutes,
        message: message,
      );
      if (!applied) {
        await _applyAll(
          ref,
          occurrence,
          date: date,
          startMinute: startMinute,
          durationMinutes: durationMinutes,
          message: message,
        );
      }
      break;
  }
}

Future<void> _applySingle(
  WidgetRef ref,
  PlanOccurrence occurrence, {
  required String message,
  DateTime? date,
  int? startMinute,
  int? durationMinutes,
}) async {
  final DateTime now = ref.read(clockProvider)();
  final String stamp = now.toUtc().toIso8601String();
  final PlanOccurrenceOverride? before = occurrence.override;
  final PlanOccurrenceOverride base =
      before ??
      PlanOccurrenceOverride(
        itemId: occurrence.itemId,
        originalDate: occurrence.originalDateKey,
        updatedAt: stamp,
      );

  PlanOccurrenceOverride next = base.copyWith(updatedAt: stamp);
  if (date != null) {
    next = isSameDate(date, occurrence.originalDate)
        ? next.copyWith(clearScheduledDate: true)
        : next.copyWith(scheduledDate: dateKey(dateOnly(date)));
  }
  if (startMinute != null) next = next.copyWith(startMinute: startMinute);
  if (durationMinutes != null) {
    next = next.copyWith(durationMinutes: durationMinutes);
  }

  await _save(ref, occurrence.item, upsert: <PlanOccurrenceOverride>[next]);
  _pushUndo(
    ref,
    message: message,
    item: occurrence.item,
    before: before,
    afterId: next.id,
  );
}

Future<void> _applyAll(
  WidgetRef ref,
  PlanOccurrence occurrence, {
  required String message,
  DateTime? date,
  int? startMinute,
  int? durationMinutes,
}) async {
  final DateTime now = ref.read(clockProvider)();
  final String stamp = now.toUtc().toIso8601String();
  final PlanItem item = occurrence.item;
  final List<PlanOccurrenceOverride> overrides = _overrides(ref);

  PlanItem next = item;
  if (startMinute != null) next = next.copyWith(startMinute: startMinute);
  if (durationMinutes != null) {
    next = next.copyWith(durationMinutes: durationMinutes);
  }
  int shiftDays = 0;
  if (date != null) {
    final DateTime? anchor = tryParseDateKey(item.startDate);
    if (anchor != null) {
      shiftDays = daysBetween(occurrence.originalDate, dateOnly(date));
      next = next.copyWith(startDate: dateKey(addDays(anchor, shiftDays)));
    }
  }

  // 系列平移后，保留的完成/跳过/标签/提醒覆盖要跟着迁移日期键，
  // 否则旧键对应的日期不再展开，历史状态会静默丢失（A3-schedule-03）。
  final OverrideCleanup cleanup = cleanSeriesOverrides(
    overrides: overrides,
    itemId: item.id,
    stamp: stamp,
    shiftDays: shiftDays,
  );
  final List<PlanOccurrenceOverride> before = <PlanOccurrenceOverride>[
    for (final PlanOccurrenceOverride override in overrides)
      if (override.itemId == item.id) override,
  ];

  await _save(ref, next, upsert: cleanup.upserts, deleteIds: cleanup.deletes);
  final FocusStore store = ref.read(focusStoreProvider);
  ref
      .read(scheduleUndoProvider.notifier)
      .push(
        ScheduleUndoCommand(
          message: message,
          undo: () async {
            // 撤销：写回系列前的全部覆盖，并删除本次平移新建的键。
            final Set<String> beforeIds = <String>{
              for (final PlanOccurrenceOverride override in before) override.id,
            };
            final List<String> created = <String>[
              for (final PlanOccurrenceOverride override in cleanup.upserts)
                if (!beforeIds.contains(override.id)) override.id,
            ];
            await store.savePlanItem(
              item,
              upsertOverrides: before,
              deleteOverrideIds: created,
            );
          },
        ),
      );
}

/// 返回 false 表示无法拆分（拆分点即系列首日），调用方退回「全部系列」。
Future<bool> _applyThisAndFuture(
  WidgetRef ref,
  PlanOccurrence occurrence, {
  required String message,
  DateTime? date,
  int? startMinute,
  int? durationMinutes,
}) async {
  final DateTime now = ref.read(clockProvider)();
  final String stamp = now.toUtc().toIso8601String();
  final List<PlanOccurrenceOverride> overrides = _overrides(ref);
  final String newItemId = 'item-${now.microsecondsSinceEpoch}';

  final PlanItemSplit? split = splitPlanItemAt(
    item: occurrence.item,
    splitDate: occurrence.originalDate,
    newItemId: newItemId,
    stamp: stamp,
    startMinute: startMinute,
    durationMinutes: durationMinutes,
    scheduledDate: date,
    overrides: overrides,
  );
  if (split == null) return false;

  final FocusStore store = ref.read(focusStoreProvider);
  final List<PlanOccurrenceOverride> before = <PlanOccurrenceOverride>[
    for (final PlanOccurrenceOverride override in overrides)
      if (override.itemId == occurrence.itemId) override,
  ];

  await store.splitPlanItem(
    updatedOld: split.updatedOld,
    newItem: split.newItem,
    upsertOverrides: split.upsertOverrides,
    deleteOverrideIds: split.deleteOverrideIds,
  );

  ref
      .read(scheduleUndoProvider.notifier)
      .push(
        ScheduleUndoCommand(
          message: message,
          undo: () async {
            await store.deletePlanItem(newItemId);
            await store.savePlanItem(occurrence.item, upsertOverrides: before);
          },
        ),
      );
  return true;
}

List<PlanOccurrenceOverride> _overrides(WidgetRef ref) =>
    ref.read(planOccurrenceOverridesProvider).valueOrNull ??
    const <PlanOccurrenceOverride>[];

Future<void> _save(
  WidgetRef ref,
  PlanItem item, {
  List<PlanOccurrenceOverride> upsert = const <PlanOccurrenceOverride>[],
  List<String> deleteIds = const <String>[],
}) => ref
    .read(focusStoreProvider)
    .savePlanItem(item, upsertOverrides: upsert, deleteOverrideIds: deleteIds);

/// 撤销一次「本次」改动：原本没有覆盖就删掉，有就写回旧值。
void _pushUndo(
  WidgetRef ref, {
  required String message,
  required PlanItem item,
  required PlanOccurrenceOverride? before,
  required String afterId,
}) {
  final FocusStore store = ref.read(focusStoreProvider);
  ref
      .read(scheduleUndoProvider.notifier)
      .push(
        ScheduleUndoCommand(
          message: message,
          undo: () async {
            if (before == null) {
              await store.savePlanItem(
                item,
                deleteOverrideIds: <String>[afterId],
              );
            } else {
              await store.savePlanItem(
                item,
                upsertOverrides: <PlanOccurrenceOverride>[before],
              );
            }
          },
        ),
      );
}

String _moveMessage(
  AppLocalizations l10n,
  PlanOccurrence occurrence,
  DateTime date,
  int? startMinute,
) {
  final bool dateChanged = !isSameDate(date, occurrence.date);
  if (startMinute == null) {
    return dateChanged
        ? l10n.scheduleUndoMovedToDate(date)
        : l10n.scheduleUndoRescheduled;
  }
  final String time =
      '${(startMinute ~/ 60).toString().padLeft(2, '0')}:'
      '${(startMinute % 60).toString().padLeft(2, '0')}';
  if (!dateChanged) return l10n.scheduleUndoChangedTime(time);
  return l10n.scheduleUndoMovedToDateTime(date, time);
}

/// 编辑器里的一份草稿（已归一化：标题/备注去空格、时长已钳制）。
class ScheduleEntryDraft {
  const ScheduleEntryDraft({
    required this.title,
    required this.notes,
    required this.tagId,
    required this.flexible,
    required this.date,
    required this.startMinute,
    required this.durationMinutes,
    required this.recurrence,
    required this.reminderMinutesBefore,
  });

  final String title;
  final String notes;
  final String? tagId;
  final bool flexible;
  final DateTime date;
  final int startMinute;
  final int durationMinutes;
  final RecurrenceRule recurrence;

  /// null=按类型回退；-1=关闭；0=开始时；5/10/15=提前。
  final int? reminderMinutesBefore;
}

/// 新建或编辑：按作用范围写入。
Future<void> saveScheduleEntry(
  WidgetRef ref, {
  PlanOccurrence? occurrence,
  required ScheduleEntryDraft draft,
  ScheduleApplyScope scope = ScheduleApplyScope.all,
}) async {
  final DateTime now = ref.read(clockProvider)();
  final String stamp = now.toUtc().toIso8601String();
  final FocusStore store = ref.read(focusStoreProvider);
  final int? startMinute = draft.flexible ? null : draft.startMinute;
  final String? title = draft.title.trim().isEmpty ? null : draft.title.trim();
  final String? notes = draft.notes.trim().isEmpty ? null : draft.notes.trim();
  final DateTime day = dateOnly(draft.date);

  if (occurrence == null) {
    final PlanItem item = PlanItem(
      id: 'item-${now.microsecondsSinceEpoch}',
      title: title,
      notes: notes,
      tagId: draft.tagId,
      startDate: dateKey(day),
      startMinute: startMinute,
      durationMinutes: draft.durationMinutes,
      recurrence: draft.recurrence,
      reminderMinutesBefore: draft.reminderMinutesBefore,
      createdAt: stamp,
    );
    await store.savePlanItem(item);
    ref
        .read(scheduleUndoProvider.notifier)
        .push(
          ScheduleUndoCommand(
            message: _l10n(ref).scheduleUndoCreated(
              item.displayTitle(null, fallback: _l10n(ref).scheduleUntitled),
            ),
            undo: () => store.deletePlanItem(item.id),
          ),
        );
    return;
  }

  final PlanItem item = occurrence.item;
  final List<PlanOccurrenceOverride> overrides = _overrides(ref);

  if (!item.repeats || scope == ScheduleApplyScope.all) {
    final DateTime? anchor = tryParseDateKey(item.startDate);
    final int delta = daysBetween(occurrence.date, day);
    final String nextStartDate = anchor == null
        ? dateKey(day)
        : dateKey(addDays(anchor, delta));

    final PlanItem next = item.copyWith(
      title: title ?? item.title,
      clearTitle: title == null,
      notes: notes ?? item.notes,
      clearNotes: notes == null,
      tagId: draft.tagId,
      clearTagId: draft.tagId == null,
      startDate: nextStartDate,
      startMinute: startMinute,
      clearStartMinute: startMinute == null,
      durationMinutes: draft.durationMinutes,
      recurrence: draft.recurrence,
      reminderMinutesBefore: draft.reminderMinutesBefore,
      clearReminderMinutesBefore: draft.reminderMinutesBefore == null,
    );

    final OverrideCleanup cleanup = cleanSeriesOverrides(
      overrides: overrides,
      itemId: item.id,
      stamp: stamp,
    );
    final List<PlanOccurrenceOverride> touched = <PlanOccurrenceOverride>[
      for (final PlanOccurrenceOverride override in overrides)
        if (override.itemId == item.id && hasTimingOverride(override)) override,
    ];
    await store.savePlanItem(
      next,
      upsertOverrides: cleanup.upserts,
      deleteOverrideIds: cleanup.deletes,
    );
    ref
        .read(scheduleUndoProvider.notifier)
        .push(
          ScheduleUndoCommand(
            message: _l10n(ref).scheduleUndoSaved,
            undo: () async {
              await store.savePlanItem(item, upsertOverrides: touched);
            },
          ),
        );
    return;
  }

  if (scope == ScheduleApplyScope.single) {
    final PlanOccurrenceOverride? before = occurrence.override;
    PlanOccurrenceOverride next =
        (before ??
                PlanOccurrenceOverride(
                  itemId: item.id,
                  originalDate: occurrence.originalDateKey,
                  updatedAt: stamp,
                ))
            .copyWith(updatedAt: stamp);
    next = isSameDate(day, occurrence.originalDate)
        ? next.copyWith(clearScheduledDate: true)
        : next.copyWith(scheduledDate: dateKey(day));
    next = next.copyWith(
      startMinute: startMinute ?? -1,
      durationMinutes: draft.durationMinutes,
      title: title,
      clearTitle: title == null,
      reminderMinutesBefore: draft.reminderMinutesBefore,
      clearReminderMinutesBefore: draft.reminderMinutesBefore == null,
    );
    await store.savePlanItem(
      item,
      upsertOverrides: <PlanOccurrenceOverride>[next],
    );
    _pushUndo(
      ref,
      message: _l10n(ref).scheduleUndoSavedThis,
      item: item,
      before: before,
      afterId: next.id,
    );
    return;
  }

  final PlanItemSplit? split = splitPlanItemAt(
    item: item,
    splitDate: occurrence.originalDate,
    newItemId: 'item-${now.microsecondsSinceEpoch}',
    stamp: stamp,
    startMinute: startMinute,
    durationMinutes: draft.durationMinutes,
    scheduledDate: day,
    overrides: overrides,
  );
  if (split == null) {
    await saveScheduleEntry(
      ref,
      occurrence: occurrence,
      draft: draft,
      scope: ScheduleApplyScope.all,
    );
    return;
  }

  final PlanItem newItem = split.newItem.copyWith(
    title: title ?? split.newItem.title,
    clearTitle: title == null,
    notes: notes ?? split.newItem.notes,
    clearNotes: notes == null,
    tagId: draft.tagId,
    clearTagId: draft.tagId == null,
    recurrence: draft.recurrence,
    reminderMinutesBefore: draft.reminderMinutesBefore,
    clearReminderMinutesBefore: draft.reminderMinutesBefore == null,
  );
  final List<PlanOccurrenceOverride> migrated = <PlanOccurrenceOverride>[
    for (final PlanOccurrenceOverride override in split.upsertOverrides)
      override.copyWith(
        clearTitle: true,
        clearStartMinute: true,
        clearDurationMinutes: true,
        clearTagId: true,
        clearReminderMinutesBefore: true,
        updatedAt: stamp,
      ),
  ];
  final List<PlanOccurrenceOverride> before = <PlanOccurrenceOverride>[
    for (final PlanOccurrenceOverride override in overrides)
      if (override.itemId == item.id) override,
  ];
  await store.splitPlanItem(
    updatedOld: split.updatedOld,
    newItem: newItem,
    upsertOverrides: migrated,
    deleteOverrideIds: split.deleteOverrideIds,
  );
  ref
      .read(scheduleUndoProvider.notifier)
      .push(
        ScheduleUndoCommand(
          message: _l10n(ref).scheduleUndoSplitSaved,
          undo: () async {
            await store.deletePlanItem(newItem.id);
            await store.savePlanItem(item, upsertOverrides: before);
          },
        ),
      );
}

/// 删除：单次写 deletedAt，系列级直接删条目。
Future<void> deleteScheduleEntry(
  WidgetRef ref,
  PlanOccurrence occurrence, {
  required ScheduleApplyScope scope,
}) async {
  final DateTime now = ref.read(clockProvider)();
  final String stamp = now.toUtc().toIso8601String();
  final FocusStore store = ref.read(focusStoreProvider);
  final PlanItem item = occurrence.item;
  final List<PlanOccurrenceOverride> overrides = _overrides(ref);

  if (scope == ScheduleApplyScope.single && item.repeats) {
    final PlanOccurrenceOverride? before = occurrence.override;
    final PlanOccurrenceOverride next =
        (before ??
                PlanOccurrenceOverride(
                  itemId: item.id,
                  originalDate: occurrence.originalDateKey,
                  updatedAt: stamp,
                ))
            .copyWith(deletedAt: stamp, updatedAt: stamp);
    await store.savePlanItem(
      item,
      upsertOverrides: <PlanOccurrenceOverride>[next],
    );
    _pushUndo(
      ref,
      message: _l10n(ref).scheduleUndoDeletedThis,
      item: item,
      before: before,
      afterId: next.id,
    );
    return;
  }

  final List<PlanOccurrenceOverride> before = <PlanOccurrenceOverride>[
    for (final PlanOccurrenceOverride override in overrides)
      if (override.itemId == item.id) override,
  ];

  if (scope == ScheduleApplyScope.thisAndFuture && item.repeats) {
    final PlanItemSplit? split = splitPlanItemAt(
      item: item,
      splitDate: occurrence.originalDate,
      newItemId: 'item-${now.microsecondsSinceEpoch}',
      stamp: stamp,
      overrides: overrides,
    );
    if (split != null) {
      await store.savePlanItem(
        split.updatedOld,
        deleteOverrideIds: split.deleteOverrideIds,
      );
      ref
          .read(scheduleUndoProvider.notifier)
          .push(
            ScheduleUndoCommand(
              message: _l10n(ref).scheduleUndoDeletedThisAndFuture,
              undo: () => store.savePlanItem(item, upsertOverrides: before),
            ),
          );
      return;
    }
  }

  await store.deletePlanItem(item.id);
  ref
      .read(scheduleUndoProvider.notifier)
      .push(
        ScheduleUndoCommand(
          message: _l10n(ref).scheduleUndoDeletedSeries,
          undo: () => store.savePlanItem(item, upsertOverrides: before),
        ),
      );
}
