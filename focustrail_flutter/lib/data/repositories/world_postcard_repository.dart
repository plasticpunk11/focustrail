import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/world_postcard_record.dart';
import 'package:focustrail_flutter/domain/services/world_postcard_store.dart';

/// 世界明信片记录仓库（`world_postcards`，schema v14）。
class WorldPostcardRepository implements WorldPostcardStore {
  WorldPostcardRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<WorldPostcardRecord>> watchAll() =>
      _ordered().watch().map(_toModels);

  @override
  Future<List<WorldPostcardRecord>> getAll() async {
    final List<WorldPostcardRow> rows = await _ordered().get();
    return rows.map(_toModel).toList(growable: false);
  }

  SimpleSelectStatement<$WorldPostcardsTable, WorldPostcardRow> _ordered() =>
      _db.select(_db.worldPostcards)
        ..orderBy(<OrderClauseGenerator<$WorldPostcardsTable>>[
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]);

  @override
  Future<void> upsert(WorldPostcardRecord record) =>
      _db.into(_db.worldPostcards).insertOnConflictUpdate(_toCompanion(record));

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.worldPostcards)..where((t) => t.id.equals(id))).go();

  Future<void> clear() => _db.delete(_db.worldPostcards).go();

  List<WorldPostcardRecord> _toModels(List<WorldPostcardRow> rows) =>
      rows.map(_toModel).toList(growable: false);

  WorldPostcardRecord _toModel(WorldPostcardRow row) => WorldPostcardRecord(
    id: row.id,
    routeId: row.routeId,
    trekId: row.trekId,
    completionCount: row.completionCount,
    placeId: row.placeId,
    eventId: row.eventId,
    templateId: row.templateId,
    note: row.note,
    phraseId: row.phraseId,
    effectiveSeconds: row.effectiveSeconds,
    frontText: row.frontText,
    createdAt: row.createdAt,
    savedAt: row.savedAt,
  );

  WorldPostcardsCompanion _toCompanion(WorldPostcardRecord r) =>
      WorldPostcardsCompanion.insert(
        id: r.id,
        routeId: r.routeId,
        trekId: r.trekId,
        completionCount: r.completionCount,
        placeId: r.placeId,
        eventId: Value<String?>(r.eventId),
        templateId: Value<String?>(r.templateId),
        note: Value<String?>(r.note),
        phraseId: Value<String?>(r.phraseId),
        effectiveSeconds: Value<double>(r.effectiveSeconds),
        frontText: Value<String?>(r.frontText),
        createdAt: r.createdAt,
        savedAt: Value<String?>(r.savedAt),
      );
}
