import 'package:drift/drift.dart';

@DataClassName('CozyDiaryEntryRow')
class CozyDiaryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  TextColumn get mood => text()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}
