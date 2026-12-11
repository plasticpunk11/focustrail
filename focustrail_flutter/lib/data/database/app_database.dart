import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/app_settings.dart';
import 'tables/app_state.dart';
import 'tables/cozy_diary_entries.dart';
import 'tables/cozy_furniture.dart';
import 'tables/cozy_profiles.dart';
import 'tables/cozy_unlocked_collectibles.dart';
import 'tables/focus_sessions.dart';
import 'tables/focus_tags.dart';
import 'tables/journal_entries.dart';
import 'tables/plan_items.dart';
import 'tables/plan_occurrence_overrides.dart';
import 'tables/souvenirs.dart';
import 'tables/treks.dart';
import 'tables/trip_photos.dart';
import 'tables/unlocked_encounters.dart';
import 'tables/unlocked_routes.dart';

part 'app_database.g.dart';

/// 应用数据库。
///
/// schema v7：日程条目重建为 `plan_items`（删除 kind/group/weekday/done），
/// 单次例外新增 `completion_override`，标签新增颜色与软删除。
/// schema v8：设置新增 `locale`（多语言切换，NULL = 跟随系统）。
/// schema v9：`journal_entries` / `trip_photos` 新增 `render_ref`
/// （拾光重建引用，NULL = 历史快照）。
@DriftDatabase(
  tables: <Type>[
    Treks,
    FocusSessions,
    JournalEntries,
    TripPhotos,
    UnlockedEncounters,
    FocusTags,
    UnlockedRoutes,
    Souvenirs,
    AppSettings,
    AppState,
    CozyProfiles,
    CozyFurniture,
    CozyUnlockedCollectibles,
    CozyDiaryEntries,
    PlanItems,
    PlanOccurrenceOverrides,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// 测试用内存库。
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await ensureSingletonRows();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(appSettings, appSettings.screenAlwaysOn);
        await m.addColumn(focusTags, focusTags.sortOrder);
      }
      if (from < 3) {
        await m.createTable(cozyProfiles);
        await m.createTable(cozyFurniture);
        await m.createTable(cozyUnlockedCollectibles);
        await m.createTable(cozyDiaryEntries);
      }
      if (from < 4) {
        if (await _tableExists('app_settings')) {
          await _addColumnIfMissing(
            m,
            appSettings,
            appSettings.scheduleEnabled,
          );
        }
      }
      if (from < 5) {
        if (await _tableExists('app_state')) {
          await m.addColumn(appState, appState.planStartedJson);
        }
      }
      if (from < 6) {
        if (await _tableExists('focus_sessions')) {
          await _addColumnIfMissing(
            m,
            focusSessions,
            focusSessions.planOccurrenceId,
          );
        }
      }
      if (from < 7) {
        // 无兼容重建：旧课表结构与字段直接丢弃。
        await customStatement('DROP TABLE IF EXISTS plan_blocks');
        await customStatement(
          'DROP TABLE IF EXISTS plan_occurrence_overrides',
        );
        await m.createTable(planItems);
        await m.createTable(planOccurrenceOverrides);
        if (await _tableExists('focus_tags')) {
          await _addColumnIfMissing(m, focusTags, focusTags.colorKey);
          await _addColumnIfMissing(m, focusTags, focusTags.archivedAt);
          await _addColumnIfMissing(m, focusTags, focusTags.sortOrder);
        }
      }
      if (from < 8) {
        if (await _tableExists('app_settings')) {
          await _addColumnIfMissing(m, appSettings, appSettings.locale);
        }
      }
      if (from < 9) {
        if (await _tableExists('journal_entries')) {
          await _addColumnIfMissing(m, journalEntries, journalEntries.renderRef);
        }
        if (await _tableExists('trip_photos')) {
          await _addColumnIfMissing(m, tripPhotos, tripPhotos.renderRef);
        }
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo<Table, dynamic> table,
    GeneratedColumn<Object> column,
  ) async {
    if (await _columnExists(table.actualTableName, column.$name)) return;
    await m.addColumn(table, column);
  }

  Future<bool> _columnExists(String table, String column) async {
    final List<QueryRow> columns = await customSelect(
      'PRAGMA table_info("$table")',
    ).get();
    return columns.any((QueryRow row) => row.read<String>('name') == column);
  }

  /// 旧库是否为极简测试库（缺少某些表）时，列迁移需要存在性守卫。
  Future<bool> _tableExists(String name) async {
    final QueryRow? row = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = '$name'",
    ).getSingleOrNull();
    return row != null;
  }

  /// 保证单行表存在（幂等）。
  Future<void> ensureSingletonRows() async {
    await batch((Batch batch) {
      batch.insert(
        appSettings,
        const AppSettingsCompanion(),
        mode: InsertMode.insertOrIgnore,
      );
      batch.insert(
        appState,
        const AppStateCompanion(),
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  /// 清空全部业务数据并重建单行表（「清空全部数据」路径）。
  Future<void> clearAllData() async {
    await transaction(() async {
      for (final TableInfo<Table, dynamic> table in allTables) {
        await delete(table).go();
      }
      await ensureSingletonRows();
    });
  }

  /// 生产环境连接（App 文档目录下的 sqlite 文件）。
  static QueryExecutor openConnection() => LazyDatabase(() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final File file = File(p.join(dir.path, 'focustrail.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
