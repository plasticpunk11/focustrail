import 'package:drift/drift.dart';

@DataClassName('CozyFurnitureRow')
class CozyFurniture extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  IntColumn get gx => integer()();
  IntColumn get gy => integer()();
  IntColumn get orientation => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
