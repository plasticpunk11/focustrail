import 'package:drift/drift.dart';

/// 徒步记录。`status / hitMilestoneIndices` 以 wire 值/JSON 存储。
@DataClassName('TrekRow')
class Treks extends Table {
  TextColumn get id => text()();
  TextColumn get routeId => text()();
  TextColumn get status => text()();
  RealColumn get walkedMeters => real()();
  RealColumn get focusSecondsTotal => real()();
  IntColumn get distractionCount => integer()();
  IntColumn get abandonCount => integer()();
  TextColumn get startedAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get finishedAt => text().nullable()();
  TextColumn get hitMilestoneIndices =>
      text().withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
