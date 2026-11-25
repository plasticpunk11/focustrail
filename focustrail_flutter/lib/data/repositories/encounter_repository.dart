import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/encounter.dart';

/// 已解锁奇遇仓库。
class EncounterRepository {
  EncounterRepository(this._db);

  final AppDatabase _db;

  Stream<List<UnlockedEncounter>> watchAll() =>
      (_db.select(
            _db.unlockedEncounters,
          )..orderBy(<OrderClauseGenerator<$UnlockedEncountersTable>>[
            (t) =>
                OrderingTerm(expression: t.obtainedAt, mode: OrderingMode.desc),
          ]))
          .watch()
          .map(_toModels);

  Future<List<UnlockedEncounter>> getAll() async {
    final List<UnlockedEncounterRow> rows =
        await (_db.select(_db.unlockedEncounters)
              ..orderBy(<OrderClauseGenerator<$UnlockedEncountersTable>>[
                (t) => OrderingTerm(
                  expression: t.obtainedAt,
                  mode: OrderingMode.desc,
                ),
              ]))
            .get();
    return rows.map(_toModel).toList(growable: false);
  }

  Future<void> insert(UnlockedEncounter encounter) => _db
      .into(_db.unlockedEncounters)
      .insertOnConflictUpdate(_toCompanion(encounter));

  Future<void> insertAll(List<UnlockedEncounter> encounters) async {
    if (encounters.isEmpty) return;
    await _db.batch((Batch batch) {
      batch.insertAll(
        _db.unlockedEncounters,
        encounters.map(_toCompanion).toList(),
      );
    });
  }

  Future<void> replaceAll(List<UnlockedEncounter> encounters) async {
    await _db.transaction(() async {
      await _db.delete(_db.unlockedEncounters).go();
      await insertAll(encounters);
    });
  }

  Future<void> clear() => _db.delete(_db.unlockedEncounters).go();

  List<UnlockedEncounter> _toModels(List<UnlockedEncounterRow> rows) =>
      rows.map(_toModel).toList(growable: false);

  UnlockedEncounter _toModel(UnlockedEncounterRow row) => UnlockedEncounter(
    encounterId: row.encounterId,
    routeId: row.routeId,
    obtainedAt: row.obtainedAt,
    focusSecondsAtUnlock: row.focusSecondsAtUnlock,
  );

  UnlockedEncountersCompanion _toCompanion(UnlockedEncounter e) =>
      UnlockedEncountersCompanion.insert(
        encounterId: e.encounterId,
        routeId: e.routeId,
        obtainedAt: e.obtainedAt,
        focusSecondsAtUnlock: e.focusSecondsAtUnlock,
      );
}
