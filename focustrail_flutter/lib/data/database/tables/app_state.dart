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

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
