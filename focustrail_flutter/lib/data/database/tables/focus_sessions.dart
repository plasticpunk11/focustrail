import 'package:drift/drift.dart';

/// 专注会话统计与档案数据源。`tagId` 故意不加 FK（删标签后仍保留原 id）。
@DataClassName('FocusSessionRow')
class FocusSessions extends Table {
  TextColumn get id => text()();
  TextColumn get trekId => text()();
  TextColumn get routeId => text()();
  TextColumn get startedAt => text()();
  TextColumn get endedAt => text()();
  RealColumn get effectiveSeconds => real()();
  RealColumn get metersEarned => real()();
  RealColumn get pauseSeconds => real()();
  RealColumn get distractSeconds => real()();
  IntColumn get distractCount => integer()();
  IntColumn get convertRate => integer()();
  TextColumn get tagId => text().nullable()();
  TextColumn get planOccurrenceId => text().nullable()();
  TextColumn get timerMode => text().nullable()();
  RealColumn get plannedSeconds => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
