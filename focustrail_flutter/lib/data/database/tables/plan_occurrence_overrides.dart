import 'package:drift/drift.dart';

/// 某一次日程安排的例外。联合主键为 itemId + originalDate。
@DataClassName('PlanOccurrenceOverrideRow')
class PlanOccurrenceOverrides extends Table {
  TextColumn get itemId => text()();
  TextColumn get originalDate => text()();

  /// 改期后的实际日期；null 表示未改期。
  TextColumn get scheduledDate => text().nullable()();

  /// 可空覆盖；startMinute=-1 表示本次改为弹性待办。
  IntColumn get startMinute => integer().nullable()();
  IntColumn get durationMinutes => integer().nullable()();
  TextColumn get title => text().nullable()();
  TextColumn get tagId => text().nullable()();
  IntColumn get reminderMinutesBefore => integer().nullable()();

  TextColumn get skippedAt => text().nullable()();

  /// 手动完成覆盖：null=自动判定，1=完成，0=未完成。
  BoolColumn get completionOverride => boolean().nullable()();
  TextColumn get completionChangedAt => text().nullable()();

  TextColumn get deletedAt => text().nullable()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{itemId, originalDate};
}
