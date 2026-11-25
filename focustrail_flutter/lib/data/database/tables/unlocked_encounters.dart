import 'package:drift/drift.dart';

/// 已解锁奇遇。
@DataClassName('UnlockedEncounterRow')
class UnlockedEncounters extends Table {
  TextColumn get encounterId => text()();
  TextColumn get routeId => text()();
  TextColumn get obtainedAt => text()();
  RealColumn get focusSecondsAtUnlock => real()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{encounterId};
}
