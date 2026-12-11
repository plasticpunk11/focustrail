import 'package:drift/drift.dart';

/// 单行强类型 KV：引导/Pro/连续天数/偏好/专注快照。
@DataClassName('AppStateRow')
class AppState extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  BoolColumn get hasSeenOnboarding =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isPro => boolean().withDefault(const Constant(false))();
  IntColumn get streakDays => integer().withDefault(const Constant(0))();
  TextColumn get lastActiveDate => text().withDefault(const Constant(''))();
  TextColumn get lastTagId => text().withDefault(const Constant('tag-work'))();
  TextColumn get lastTimerMode =>
      text().withDefault(const Constant('countdown'))();

  /// JSON 化的 `ActiveFocusSnapshot`。
  TextColumn get activeFocusSnapshot => text().nullable()();

  /// JSON：日程条目「当天已出发」记录（`itemId -> yyyy-MM-dd`），提醒抑制用。
  TextColumn get planStartedJson => text().withDefault(const Constant('{}'))();

  /// 安装级标记：首次铺底（seed）完成时刻（ISO 8601）；NULL = 从未初始化。
  ///
  /// 「空库」不等于「首启」：用户可能清空过数据，或只用了日程等非结算功能。
  /// 首启判断只认这个标记，由写入侧决定（seed / clearAllData 都会写）。
  TextColumn get seededAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
