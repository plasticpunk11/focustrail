import 'package:drift/drift.dart';

/// 已生成的世界明信片记录，schema v14。
@DataClassName('WorldPostcardRow')
class WorldPostcards extends Table {
  TextColumn get id => text()();
  TextColumn get routeId => text()();
  TextColumn get trekId => text()();
  IntColumn get completionCount => integer()();
  TextColumn get placeId => text()();
  TextColumn get eventId => text().nullable()();
  TextColumn get templateId => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get phraseId => text().nullable()();
  RealColumn get effectiveSeconds => real().withDefault(const Constant(0))();
  TextColumn get frontText => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get savedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
