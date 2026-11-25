import 'package:drift/drift.dart';

/// 已获得纪念品（一行一 souvenir id）。
@DataClassName('SouvenirRow')
class Souvenirs extends Table {
  TextColumn get souvenirId => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{souvenirId};
}
