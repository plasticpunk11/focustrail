import '../models/focus_session.dart';
import '../models/plan_item.dart';
import '../models/plan_occurrence.dart';
import '../models/plan_occurrence_override.dart';
import '../models/schedule_date.dart';
import 'occurrence_key.dart';

/// 将重复规则展开为具体日期实例，并合并单次例外。
///
/// 纯 Dart、无 IO，便于对跨周/跨月、改期和重复规则做确定性测试。
class PlanOccurrenceExpander {
  const PlanOccurrenceExpander();

  /// 展开实际日期落在 [start]（含）至 [end]（不含）内的实例。
  ///
  /// 除原日期位于窗口内的系列项外，也会加入从窗口外改期进入窗口的实例。
  List<PlanOccurrence> expand({
    required List<PlanItem> items,
    required List<PlanOccurrenceOverride> overrides,
    required DateTime start,
    required DateTime end,
    List<FocusSession> sessions = const <FocusSession>[],
  }) {
    final DateTime rangeStart = dateOnly(start);
    final DateTime rangeEnd = dateOnly(end);
    if (!rangeEnd.isAfter(rangeStart)) return const <PlanOccurrence>[];

    final Map<String, PlanOccurrenceOverride> overrideByKey =
        <String, PlanOccurrenceOverride>{
          for (final PlanOccurrenceOverride o in overrides) o.id: o,
        };
    final Map<String, double> secondsByOccurrence = <String, double>{};
    for (final FocusSession session in sessions) {
      final String? id = session.planOccurrenceId;
      if (id == null || id.isEmpty) continue;
      secondsByOccurrence.update(
        id,
        (double value) => value + session.effectiveSeconds,
        ifAbsent: () => session.effectiveSeconds,
      );
    }

    final Map<String, PlanItem> itemById = <String, PlanItem>{
      for (final PlanItem item in items) item.id: item,
    };
    final Map<String, PlanOccurrence> result = <String, PlanOccurrence>{};

    for (final PlanItem item in items) {
      if (!item.enabled) continue;
      final DateTime? anchor = tryParseDateKey(item.startDate);
      if (anchor == null) continue;
      for (
        DateTime original = rangeStart;
        original.isBefore(rangeEnd);
        original = addDays(original, 1)
      ) {
        if (!item.recurrence.occursOn(original, anchor)) continue;
        final String key = occurrenceKey(
          itemId: item.id,
          date: dateKey(original),
        );
        final PlanOccurrenceOverride? override = overrideByKey[key];
        if (override?.isDeleted == true) continue;
        final DateTime scheduled =
            tryParseDateKey(override?.scheduledDate) ?? original;
        if (!scheduled.isBefore(rangeStart) && scheduled.isBefore(rangeEnd)) {
          result[key] = PlanOccurrence(
            item: item,
            originalDate: original,
            date: scheduled,
            override: override,
            actualSeconds: secondsByOccurrence[key] ?? 0,
          );
        }
      }
    }

    // 从其他日期改期进入窗口的例外，其原日期可能不在窗口内。
    for (final PlanOccurrenceOverride override in overrides) {
      if (override.isDeleted) continue;
      final DateTime? scheduled = tryParseDateKey(override.scheduledDate);
      if (scheduled == null ||
          scheduled.isBefore(rangeStart) ||
          !scheduled.isBefore(rangeEnd)) {
        continue;
      }
      final PlanItem? item = itemById[override.itemId];
      final DateTime? original = tryParseDateKey(override.originalDate);
      if (item == null || original == null || !item.enabled) continue;
      result.putIfAbsent(
        override.id,
        () => PlanOccurrence(
          item: item,
          originalDate: original,
          date: scheduled,
          override: override,
          actualSeconds: secondsByOccurrence[override.id] ?? 0,
        ),
      );
    }

    final List<PlanOccurrence> occurrences = result.values.toList();
    occurrences.sort((PlanOccurrence a, PlanOccurrence b) {
      final int byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      final int aStart = a.startMinute ?? 100000;
      final int bStart = b.startMinute ?? 100000;
      final int byTime = aStart.compareTo(bStart);
      if (byTime != 0) return byTime;
      return a.originalDateKey.compareTo(b.originalDateKey);
    });
    return occurrences;
  }

  List<PlanOccurrence> forDate({
    required List<PlanItem> items,
    required List<PlanOccurrenceOverride> overrides,
    required DateTime date,
    List<FocusSession> sessions = const <FocusSession>[],
  }) {
    final DateTime day = dateOnly(date);
    return expand(
      items: items,
      overrides: overrides,
      start: day,
      end: addDays(day, 1),
      sessions: sessions,
    );
  }
}
