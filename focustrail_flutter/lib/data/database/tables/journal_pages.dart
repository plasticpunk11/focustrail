import 'package:drift/drift.dart';

/// 旅记手账页。`elementsJson` / `strokesJson` 分别存手账元素与涂鸦笔迹数组。
@DataClassName('JournalPageRow')
class JournalPages extends Table {
  TextColumn get id => text()();
  TextColumn get tripId => text()();
  TextColumn get tripTitle => text()();
  TextColumn get location => text()();
  TextColumn get dateLabel => text()();
  TextColumn get templateId => text()();
  IntColumn get styleVariant => integer().withDefault(const Constant(0))();
  TextColumn get tripSnapshotJson => text().nullable()();
  TextColumn get paperStyle => text()();
  TextColumn get fontStyle => text()();
  TextColumn get elementsJson => text()();
  TextColumn get strokesJson => text()();
  IntColumn get savedAtMs => integer()();
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
