import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';

/// 解锁状态仓库（已解锁付费路线）。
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

  Future<Set<String>> getRouteIds() async {
    final List<UnlockedRouteRow> rows = await _db
        .select(_db.unlockedRoutes)
        .get();
    return rows.map((UnlockedRouteRow r) => r.routeId).toSet();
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

  Future<void> replaceRouteIds(Iterable<String> routeIds) async {
    await _db.transaction(() async {
      await _db.delete(_db.unlockedRoutes).go();
      await addRouteIds(routeIds);
    });
  }

  Future<void> clear() async {
    await _db.delete(_db.unlockedRoutes).go();
  }
}
