import 'package:drift/drift.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';

/// 专注标签仓库。删除仅允许自定义标签。
class FocusTagRepository {
  FocusTagRepository(this._db);

  final AppDatabase _db;

  Stream<List<FocusTag>> watchAll() =>
      (_db.select(_db.focusTags)
            ..orderBy(<OrderClauseGenerator<$FocusTagsTable>>[
              (t) => OrderingTerm(expression: t.sortOrder),
              (t) => OrderingTerm(expression: t.id),
            ]))
          .watch()
          .map(_toModels);

  Future<List<FocusTag>> getAll() async {
    final List<FocusTagRow> rows =
        await (_db.select(_db.focusTags)
              ..orderBy(<OrderClauseGenerator<$FocusTagsTable>>[
                (t) => OrderingTerm(expression: t.sortOrder),
                (t) => OrderingTerm(expression: t.id),
              ]))
            .get();
    return rows.map(_toModel).toList(growable: false);
  }

  Future<void> insert(FocusTag tag) async {
    final int sortOrder = await _nextSortOrder();
    await _db
        .into(_db.focusTags)
        .insert(_toCompanion(tag, sortOrder: sortOrder));
  }

  Future<void> insertAll(List<FocusTag> tags) async {
    if (tags.isEmpty) return;
    final int start = await _nextSortOrder();
    await _db.batch((Batch batch) {
      batch.insertAll(_db.focusTags, <FocusTagsCompanion>[
        for (int i = 0; i < tags.length; i += 1)
          _toCompanion(tags[i], sortOrder: start + i),
      ]);
    });
  }

  /// 当前最大排序值 + 1（空表为 0）。
  Future<int> _nextSortOrder() async {
    final TypedResult row =
        await (_db.selectOnly(_db.focusTags)
              ..addColumns(<Expression<Object>>[_db.focusTags.sortOrder.max()]))
            .getSingle();
    final int? maxOrder = row.read(_db.focusTags.sortOrder.max());
    return (maxOrder ?? -1) + 1;
  }

  /// 仅删除自定义标签；内置标签返回 false。
  Future<bool> deleteCustom(String id) async {
    final FocusTagRow? row =
        await (_db.select(_db.focusTags)
              ..where((t) => t.id.equals(id))
              ..limit(1))
            .getSingleOrNull();
    if (row == null || !row.isCustom) return false;
    await (_db.delete(_db.focusTags)..where((t) => t.id.equals(id))).go();
    return true;
  }

  Future<void> replaceAll(List<FocusTag> tags) async {
    await _db.transaction(() async {
      await _db.delete(_db.focusTags).go();
      await insertAll(tags);
    });
  }

  Future<void> clear() => _db.delete(_db.focusTags).go();

  List<FocusTag> _toModels(List<FocusTagRow> rows) =>
      rows.map(_toModel).toList(growable: false);

  FocusTag _toModel(FocusTagRow row) => FocusTag(
    id: row.id,
    name: row.name,
    iconKey: FocusTagIcon.fromWire(row.iconKey),
    isCustom: row.isCustom,
  );

  /// `sortOrder` 由仓库维护：调用方无需关心。
  FocusTagsCompanion _toCompanion(FocusTag tag, {required int sortOrder}) =>
      FocusTagsCompanion.insert(
        id: tag.id,
        name: tag.name,
        iconKey: tag.iconKey.wire,
        isCustom: Value<bool>(tag.isCustom),
        sortOrder: Value<int>(sortOrder),
      );
}
