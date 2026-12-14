import 'package:drift/drift.dart';

/// 创作行为累计值（单行 id=1）。与保存页分离，保证删页不会让成就进度倒退。
@DataClassName('JournalCreativeStatsRow')
class JournalCreativeStats extends Table {
  IntColumn get id => integer()();
  IntColumn get remixCount => integer().withDefault(const Constant(0))();
  TextColumn get usedTemplateIdsJson =>
      text().withDefault(const Constant('[]'))();
  IntColumn get strokeCountTotal => integer().withDefault(const Constant(0))();
  IntColumn get stickerAddCount => integer().withDefault(const Constant(0))();
  IntColumn get frameChangeCount => integer().withDefault(const Constant(0))();
  IntColumn get exportCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
