import 'package:drift/drift.dart';

/// 手账草稿（单行表，`id` 固定为 'draft'），跨会话恢复未保存的编辑。
@DataClassName('JournalDraftRow')
class JournalDraft extends Table {
  TextColumn get id => text()();
  TextColumn get editingPageId => text().nullable()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();
  TextColumn get tripId => text()();
  TextColumn get tripSnapshotJson => text().nullable()();
  TextColumn get templateId => text()();
  IntColumn get styleVariant => integer()();
  TextColumn get paperStyle => text()();
  TextColumn get fontStyle => text()();
  TextColumn get elementsJson => text()();
  TextColumn get strokesJson => text()();
  IntColumn get savedAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
