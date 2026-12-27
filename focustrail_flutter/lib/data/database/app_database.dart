import 'dart:developer' as developer;
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/app_settings.dart';
import 'tables/app_state.dart';
import 'tables/aspirations.dart';
import 'tables/focus_sessions.dart';
import 'tables/focus_tags.dart';
import 'tables/future_letters.dart';
import 'tables/journal_claimed_achievements.dart';
import 'tables/journal_creative_stats.dart';
import 'tables/journal_draft.dart';
import 'tables/journal_pages.dart';
import 'tables/plan_items.dart';
import 'tables/plan_occurrence_overrides.dart';
import 'tables/roam_sessions.dart';
import 'tables/treks.dart';
import 'tables/unlocked_routes.dart';
import 'tables/world_postcards.dart';

part 'app_database.g.dart';

/// 应用数据库。
///
/// schema v7：日程条目重建为 `plan_items`（删除 kind/group/weekday/done），
/// 单次例外新增 `completion_override`，标签新增颜色与软删除。
/// schema v8：设置新增 `locale`（多语言切换，NULL = 跟随系统）。
/// schema v9：`journal_entries` / `trip_photos` 新增 `render_ref`
/// （拾光重建引用，NULL = 历史快照）。
/// schema v10：`app_state.seeded_at`（安装级首启标记）；补齐常用查询索引。
/// schema v11：旅记手账取代基地 Tab；收集品 / 奇遇 / 纪念品 / 山行日记体系
/// 整体下线（开发阶段无旧数据兼容：直接 DROP 死表并建手账新表）。
/// schema v12：补齐查询索引（journal_pages.trip_id、treks.route_id/status、
/// focus_sessions.route_id/tag_id），并在打开时跑 `PRAGMA quick_check` 记录结果。
/// schema v13：新增 `roam_sessions`（漫游会话记录；M3 快照/结算，M4 手账/统计）。
/// schema v14：新增 `aspirations` / `future_letters` / `world_postcards`（此刻的远方 P1）。
@DriftDatabase(
  tables: <Type>[
    Treks,
    FocusSessions,
    FocusTags,
    UnlockedRoutes,
    JournalPages,
    JournalDraft,
    JournalClaimedAchievements,
    JournalCreativeStats,
    AppSettings,
    AppState,
    PlanItems,
    PlanOccurrenceOverrides,
    RoamSessions,
    Aspirations,
    FutureLetters,
    WorldPostcards,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// 测试用内存库。
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 14;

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
          await customStatement(
            'ALTER TABLE journal_entries ADD COLUMN render_ref TEXT NULL',
          );
        }
        if (await _tableExists('trip_photos')) {
          await customStatement(
            'ALTER TABLE trip_photos ADD COLUMN render_ref TEXT NULL',
          );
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
      if (from < 11) {
        // 收集品 / 奇遇 / 纪念品 / 山行日记体系整体下线：开发阶段无旧数据
        // 兼容诉求，死表直接 DROP（不做留档备份），随后建手账三表。
        await customStatement('DROP TABLE IF EXISTS journal_entries');
        await customStatement('DROP TABLE IF EXISTS trip_photos');
        await customStatement('DROP TABLE IF EXISTS unlocked_encounters');
        await customStatement('DROP TABLE IF EXISTS souvenirs');
        await customStatement('DROP TABLE IF EXISTS cozy_profiles');
        await customStatement('DROP TABLE IF EXISTS cozy_furniture');
        await customStatement(
          'DROP TABLE IF EXISTS cozy_unlocked_collectibles',
        );
        await customStatement('DROP TABLE IF EXISTS cozy_diary_entries');
        await m.createTable(journalPages);
        await m.createTable(journalDraft);
        await m.createTable(journalClaimedAchievements);
        await m.createTable(journalCreativeStats);
      }
      if (from < 12) {
        await _createIndexes();
      }
      if (from < 13) {
        if (!await _tableExists(roamSessions.actualTableName)) {
          await m.createTable(roamSessions);
        }
        await _createIndexes();
      }
      if (from < 14) {
        if (!await _tableExists(aspirations.actualTableName)) {
          await m.createTable(aspirations);
        }
        if (!await _tableExists(futureLetters.actualTableName)) {
          await m.createTable(futureLetters);
        }
        if (!await _tableExists(worldPostcards.actualTableName)) {
          await m.createTable(worldPostcards);
        }
        await _createIndexes();
      }
      if (from < 11 || from == 11) {
        // 兼容 v11 开发期间已经运行过旧中间版本的本地库：幂等补齐快照列与统计表。
        await _addColumnIfMissing(m, journalPages, journalPages.styleVariant);
        await _addColumnIfMissing(
          m,
          journalPages,
          journalPages.tripSnapshotJson,
        );
        await _addColumnIfMissing(
          m,
          journalDraft,
          journalDraft.tripSnapshotJson,
        );
        if (!await _tableExists(journalCreativeStats.actualTableName)) {
          await m.createTable(journalCreativeStats);
        }
      }
    },
    beforeOpen: (OpeningDetails details) async {
      // 全库没有声明任何 references()：引用完整性由 store/repository 保证。
      // 这里刻意不开启 `PRAGMA foreign_keys`，避免留下「以为有 FK 约束」的错误暗示。
      try {
        if (!await quickCheck()) {
          developer.log(
            'PRAGMA quick_check did not return ok (database may be corrupted)',
            name: 'focustrail.db',
          );
        }
      } on Object catch (error) {
        developer.log(
          'PRAGMA quick_check failed: $error',
          name: 'focustrail.db',
        );
      }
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

  /// SQLite 完整性快速检查：正常返回 true（`PRAGMA quick_check` 结果为 ok）。
  Future<bool> quickCheck() async {
    final List<QueryRow> rows = await customSelect('PRAGMA quick_check').get();
    if (rows.isEmpty) return false;
    return rows.first.data.values.first == 'ok';
  }

  /// 常用查询索引（幂等；100 级数据当前无感，但 `focus_sessions` 会单调增长）。
  Future<void> _createIndexes() async {
    if (await _tableExists('focus_sessions')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_focus_sessions_ended_at '
        'ON focus_sessions (ended_at)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_focus_sessions_route_id '
        'ON focus_sessions (route_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_focus_sessions_tag_id '
        'ON focus_sessions (tag_id)',
      );
    }
    if (await _tableExists('treks')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_treks_route_id ON treks (route_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_treks_status ON treks (status)',
      );
    }
    if (await _tableExists('journal_pages')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_journal_pages_trip_id '
        'ON journal_pages (trip_id)',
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
    if (await _tableExists('roam_sessions')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_roam_sessions_route_id '
        'ON roam_sessions (route_id)',
      );
    }
    if (await _tableExists('aspirations')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_aspirations_status '
        'ON aspirations (status)',
      );
    }
    if (await _tableExists('future_letters')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_future_letters_aspiration_id '
        'ON future_letters (aspiration_id)',
      );
    }
    if (await _tableExists('world_postcards')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_world_postcards_route_id '
        'ON world_postcards (route_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_world_postcards_created_at '
        'ON world_postcards (created_at)',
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
    'focus_tags',
    'plan_items',
    'plan_occurrence_overrides',
    'journal_pages',
    'journal_draft',
    'journal_claimed_achievements',
    'journal_creative_stats',
    'roam_sessions',
    'aspirations',
    'future_letters',
    'world_postcards',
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
  static const int _currentSchemaVersion = 14;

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
      const String current = '$_currentSchemaVersion';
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
