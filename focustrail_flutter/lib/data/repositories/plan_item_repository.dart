import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/recurrence_rule.dart';

/// 日程条目仓库（drift）。排序：startDate → startMinute → createdAt。
class PlanItemRepository {
  PlanItemRepository(this._db);

  final AppDatabase _db;

  Stream<List<PlanItem>> watchAll() => _ordered().watch().map(_toModels);

  Future<List<PlanItem>> getAll() async {
    final List<PlanItemRow> rows = await _ordered().get();
    return rows.map(_toModel).toList(growable: false);
  }

  SimpleSelectStatement<$PlanItemsTable, PlanItemRow> _ordered() =>
      _db.select(_db.planItems)
        ..orderBy(<OrderClauseGenerator<$PlanItemsTable>>[
          (t) => OrderingTerm(expression: t.startDate),
          (t) => OrderingTerm(expression: t.startMinute),
          (t) => OrderingTerm(expression: t.createdAt),
        ]);

  Future<void> upsert(PlanItem item) =>
      _db.into(_db.planItems).insertOnConflictUpdate(_toCompanion(item));

  Future<void> upsertAll(List<PlanItem> items) async {
    if (items.isEmpty) return;
    await _db.batch((Batch batch) {
      batch.insertAllOnConflictUpdate(
        _db.planItems,
        items.map(_toCompanion).toList(growable: false),
      );
    });
  }

  Future<void> deleteById(String id) =>
      (_db.delete(_db.planItems)..where((t) => t.id.equals(id))).go();

  /// 标签被删除 / 归档时，把条目回退到 [fallbackTagId]。
  Future<void> reassignTag(String fromTagId, String fallbackTagId) =>
      (_db.update(_db.planItems)..where((t) => t.tagId.equals(fromTagId)))
          .write(PlanItemsCompanion(tagId: Value<String>(fallbackTagId)));

  Future<bool> hasItemsWithTag(String tagId) async {
    final PlanItemRow? row =
        await (_db.select(_db.planItems)
              ..where((t) => t.tagId.equals(tagId))
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  List<PlanItem> _toModels(List<PlanItemRow> rows) =>
      rows.map(_toModel).toList(growable: false);

  PlanItem _toModel(PlanItemRow row) => PlanItem(
    id: row.id,
    title: row.title,
    notes: row.notes,
    tagId: row.tagId,
    startDate: row.startDate,
    startMinute: row.startMinute,
    durationMinutes: row.durationMinutes,
    recurrence: RecurrenceRule(
      frequency: RecurrenceFrequency.fromWire(row.repeatFrequency),
      weekdays: _parseWeekdays(row.repeatWeekdays),
      endDate: row.endDate,
    ),
    reminderMinutesBefore: row.reminderMinutesBefore,
    enabled: row.enabled,
    createdAt: row.createdAt,
  );

  PlanItemsCompanion _toCompanion(PlanItem item) => PlanItemsCompanion.insert(
    id: item.id,
    startDate: item.startDate,
    durationMinutes: item.durationMinutes,
    createdAt: item.createdAt,
    title: Value<String?>(item.title),
    notes: Value<String?>(item.notes),
    tagId: Value<String?>(item.tagId),
    startMinute: Value<int?>(item.startMinute),
    repeatFrequency: Value<String>(item.recurrence.frequency.wire),
    repeatWeekdays: Value<String>(item.recurrence.weekdays.join(',')),
    endDate: Value<String?>(item.recurrence.endDate),
    reminderMinutesBefore: Value<int?>(item.reminderMinutesBefore),
    enabled: Value<bool>(item.enabled),
  );

  static List<int> _parseWeekdays(String raw) {
    if (raw.trim().isEmpty) return const <int>[];
    final List<int> days = <int>[];
    for (final String part in raw.split(',')) {
      final int? value = int.tryParse(part.trim());
      if (value != null) days.add(value);
    }
    return days;
  }
}
