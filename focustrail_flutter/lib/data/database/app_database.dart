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
/// schema v10：`app_state.seeded_at`（安装级首启标记）；补齐常用查询索引。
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
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createIndexes();
      await ensureSingletonRows();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        if (await _tableExists('app_settings')) {
          await _addColumnIfMissing(m, appSettings, appSettings.screenAlwaysOn);
        }
        if (await _tableExists('focus_tags')) {
          await _addColumnIfMissing(m, focusTags, focusTags.sortOrder);
        }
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
        // v6 课表（plan_blocks）无法无损映射到 v7 的规则化 plan_items。
        // 丢弃前先整表留档到 `*_pre_v7_backup`，至少可人工回捞，避免「升级即永久丢失」。
        await _archiveTableIfPresent(
          'plan_blocks',
          'plan_blocks_pre_v7_backup',
        );
        await _archiveTableIfPresent(
          'plan_occurrence_overrides',
          'plan_occurrence_overrides_pre_v7_backup',
        );
        await customStatement('DROP TABLE IF EXISTS plan_blocks');
        await customStatement('DROP TABLE IF EXISTS plan_occurrence_overrides');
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
          await _addColumnIfMissing(
            m,
            journalEntries,
            journalEntries.renderRef,
          );
        }
        if (await _tableExists('trip_photos')) {
          await _addColumnIfMissing(m, tripPhotos, tripPhotos.renderRef);
        }
      }
      if (from < 10) {
        if (await _tableExists('app_state')) {
          await _addColumnIfMissing(m, appState, appState.seededAt);
          // 老安装已有数据：补写标记，避免升级后被当成「从未初始化」再次铺底。
          await customStatement(
            'UPDATE app_state SET seeded_at = ? WHERE seeded_at IS NULL',
            <Object?>[DateTime.now().toUtc().toIso8601String()],
          );
        }
        await _createIndexes();
      }
    },
    beforeOpen: (OpeningDetails details) async {
      // 全库没有声明任何 references()：引用完整性由 store/repository 保证。
      // 这里刻意不开启 `PRAGMA foreign_keys`，避免留下「以为有 FK 约束」的错误暗示。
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

  /// 迁移丢弃前把旧表整表复制到备份表（备份表已存在则保留首次内容）。
  Future<void> _archiveTableIfPresent(String source, String backup) async {
    if (!await _tableExists(source)) return;
    if (await _tableExists(backup)) return;
    await customStatement('CREATE TABLE "$backup" AS SELECT * FROM "$source"');
  }

  /// 常用查询索引（幂等；100 级数据当前无感，但 `focus_sessions` 会单调增长）。
  Future<void> _createIndexes() async {
    if (await _tableExists('focus_sessions')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_focus_sessions_ended_at '
        'ON focus_sessions (ended_at)',
      );
    }
    if (await _tableExists('plan_items')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_plan_items_tag_id '
        'ON plan_items (tag_id)',
      );
    }
    if (await _tableExists('plan_occurrence_overrides')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_plan_overrides_item_id '
        'ON plan_occurrence_overrides (item_id)',
      );
    }
  }

  /// 保证单行表存在（幂等）。
  Future<void> ensureSingletonRows() async {
    await batch((Batch batch) {
      // 显式 id=1：`INTEGER PRIMARY KEY` 省略 id 时会自增，重复调用会插出第二行。
      batch.insert(
        appSettings,
        const AppSettingsCompanion(id: Value<int>(1)),
        mode: InsertMode.insertOrIgnore,
      );
      batch.insert(
        appState,
        const AppStateCompanion(id: Value<int>(1)),
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  /// 「内容表」白名单：可被清空/重建的业务数据。
  ///
  /// 白名单而非黑名单：新增一张表时默认「不被删除」，避免新表默认进入 wipe 名单。
  /// 刻意排除：`app_state`（含权益 isPro / 首启标记 / streak）、`app_settings`（用户设置）、
  /// `unlocked_routes`（已购路线，用户资产）。
  static const Set<String> contentTableNames = <String>{
    'treks',
    'focus_sessions',
    'journal_entries',
    'trip_photos',
    'unlocked_encounters',
    'souvenirs',
    'focus_tags',
    'plan_items',
    'plan_occurrence_overrides',
    'cozy_profiles',
    'cozy_furniture',
    'cozy_unlocked_collectibles',
    'cozy_diary_entries',
  };

  /// 清空全部「内容」数据并重建单行表；权益与用户设置保留。
  ///
  /// 调用方需自行处理 `app_state` 的用户状态字段（streak/偏好/快照）与 `seededAt`。
  Future<void> clearAllData() async {
    await transaction(() async {
      for (final TableInfo<Table, dynamic> table in allTables) {
        if (!contentTableNames.contains(table.actualTableName)) continue;
        await delete(table).go();
      }
      await ensureSingletonRows();
    });
  }

  /// 生产环境连接（App 文档目录下的 sqlite 文件）。
  static QueryExecutor openConnection() => LazyDatabase(() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final File file = File(p.join(dir.path, 'focustrail.sqlite'));
    await _backupBeforeUpgrade(dir, file);
    return NativeDatabase.createInBackground(file);
  });

  /// 当前 schema 版本（与 [schemaVersion] 保持一致）。
  static const int _currentSchemaVersion = 10;

  /// 迁移前自动备份。
  ///
  /// 本架构是「本地单副本、无账号、无云端」，迁移失败（缺列、磁盘满、中途
  /// 被杀）时用户没有任何退路。打开数据库前若发现 schema 版本变化，就把旧库
  /// 复制为 `focustrail.v{from}.bak`，只保留最近两份（A3-settings-05）。
  static Future<void> _backupBeforeUpgrade(Directory dir, File dbFile) async {
    try {
      if (!await dbFile.exists()) return;
      final File marker = File(p.join(dir.path, 'focustrail.schema'));
      String? previous;
      if (await marker.exists()) {
        previous = (await marker.readAsString()).trim();
      }
      final String current = '$_currentSchemaVersion';
      if (previous == current) return;

      final String tag = (previous == null || previous.isEmpty)
          ? 'unknown'
          : previous;
      final File backup = File(p.join(dir.path, 'focustrail.v$tag.bak'));
      await dbFile.copy(backup.path);

      // 只保留最近两份备份，避免无限增长。
      final List<File> backups =
          <File>[
            await for (final FileSystemEntity entity in dir.list())
              if (entity is File &&
                  p.basename(entity.path).startsWith('focustrail.v') &&
                  entity.path.endsWith('.bak'))
                entity,
          ]..sort(
            (File a, File b) =>
                b.statSync().modified.compareTo(a.statSync().modified),
          );
      for (final File old in backups.skip(2)) {
        try {
          await old.delete();
        } on Object {
          // 清理失败不影响本次备份。
        }
      }
      await marker.writeAsString(current, flush: true);
    } on Object {
      // 备份是尽力而为：失败不应阻塞启动。
    }
  }
}
