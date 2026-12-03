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
import 'tables/plan_blocks.dart';
import 'tables/souvenirs.dart';
import 'tables/treks.dart';
import 'tables/trip_photos.dart';
import 'tables/unlocked_encounters.dart';
import 'tables/unlocked_routes.dart';

part 'app_database.g.dart';

/// 应用数据库。
///
/// schema v4：新增课表 `plan_blocks` 表 + `app_settings.schedule_enabled`
/// （v3 为 CozyRoom 用户状态表）。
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
    PlanBlocks,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// 测试用内存库。
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 5;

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
        await m.createTable(planBlocks);
        if (await _tableExists('app_settings')) {
          await m.addColumn(appSettings, appSettings.scheduleEnabled);
        }
      }
      if (from < 5) {
        if (await _tableExists('app_state')) {
          await m.addColumn(appState, appState.planStartedJson);
        }
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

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
