import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';

/// 解锁状态仓库（已解锁路线 + 已获得纪念品）。
class UnlockRepository {
  UnlockRepository(this._db);

  final AppDatabase _db;

  Stream<Set<String>> watchRouteIds() =>
      (_db.select(_db.unlockedRoutes)
            ..orderBy(<OrderClauseGenerator<$UnlockedRoutesTable>>[
              (t) => OrderingTerm(expression: t.routeId),
            ]))
          .watch()
          .map(
            (List<UnlockedRouteRow> rows) =>
                rows.map((UnlockedRouteRow r) => r.routeId).toSet(),
          );

  Stream<Set<String>> watchSouvenirIds() =>
      (_db.select(_db.souvenirs)
            ..orderBy(<OrderClauseGenerator<$SouvenirsTable>>[
              (t) => OrderingTerm(expression: t.souvenirId),
            ]))
          .watch()
          .map(
            (List<SouvenirRow> rows) =>
                rows.map((SouvenirRow r) => r.souvenirId).toSet(),
          );

  Future<Set<String>> getRouteIds() async {
    final List<UnlockedRouteRow> rows = await _db
        .select(_db.unlockedRoutes)
        .get();
    return rows.map((UnlockedRouteRow r) => r.routeId).toSet();
  }

  Future<Set<String>> getSouvenirIds() async {
    final List<SouvenirRow> rows = await _db.select(_db.souvenirs).get();
    return rows.map((SouvenirRow r) => r.souvenirId).toSet();
  }

  Future<void> addRouteIds(Iterable<String> routeIds) async {
    final List<String> ids = routeIds.toList(growable: false);
    if (ids.isEmpty) return;
    await _db.batch((Batch batch) {
      batch.insertAll(
        _db.unlockedRoutes,
        ids
            .map((String id) => UnlockedRoutesCompanion.insert(routeId: id))
            .toList(),
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  Future<void> addSouvenirIds(Iterable<String> souvenirIds) async {
    final List<String> ids = souvenirIds.toList(growable: false);
    if (ids.isEmpty) return;
    await _db.batch((Batch batch) {
      batch.insertAll(
        _db.souvenirs,
        ids
            .map((String id) => SouvenirsCompanion.insert(souvenirId: id))
            .toList(),
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  Future<void> replaceRouteIds(Iterable<String> routeIds) async {
    await _db.transaction(() async {
      await _db.delete(_db.unlockedRoutes).go();
      await addRouteIds(routeIds);
    });
  }

  Future<void> replaceSouvenirIds(Iterable<String> souvenirIds) async {
    await _db.transaction(() async {
      await _db.delete(_db.souvenirs).go();
      await addSouvenirIds(souvenirIds);
    });
  }

  Future<void> clear() async {
    await _db.transaction(() async {
      await _db.delete(_db.unlockedRoutes).go();
      await _db.delete(_db.souvenirs).go();
    });
  }
}
