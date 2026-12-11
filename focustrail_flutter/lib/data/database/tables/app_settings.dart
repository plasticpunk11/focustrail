import 'package:drift/drift.dart';

/// 用户设置（单行表，id 固定为 1）。
@DataClassName('AppSettingsRow')
class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get theme => text().withDefault(const Constant('light'))();
  TextColumn get mapStyle => text().withDefault(const Constant('auto'))();
  IntColumn get convertRate => integer().withDefault(const Constant(100))();
  IntColumn get dailyGoalMinutes => integer().withDefault(const Constant(60))();
  IntColumn get graceSeconds => integer().withDefault(const Constant(20))();
  BoolColumn get lockScreenCountsAsDistraction =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get focusModeSync => boolean().withDefault(const Constant(true))();

  /// 课表提醒总开关（本期只存不调度）。
  BoolColumn get scheduleEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get animationQuality =>
      text().withDefault(const Constant('high'))();
  // 空串 = 未设置，展示层按当前语言回落默认名（不再把中文写进库默认值）。
  TextColumn get nickname => text().withDefault(const Constant(''))();
  TextColumn get cloudSyncedEmail => text().nullable()();
  TextColumn get lastSyncedAt => text().nullable()();

  /// 移动端新增：专注时屏幕常亮（schema v2 引入）。
  BoolColumn get screenAlwaysOn =>
      boolean().withDefault(const Constant(true))();

  /// 用户手动选择的语言（schema v8 引入）；NULL = 跟随系统。
  TextColumn get locale => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
