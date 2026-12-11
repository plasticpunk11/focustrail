import 'package:drift/drift.dart';

/// 日程条目（可重复；一条规则表达多天，取代旧 plan_blocks）。
@DataClassName('PlanItemRow')
class PlanItems extends Table {
  TextColumn get id => text()();

  /// 用户输入的事项名称；为空时回退到标签名。
  TextColumn get title => text().nullable()();

  TextColumn get notes => text().nullable()();

  /// 关联 focus_tags.id。
  TextColumn get tagId => text().nullable()();

  /// 重复规则锚点日期 yyyy-MM-dd。
  TextColumn get startDate => text()();

  /// 0..1439；null = 弹性待办。
  IntColumn get startMinute => integer().nullable()();

  IntColumn get durationMinutes => integer()();

  /// none / daily / weekdays / weekly / monthly。
  TextColumn get repeatFrequency =>
      text().withDefault(const Constant('none'))();

  /// 逗号分隔的 ISO 星期，如 `1,3,5`；仅 weekly 使用。
  TextColumn get repeatWeekdays => text().withDefault(const Constant(''))();

  /// 重复结束日期 yyyy-MM-dd（含当天）。
  TextColumn get endDate => text().nullable()();

  /// 提前提醒分钟数；-1 表示关闭，null 按类型回退。
  IntColumn get reminderMinutesBefore => integer().nullable()();

  /// 预留字段，恒 true；暂不在 UI 暴露。
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  TextColumn get createdAt => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
