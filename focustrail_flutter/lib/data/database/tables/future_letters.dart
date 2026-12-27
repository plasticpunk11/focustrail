import 'package:drift/drift.dart';

/// 未来信（写给做到那天的自己），schema v14。
@DataClassName('FutureLetterRow')
class FutureLetters extends Table {
  TextColumn get id => text()();
  TextColumn get aspirationId => text().nullable()();
  TextColumn get routeId => text().nullable()();
  TextColumn get body => text()();
  TextColumn get createdAt => text()();
  TextColumn get deliverAt => text().nullable()();
  TextColumn get openedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
