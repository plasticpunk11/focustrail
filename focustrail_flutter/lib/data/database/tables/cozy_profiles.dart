import 'package:drift/drift.dart';

import '../../../domain/services/cozy_room_rules.dart';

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

  /// 与 `CozyProfile.seedVersion` 默认值、`cozySeedVersion` 常量保持一致。
  /// 表默认 0 会让「未显式写入」的行永远触发重新播种（A3-cozy-05）。
  IntColumn get seedVersion =>
      integer().withDefault(const Constant(cozySeedVersion))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
