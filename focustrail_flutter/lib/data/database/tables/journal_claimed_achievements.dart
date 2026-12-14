import 'package:drift/drift.dart';

/// 手账体系内已领取的成就记录（id 即成就标识）。
@DataClassName('JournalClaimedAchievementRow')
class JournalClaimedAchievements extends Table {
  TextColumn get achievementId => text()();
  IntColumn get claimedAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{achievementId};
}
