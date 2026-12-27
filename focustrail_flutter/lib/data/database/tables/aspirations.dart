import 'package:drift/drift.dart';

/// 心愿（想去的地方 / 想做的事），schema v14。
@DataClassName('AspirationRow')
class Aspirations extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get placeId => text().nullable()();
  TextColumn get countryCode => text().nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  IntColumn get utcOffsetMinutes => integer().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get targetDate => text().nullable()();
  RealColumn get targetKm => real().nullable()();
  IntColumn get targetFocusMinutes => integer().nullable()();
  RealColumn get baselineKm => real().withDefault(const Constant(0))();
  RealColumn get baselineFocusMinutes =>
      real().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get achievedAt => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
