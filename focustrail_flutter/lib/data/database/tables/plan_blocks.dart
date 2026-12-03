import 'package:drift/drift.dart';

/// 课表条目（统一存 plan / free 两类，设计 §5.1）。
@DataClassName('PlanBlockRow')
class PlanBlocks extends Table {
  TextColumn get id => text()();

  /// `plan`（计划：到点提醒） / `free`（自由：只记时长）。
  TextColumn get kind => text().withDefault(const Constant('plan'))();

  /// 1=周一 … 7=周日。
  IntColumn get weekday => integer()();

  /// 计划条目必填（如 20:00=1200）；自由条目为 null。
  IntColumn get startMinute => integer().nullable()();

  IntColumn get durationMinutes => integer()();

  /// 关联 focus_tags.id；删标签置 null。
  TextColumn get tagId => text().nullable()();

  /// 重复组 id；null=独立条目。
  TextColumn get groupId => text().nullable()();

  /// 预留字段，恒 true；编辑抽屉不再暴露单条启用开关。
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  /// ISO 时间；自由条目排序用。
  TextColumn get createdAt => text()();

  /// 自由条目「做了」勾选状态。
  BoolColumn get done => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}