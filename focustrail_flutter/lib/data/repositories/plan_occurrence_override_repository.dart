import 'package:drift/drift.dart';

import '../../domain/models/plan_occurrence_override.dart';
import '../../domain/services/plan_occurrence_store.dart';
import '../database/app_database.dart';

class PlanOccurrenceOverrideRepository implements PlanOccurrenceStore {
  PlanOccurrenceOverrideRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<PlanOccurrenceOverride>> watchAll() {
    final SimpleSelectStatement<
      $PlanOccurrenceOverridesTable,
      PlanOccurrenceOverrideRow
    >
    query = _db.select(_db.planOccurrenceOverrides)
      ..orderBy([
        (t) => OrderingTerm(expression: t.scheduledDate),
        (t) => OrderingTerm(expression: t.originalDate),
      ]);
    return query.watch().map(
      (List<PlanOccurrenceOverrideRow> rows) =>
          rows.map(_toDomain).toList(growable: false),
    );
  }

  Future<List<PlanOccurrenceOverride>> getAll() async {
    final List<PlanOccurrenceOverrideRow> rows =
        await _db.select(_db.planOccurrenceOverrides).get();
    return rows.map(_toDomain).toList(growable: false);
  }

  @override
  Future<void> upsert(PlanOccurrenceOverride override) {
    return _db
        .into(_db.planOccurrenceOverrides)
        .insertOnConflictUpdate(_toCompanion(override));
  }

  Future<void> upsertAll(List<PlanOccurrenceOverride> overrides) async {
    if (overrides.isEmpty) return;
    await _db.batch((Batch batch) {
      batch.insertAllOnConflictUpdate(
        _db.planOccurrenceOverrides,
        overrides.map(_toCompanion).toList(growable: false),
      );
    });
  }

  @override
  Future<void> delete(String itemId, String originalDate) {
    return (_db.delete(_db.planOccurrenceOverrides)..where(
          (t) =>
              t.itemId.equals(itemId) & t.originalDate.equals(originalDate),
        ))
        .go();
  }

  @override
  Future<void> deleteForItem(String itemId) {
    return (_db.delete(
      _db.planOccurrenceOverrides,
    )..where((t) => t.itemId.equals(itemId))).go();
  }

  @override
  Future<void> deleteAll() => _db.delete(_db.planOccurrenceOverrides).go();

  /// 标签被删除 / 归档时，把例外回退到 [fallbackTagId]。
  Future<void> reassignTag(String fromTagId, String fallbackTagId) =>
      (_db.update(_db.planOccurrenceOverrides)
            ..where((t) => t.tagId.equals(fromTagId)))
          .write(
            PlanOccurrenceOverridesCompanion(
              tagId: Value<String>(fallbackTagId),
            ),
          );

  Future<bool> hasOverridesWithTag(String tagId) async {
    final PlanOccurrenceOverrideRow? row =
        await (_db.select(_db.planOccurrenceOverrides)
              ..where((t) => t.tagId.equals(tagId))
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  PlanOccurrenceOverride _toDomain(PlanOccurrenceOverrideRow row) =>
      PlanOccurrenceOverride(
        itemId: row.itemId,
        originalDate: row.originalDate,
        scheduledDate: row.scheduledDate,
        startMinute: row.startMinute,
        durationMinutes: row.durationMinutes,
        title: row.title,
        tagId: row.tagId,
        reminderMinutesBefore: row.reminderMinutesBefore,
        skippedAt: row.skippedAt,
        completionOverride: row.completionOverride,
        completionChangedAt: row.completionChangedAt,
        deletedAt: row.deletedAt,
        updatedAt: row.updatedAt,
      );

  PlanOccurrenceOverridesCompanion _toCompanion(PlanOccurrenceOverride o) =>
      PlanOccurrenceOverridesCompanion.insert(
        itemId: o.itemId,
        originalDate: o.originalDate,
        scheduledDate: Value<String?>(o.scheduledDate),
        startMinute: Value<int?>(o.startMinute),
        durationMinutes: Value<int?>(o.durationMinutes),
        title: Value<String?>(o.title),
        tagId: Value<String?>(o.tagId),
        reminderMinutesBefore: Value<int?>(o.reminderMinutesBefore),
        skippedAt: Value<String?>(o.skippedAt),
        completionOverride: Value<bool?>(o.completionOverride),
        completionChangedAt: Value<String?>(o.completionChangedAt),
        deletedAt: Value<String?>(o.deletedAt),
        updatedAt: o.updatedAt,
      );
}
