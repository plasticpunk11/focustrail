import 'package:drift/drift.dart';

@DataClassName('CozyUnlockedCollectibleRow')
class CozyUnlockedCollectibles extends Table {
  TextColumn get collectibleId => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{collectibleId};
}
