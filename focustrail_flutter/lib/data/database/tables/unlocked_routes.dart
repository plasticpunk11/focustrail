import 'package:drift/drift.dart';

/// 已解锁路线（一行一路线 id）。
@DataClassName('UnlockedRouteRow')
class UnlockedRoutes extends Table {
  TextColumn get routeId => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{routeId};
}
