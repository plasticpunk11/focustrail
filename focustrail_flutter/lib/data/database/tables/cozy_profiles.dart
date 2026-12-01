import 'package:drift/drift.dart';

@DataClassName('CozyProfileRow')
class CozyProfiles extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get coins => integer().withDefault(const Constant(2400))();
  TextColumn get hatId => text().withDefault(const Constant('none'))();
  TextColumn get hairId => text().withDefault(const Constant('bob_brown'))();
  TextColumn get topColorId => text().withDefault(const Constant('coral'))();
  TextColumn get bottomColorId => text().withDefault(const Constant('denim'))();
  IntColumn get unopenedChests => integer().withDefault(const Constant(3))();
  TextColumn get lastDailyBonusDate => text().nullable()();
  IntColumn get seedVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
