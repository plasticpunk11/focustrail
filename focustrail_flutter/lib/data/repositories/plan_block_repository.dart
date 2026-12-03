import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/plan_block.dart';

/// 课表条目仓库（drift）。排序：weekday → startMinute → createdAt。
class PlanBlockRepository {
  PlanBlockRepository(this._db);

  final AppDatabase _db;

  Stream<List<PlanBlock>> watchAll() => (_ordered().watch()).map(_toModels);

  Future<List<PlanBlock>> getAll() async {
    final List<PlanBlockRow> rows = await _ordered().get();
    return rows.map(_toModel).toList(growable: false);
  }

  SimpleSelectStatement<$PlanBlocksTable, PlanBlockRow> _ordered() =>
      _db.select(_db.planBlocks)
        ..orderBy(<OrderClauseGenerator<$PlanBlocksTable>>[
          (t) => OrderingTerm(expression: t.weekday),
          (t) => OrderingTerm(expression: t.startMinute),
          (t) => OrderingTerm(expression: t.createdAt),
        ]);

  Future<void> upsert(PlanBlock block) =>
      _db.into(_db.planBlocks).insertOnConflictUpdate(_toCompanion(block));

  Future<void> upsertAll(List<PlanBlock> blocks) async {
    if (blocks.isEmpty) return;
    await _db.batch((Batch batch) {
      batch.insertAllOnConflictUpdate(
        _db.planBlocks,
        blocks.map(_toCompanion).toList(growable: false),
      );
    });
  }

  Future<void> deleteById(String id) =>
      (_db.delete(_db.planBlocks)..where((t) => t.id.equals(id))).go();

  /// 整组删除。
  Future<void> deleteByGroupId(String groupId) =>
      (_db.delete(_db.planBlocks)..where((t) => t.groupId.equals(groupId))).go();

  /// 整组改：事务内删旧插新。
  Future<void> replaceGroup(String groupId, List<PlanBlock> blocks) async {
    await _db.transaction(() async {
      await deleteByGroupId(groupId);
      if (blocks.isNotEmpty) {
        await _db.batch((Batch batch) {
          batch.insertAll(
            _db.planBlocks,
            blocks.map(_toCompanion).toList(growable: false),
          );
        });
      }
    });
  }

  /// 删标签时把相关条目 tagId 置 null（条目保留）。
  Future<void> clearTag(String tagId) => (_db.update(
    _db.planBlocks,
  )..where((t) => t.tagId.equals(tagId))).write(
    const PlanBlocksCompanion(tagId: Value<String?>(null)),
  );

  List<PlanBlock> _toModels(List<PlanBlockRow> rows) =>
      rows.map(_toModel).toList(growable: false);

  PlanBlock _toModel(PlanBlockRow row) => PlanBlock(
    id: row.id,
    kind: PlanBlockKind.fromWire(row.kind),
    weekday: row.weekday,
    startMinute: row.startMinute,
    durationMinutes: row.durationMinutes,
    tagId: row.tagId,
    groupId: row.groupId,
    enabled: row.enabled,
    createdAt: row.createdAt,
    done: row.done,
  );

  PlanBlocksCompanion _toCompanion(PlanBlock b) => PlanBlocksCompanion.insert(
    id: b.id,
    weekday: b.weekday,
    durationMinutes: b.durationMinutes,
    createdAt: b.createdAt,
    kind: Value<String>(b.kind.wire),
    startMinute: Value<int?>(b.startMinute),
    tagId: Value<String?>(b.tagId),
    groupId: Value<String?>(b.groupId),
    enabled: Value<bool>(b.enabled),
    done: Value<bool>(b.done),
  );
}