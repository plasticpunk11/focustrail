import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/future_letter.dart';
import 'package:focustrail_flutter/domain/services/future_letter_store.dart';

/// 未来信仓库（`future_letters`，schema v14）。
class FutureLetterRepository implements FutureLetterStore {
  FutureLetterRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<FutureLetter>> watchAll() => _ordered().watch().map(_toModels);

  @override
  Future<List<FutureLetter>> getAll() async {
    final List<FutureLetterRow> rows = await _ordered().get();
    return rows.map(_toModel).toList(growable: false);
  }

  SimpleSelectStatement<$FutureLettersTable, FutureLetterRow> _ordered() =>
      _db.select(_db.futureLetters)
        ..orderBy(<OrderClauseGenerator<$FutureLettersTable>>[
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]);

  @override
  Future<void> upsert(FutureLetter letter) =>
      _db.into(_db.futureLetters).insertOnConflictUpdate(_toCompanion(letter));

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.futureLetters)..where((t) => t.id.equals(id))).go();

  Future<void> clear() => _db.delete(_db.futureLetters).go();

  List<FutureLetter> _toModels(List<FutureLetterRow> rows) =>
      rows.map(_toModel).toList(growable: false);

  FutureLetter _toModel(FutureLetterRow row) => FutureLetter(
    id: row.id,
    aspirationId: row.aspirationId,
    routeId: row.routeId,
    body: row.body,
    createdAt: row.createdAt,
    deliverAt: row.deliverAt,
    openedAt: row.openedAt,
  );

  FutureLettersCompanion _toCompanion(FutureLetter l) =>
      FutureLettersCompanion.insert(
        id: l.id,
        aspirationId: Value<String?>(l.aspirationId),
        routeId: Value<String?>(l.routeId),
        body: l.body,
        createdAt: l.createdAt,
        deliverAt: Value<String?>(l.deliverAt),
        openedAt: Value<String?>(l.openedAt),
      );
}
