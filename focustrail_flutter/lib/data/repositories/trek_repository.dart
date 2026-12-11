import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';

/// 徒步记录仓库（drift 之上的薄封装）。
class TrekRepository {
  TrekRepository(this._db);

  final AppDatabase _db;

  Stream<List<Trek>> watchAll() =>
      (_db.select(_db.treks)..orderBy(<OrderClauseGenerator<$TreksTable>>[
            (t) =>
                OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
          ]))
          .watch()
          .map(_toModels);

  Stream<Trek?> watchActive() {
    return (_db.select(_db.treks)
          ..where((t) => t.status.equals(TrekStatus.active.wire))
          ..limit(1))
        .watchSingleOrNull()
        .map((TrekRow? row) => row == null ? null : _toModel(row));
  }

  Future<List<Trek>> getAll() async {
    final List<TrekRow> rows = await _db.select(_db.treks).get();
    return rows.map(_toModel).toList(growable: false);
  }

  Future<Trek?> findActive() async {
    final TrekRow? row =
        await (_db.select(_db.treks)
              ..where((t) => t.status.equals(TrekStatus.active.wire))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  Future<Trek?> findForRoute(
    String routeId, {
    Set<TrekStatus> statuses = const <TrekStatus>{
      TrekStatus.active,
      TrekStatus.paused,
    },
  }) async {
    final TrekRow? row =
        await (_db.select(_db.treks)
              ..where(
                (t) =>
                    t.routeId.equals(routeId) &
                    t.status.isIn(
                      statuses.map((TrekStatus s) => s.wire).toList(),
                    ),
              )
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  Future<List<Trek>> findByStatuses(Set<TrekStatus> statuses) async {
    final List<TrekRow> rows =
        await (_db.select(_db.treks)..where(
              (t) => t.status.isIn(
                statuses.map((TrekStatus s) => s.wire).toList(),
              ),
            ))
            .get();
    return rows.map(_toModel).toList(growable: false);
  }

  Future<void> insert(Trek trek) =>
      _db.into(_db.treks).insert(_toCompanion(trek));

  Future<void> insertAll(List<Trek> treks) async {
    if (treks.isEmpty) return;
    await _db.batch((Batch batch) {
      batch.insertAll(_db.treks, treks.map(_toCompanion).toList());
    });
  }

  Future<void> upsert(Trek trek) =>
      _db.into(_db.treks).insertOnConflictUpdate(_toCompanion(trek));

  /// 用给定集合对齐整表：upsert 变更行 + 删除集合外行。
  ///
  /// 旧实现「先全删再插入」会短暂制造空表窗口，且与并发结算交错时可能覆盖
  /// 另一条 trek 的新里程；这里不再有删除窗口。
  Future<void> replaceAll(List<Trek> treks) async {
    await _db.transaction(() async {
      if (treks.isNotEmpty) {
        await _db.batch((Batch batch) {
          batch.insertAll(
            _db.treks,
            treks.map(_toCompanion).toList(),
            mode: InsertMode.insertOrReplace,
          );
        });
      }
      final List<String> ids = treks
          .map((Trek t) => t.id)
          .toList(growable: false);
      await (_db.delete(_db.treks)..where((t) => t.id.isNotIn(ids))).go();
    });
  }

  Future<void> clear() => _db.delete(_db.treks).go();

  List<Trek> _toModels(List<TrekRow> rows) =>
      rows.map(_toModel).toList(growable: false);

  Trek _toModel(TrekRow row) => Trek(
    id: row.id,
    routeId: row.routeId,
    // 未知状态按 paused 处理（可恢复），不让一行脏数据废掉整张列表。
    status: TrekStatus.fromWireOrNull(row.status) ?? TrekStatus.paused,
    walkedMeters: row.walkedMeters,
    focusSecondsTotal: row.focusSecondsTotal,
    distractionCount: row.distractionCount,
    abandonCount: row.abandonCount,
    startedAt: row.startedAt,
    updatedAt: row.updatedAt,
    finishedAt: row.finishedAt,
    hitMilestoneIndices: (jsonDecode(row.hitMilestoneIndices) as List<dynamic>)
        .map((dynamic e) => e as int)
        .toList(growable: false),
  );

  TreksCompanion _toCompanion(Trek trek) => TreksCompanion.insert(
    id: trek.id,
    routeId: trek.routeId,
    status: trek.status.wire,
    walkedMeters: trek.walkedMeters,
    focusSecondsTotal: trek.focusSecondsTotal,
    distractionCount: trek.distractionCount,
    abandonCount: trek.abandonCount,
    startedAt: trek.startedAt,
    updatedAt: trek.updatedAt,
    finishedAt: Value<String?>(trek.finishedAt),
    hitMilestoneIndices: Value<String>(jsonEncode(trek.hitMilestoneIndices)),
  );
}
