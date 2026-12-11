import 'package:drift/drift.dart';

/// 专注标签（内置 5 个 + 自定义），同时作为日程分类。
@DataClassName('FocusTagRow')
class FocusTags extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get iconKey => text()();

  /// 分类色键：obsidian / cobalt / moss / amber / rose / violet。
  TextColumn get colorKey => text().withDefault(const Constant('obsidian'))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// 非空 = 已归档（软删除），历史会话仍可解析。
  TextColumn get archivedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
