import 'package:drift/drift.dart';

/// 漫游会话记录（schema v13）。`encountersJson` / `routeSnapshotJson` 存 JSON。
@DataClassName('RoamSessionRow')
class RoamSessions extends Table {
  TextColumn get id => text()();
  TextColumn get routeId => text()();
  TextColumn get placeId => text()();
  TextColumn get seed => text()();
  TextColumn get graphVersion => text().nullable()();
  TextColumn get algorithmVersion => text().nullable()();
  TextColumn get startedAt => text()();
  TextColumn get endedAt => text()();
  RealColumn get distanceM => real()();
  RealColumn get effectiveSeconds => real()();
  IntColumn get durationMinutes => integer()();
  TextColumn get timerMode => text()();
  TextColumn get encountersJson => text().withDefault(const Constant('[]'))();
  TextColumn get journalPageId => text().nullable()();
  TextColumn get trekId => text().nullable()();
  TextColumn get sessionId => text().nullable()();
  TextColumn get routeSnapshotJson => text().nullable()();
  TextColumn get createdAt => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
