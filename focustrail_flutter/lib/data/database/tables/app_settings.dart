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
  BoolColumn get dailyReminderEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get dailyReminderTime =>
      text().withDefault(const Constant('21:00'))();
  TextColumn get animationQuality =>
      text().withDefault(const Constant('high'))();
  TextColumn get nickname => text().withDefault(const Constant('山行者'))();
  TextColumn get cloudSyncedEmail => text().nullable()();
  TextColumn get lastSyncedAt => text().nullable()();

  /// 移动端新增：专注时屏幕常亮（schema v2 引入）。
  BoolColumn get screenAlwaysOn =>
      boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
