import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/aspiration.dart';
import 'package:focustrail_flutter/domain/services/aspiration_store.dart';

/// 心愿仓库（`aspirations`，schema v14）。
class AspirationRepository implements AspirationStore {
  AspirationRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Aspiration>> watchAll() => _ordered().watch().map(_toModels);

  @override
  Future<List<Aspiration>> getAll() async {
    final List<AspirationRow> rows = await _ordered().get();
    return rows.map(_toModel).toList(growable: false);
  }

  SimpleSelectStatement<$AspirationsTable, AspirationRow> _ordered() =>
      _db.select(_db.aspirations)
        ..orderBy(<OrderClauseGenerator<$AspirationsTable>>[
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]);

  @override
  Future<void> upsert(Aspiration aspiration) => _db
      .into(_db.aspirations)
      .insertOnConflictUpdate(_toCompanion(aspiration));

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.aspirations)..where((t) => t.id.equals(id))).go();

  Future<void> clear() => _db.delete(_db.aspirations).go();

  List<Aspiration> _toModels(List<AspirationRow> rows) =>
      rows.map(_toModel).toList(growable: false);

  Aspiration _toModel(AspirationRow row) => Aspiration(
    id: row.id,
    kind: AspirationKind.fromWire(row.kind),
    title: row.title,
    placeId: row.placeId,
    countryCode: row.countryCode,
    lat: row.lat,
    lng: row.lng,
    utcOffsetMinutes: row.utcOffsetMinutes,
    note: row.note,
    targetDate: row.targetDate,
    targetKm: row.targetKm,
    targetFocusMinutes: row.targetFocusMinutes,
    baselineKm: row.baselineKm,
    baselineFocusMinutes: row.baselineFocusMinutes,
    status: AspirationStatus.fromWire(row.status),
    achievedAt: row.achievedAt,
    photoPath: row.photoPath,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );

  AspirationsCompanion _toCompanion(Aspiration a) =>
      AspirationsCompanion.insert(
        id: a.id,
        kind: a.kind.wire,
        title: a.title,
        placeId: Value<String?>(a.placeId),
        countryCode: Value<String?>(a.countryCode),
        lat: Value<double?>(a.lat),
        lng: Value<double?>(a.lng),
        utcOffsetMinutes: Value<int?>(a.utcOffsetMinutes),
        note: Value<String?>(a.note),
        targetDate: Value<String?>(a.targetDate),
        targetKm: Value<double?>(a.targetKm),
        targetFocusMinutes: Value<int?>(a.targetFocusMinutes),
        baselineKm: Value<double>(a.baselineKm),
        baselineFocusMinutes: Value<double>(a.baselineFocusMinutes),
        status: Value<String>(a.status.wire),
        achievedAt: Value<String?>(a.achievedAt),
        photoPath: Value<String?>(a.photoPath),
        createdAt: a.createdAt,
        updatedAt: a.updatedAt,
      );
}
