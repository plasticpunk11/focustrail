import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../helpers/sqlite_native.dart';

void main() {
  setUpAll(configureTestSqlite);

  group('drift schema', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.memory();
    });

    tearDown(() async {
      await db.close();
    });

    test('单行表默认值（settings / app_state）', () async {
      final AppSettingsRow settings = await db
          .select(db.appSettings)
          .getSingle();
      expect(settings.theme, 'light');
      expect(settings.mapStyle, 'auto');
      expect(settings.convertRate, 100);
      expect(settings.dailyGoalMinutes, 60);
      expect(settings.graceSeconds, 20);
      expect(settings.screenAlwaysOn, isTrue);

      final AppStateRow state = await db.select(db.appState).getSingle();
      expect(state.hasSeenOnboarding, isFalse);
      expect(state.isPro, isFalse);
      expect(state.lastTagId, 'tag-work');
      expect(state.lastTimerMode, 'countdown');
      expect(state.activeFocusSnapshot, isNull);
    });

    test('索引齐全且 PRAGMA quick_check 返回 ok', () async {
      final List<QueryRow> rows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND name LIKE 'idx_%'",
          )
          .get();
      final Set<String> names = rows
          .map((QueryRow row) => row.read<String>('name'))
          .toSet();
      expect(
        names,
        containsAll(<String>[
          'idx_focus_sessions_ended_at',
          'idx_focus_sessions_route_id',
          'idx_focus_sessions_tag_id',
          'idx_treks_route_id',
          'idx_treks_status',
          'idx_journal_pages_trip_id',
          'idx_plan_items_tag_id',
          'idx_plan_overrides_item_id',
          'idx_roam_sessions_route_id',
        ]),
      );
      expect(await db.quickCheck(), isTrue);
    });

    test('roam_sessions CRUD 与幂等 upsert', () async {
      await db
          .into(db.roamSessions)
          .insert(
            RoamSessionsCompanion.insert(
              id: 'roam-1',
              routeId: 'roam:test:seed',
              placeId: 'test',
              seed: 'seed',
              startedAt: '2026-12-27T10:00:00.000Z',
              endedAt: '2026-12-27T10:05:00.000Z',
              distanceM: 512.5,
              effectiveSeconds: 300,
              durationMinutes: 5,
              timerMode: 'countdown',
              createdAt: '2026-12-27T10:00:00.000Z',
              encountersJson: const Value<String>('[{"poiId":"p1"}]'),
              routeSnapshotJson: const Value<String?>(
                '{"id":"roam:test:seed"}',
              ),
              graphVersion: const Value<String?>('roam-graph-v1'),
              algorithmVersion: const Value<String?>('roam-walk-v1'),
              trekId: const Value<String?>('trek-1'),
              sessionId: const Value<String?>('sess-1'),
            ),
          );

      final RoamSessionRow row = await db.select(db.roamSessions).getSingle();
      expect(row.placeId, 'test');
      expect(row.distanceM, 512.5);
      expect(row.encountersJson, '[{"poiId":"p1"}]');
      expect(row.routeSnapshotJson, '{"id":"roam:test:seed"}');
      expect(row.journalPageId, isNull);

      await db
          .into(db.roamSessions)
          .insertOnConflictUpdate(
            RoamSessionsCompanion.insert(
              id: 'roam-1',
              routeId: 'roam:test:seed',
              placeId: 'test',
              seed: 'seed',
              startedAt: '2026-12-27T10:00:00.000Z',
              endedAt: '2026-12-27T10:06:00.000Z',
              distanceM: 600,
              effectiveSeconds: 360,
              durationMinutes: 5,
              timerMode: 'countdown',
              createdAt: '2026-12-27T10:00:00.000Z',
              encountersJson: const Value<String>('[]'),
            ),
          );
      final RoamSessionRow updated = await db
          .select(db.roamSessions)
          .getSingle();
      expect(updated.distanceM, 600);
      expect(updated.endedAt, '2026-12-27T10:06:00.000Z');

      await db.delete(db.roamSessions).go();
      expect(await db.select(db.roamSessions).get(), isEmpty);
    });

    test('treks CRUD', () async {
      await db
          .into(db.treks)
          .insert(
            TreksCompanion.insert(
              id: 'trek-1',
              routeId: 'wugongshan-classic',
              status: 'active',
              walkedMeters: 1200,
              focusSecondsTotal: 720,
              distractionCount: 1,
              abandonCount: 0,
              startedAt: '2026-11-20T10:00:00.000Z',
              updatedAt: '2026-11-21T10:00:00.000Z',
            ),
          );

      final TrekRow row = await db.select(db.treks).getSingle();
      expect(row.walkedMeters, 1200);
      expect(row.hitMilestoneIndices, '[]');

      await (db.update(db.treks)..where((t) => t.id.equals('trek-1'))).write(
        const TreksCompanion(
          walkedMeters: Value(2400),
          status: Value('paused'),
        ),
      );
      final TrekRow updated = await db.select(db.treks).getSingle();
      expect(updated.walkedMeters, 2400);
      expect(updated.status, 'paused');

      await db.delete(db.treks).go();
      expect(await db.select(db.treks).get(), isEmpty);
    });

    test('sessions / tags / unlocks / journal pages 写入', () async {
      await db
          .into(db.focusSessions)
          .insert(
            FocusSessionsCompanion.insert(
              id: 's-1',
              trekId: 'trek-1',
              routeId: 'wugongshan-classic',
              startedAt: '2026-11-21T09:00:00.000Z',
              endedAt: '2026-11-21T09:25:00.000Z',
              effectiveSeconds: 1500,
              metersEarned: 2500,
              pauseSeconds: 0,
              distractSeconds: 0,
              distractCount: 0,
              convertRate: 100,
              tagId: const Value('tag-work'),
              timerMode: const Value('countdown'),
            ),
          );
      await db
          .into(db.focusTags)
          .insert(
            FocusTagsCompanion.insert(
              id: 'tag-x',
              name: '自定义',
              iconKey: 'spark',
              isCustom: const Value(true),
            ),
          );
      await db
          .into(db.unlockedRoutes)
          .insert(
            const UnlockedRoutesCompanion(routeId: Value('fuji-yoshida')),
          );
      await db
          .into(db.journalPages)
          .insert(
            JournalPagesCompanion.insert(
              id: 'page-1',
              tripId: 'trip-1',
              tripTitle: '武功山两日',
              location: '江西 · 萍乡',
              dateLabel: '2026-11-21',
              templateId: 'route-guide',
              styleVariant: const Value<int>(1),
              tripSnapshotJson: const Value<String>('{}'),
              paperStyle: 'cream-dots',
              fontStyle: 'literary',
              elementsJson: '[]',
              strokesJson: '[]',
              savedAtMs: 1000,
              updatedAtMs: 1000,
            ),
          );
      await db
          .into(db.journalDraft)
          .insert(
            JournalDraftCompanion.insert(
              id: 'draft',
              tripId: 'trip-1',
              templateId: 'route-guide',
              tripSnapshotJson: const Value<String>('{}'),
              styleVariant: 0,
              paperStyle: 'cream-dots',
              fontStyle: 'literary',
              elementsJson: '[]',
              strokesJson: '[]',
              savedAtMs: 1000,
              isDirty: const Value(true),
            ),
          );
      await db
          .into(db.journalClaimedAchievements)
          .insert(
            const JournalClaimedAchievementsCompanion(
              achievementId: Value('ach-page-1'),
              claimedAtMs: Value(1000),
            ),
          );

      expect(await db.select(db.focusSessions).get(), hasLength(1));
      expect(await db.select(db.focusTags).get(), hasLength(1));
      expect(await db.select(db.unlockedRoutes).get(), hasLength(1));
      expect(await db.select(db.journalPages).get(), hasLength(1));
      expect(await db.select(db.journalDraft).get(), hasLength(1));
      expect(
        await db.select(db.journalClaimedAchievements).get(),
        hasLength(1),
      );

      final JournalDraftRow draft = await db
          .select(db.journalDraft)
          .getSingle();
      expect(draft.isDirty, isTrue);
      expect(draft.editingPageId, isNull);
    });

    test('clearAllData 清空业务数据但保留单行表', () async {
      await db
          .into(db.treks)
          .insert(
            TreksCompanion.insert(
              id: 'trek-1',
              routeId: 'wugongshan-classic',
              status: 'active',
              walkedMeters: 0,
              focusSecondsTotal: 0,
              distractionCount: 0,
              abandonCount: 0,
              startedAt: '2026-11-20T10:00:00.000Z',
              updatedAt: '2026-11-20T10:00:00.000Z',
            ),
          );
      await db
          .into(db.roamSessions)
          .insert(
            RoamSessionsCompanion.insert(
              id: 'roam-1',
              routeId: 'roam:test:seed',
              placeId: 'test',
              seed: 'seed',
              startedAt: '2026-12-27T10:00:00.000Z',
              endedAt: '2026-12-27T10:05:00.000Z',
              distanceM: 100,
              effectiveSeconds: 60,
              durationMinutes: 5,
              timerMode: 'countdown',
              createdAt: '2026-12-27T10:00:00.000Z',
              encountersJson: const Value<String>('[]'),
            ),
          );
      await db.clearAllData();
      expect(await db.select(db.treks).get(), isEmpty);
      expect(await db.select(db.roamSessions).get(), isEmpty);
      expect(await db.select(db.appSettings).get(), hasLength(1));
      expect(await db.select(db.appState).get(), hasLength(1));
    });

    test('v1 → v2 迁移补齐 screen_always_on 列', () async {
      final Directory temp = await Directory.systemTemp.createTemp(
        'focustrail_migration',
      );
      final String path = p.join(temp.path, 'migrate.sqlite');

      final sqlite.Database raw = sqlite.sqlite3.open(path);
      raw.execute('''
        CREATE TABLE app_settings (
          id INTEGER NOT NULL DEFAULT 1,
          theme TEXT NOT NULL DEFAULT 'dark',
          map_style TEXT NOT NULL DEFAULT 'auto',
          convert_rate INTEGER NOT NULL DEFAULT 100,
          daily_goal_minutes INTEGER NOT NULL DEFAULT 60,
          grace_seconds INTEGER NOT NULL DEFAULT 20,
          lock_screen_counts_as_distraction INTEGER NOT NULL DEFAULT 1,
          focus_mode_sync INTEGER NOT NULL DEFAULT 1,
          daily_reminder_enabled INTEGER NOT NULL DEFAULT 0,
          daily_reminder_time TEXT NOT NULL DEFAULT '21:00',
          animation_quality TEXT NOT NULL DEFAULT 'high',
          nickname TEXT NOT NULL DEFAULT '山行者',
          cloud_synced_email TEXT NULL,
          last_synced_at TEXT NULL,
          PRIMARY KEY (id)
        )
      ''');
      raw.execute('''
        CREATE TABLE focus_tags (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          icon_key TEXT NOT NULL,
          is_custom INTEGER NOT NULL DEFAULT 0
        )
      ''');
      raw.execute('INSERT INTO app_settings (id) VALUES (1)');
      raw.execute('''
        INSERT INTO focus_tags (id, name, icon_key)
        VALUES ('tag-work', '深度工作', 'work')
      ''');
      raw.execute('PRAGMA user_version = 1');
      raw.dispose();

      final AppDatabase migrated = AppDatabase(NativeDatabase(File(path)));
      addTearDown(() async {
        await migrated.close();
        await temp.delete(recursive: true);
      });

      final AppSettingsRow row = await migrated
          .select(migrated.appSettings)
          .getSingle();
      expect(row.screenAlwaysOn, isTrue);
      expect(row.theme, 'dark');

      final FocusTagRow tag = await migrated
          .select(migrated.focusTags)
          .getSingle();
      expect(tag.sortOrder, 0);
    });

    test('v3 → v7 迁移新增 plan_items 与 schedule_enabled', () async {
      final Directory temp = await Directory.systemTemp.createTemp(
        'focustrail_migration_v4',
      );
      final String path = p.join(temp.path, 'migrate_v4.sqlite');

      final sqlite.Database raw = sqlite.sqlite3.open(path);
      raw.execute('''
        CREATE TABLE app_settings (
          id INTEGER NOT NULL DEFAULT 1,
          theme TEXT NOT NULL DEFAULT 'light',
          map_style TEXT NOT NULL DEFAULT 'auto',
          convert_rate INTEGER NOT NULL DEFAULT 100,
          daily_goal_minutes INTEGER NOT NULL DEFAULT 60,
          grace_seconds INTEGER NOT NULL DEFAULT 20,
          lock_screen_counts_as_distraction INTEGER NOT NULL DEFAULT 1,
          focus_mode_sync INTEGER NOT NULL DEFAULT 1,
          daily_reminder_enabled INTEGER NOT NULL DEFAULT 0,
          daily_reminder_time TEXT NOT NULL DEFAULT '21:00',
          animation_quality TEXT NOT NULL DEFAULT 'high',
          nickname TEXT NOT NULL DEFAULT '山行者',
          cloud_synced_email TEXT NULL,
          last_synced_at TEXT NULL,
          screen_always_on INTEGER NOT NULL DEFAULT 1,
          PRIMARY KEY (id)
        )
      ''');
      raw.execute(
        "INSERT INTO app_settings (id, theme, nickname) VALUES (1, 'dark', '旧名')",
      );
      raw.execute('PRAGMA user_version = 3');
      raw.dispose();

      final AppDatabase migrated = AppDatabase(NativeDatabase(File(path)));
      addTearDown(() async {
        await migrated.close();
        await temp.delete(recursive: true);
      });

      final AppSettingsRow row = await migrated
          .select(migrated.appSettings)
          .getSingle();
      expect(row.theme, 'dark');
      expect(row.nickname, '旧名');
      expect(row.scheduleEnabled, isFalse);

      final List<PlanItemRow> items = await migrated
          .select(migrated.planItems)
          .get();
      expect(items, isEmpty);
    });

    test('v6 → v7 丢弃旧课表并重建 plan_items', () async {
      final Directory temp = await Directory.systemTemp.createTemp(
        'focustrail_migration_v7',
      );
      final String path = p.join(temp.path, 'migrate_v7.sqlite');

      final sqlite.Database raw = sqlite.sqlite3.open(path);
      raw.execute('''
        CREATE TABLE plan_blocks (
          id TEXT NOT NULL PRIMARY KEY,
          kind TEXT NOT NULL,
          weekday INTEGER NOT NULL,
          start_minute INTEGER NULL,
          duration_minutes INTEGER NOT NULL,
          tag_id TEXT NULL,
          group_id TEXT NULL,
          enabled INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL,
          done INTEGER NOT NULL DEFAULT 0
        )
      ''');
      raw.execute('''
        CREATE TABLE plan_occurrence_overrides (
          block_id TEXT NOT NULL,
          original_date TEXT NOT NULL,
          manual_completed_at TEXT NULL,
          updated_at TEXT NOT NULL,
          PRIMARY KEY (block_id, original_date)
        )
      ''');
      raw.execute('''
        CREATE TABLE focus_sessions (
          id TEXT NOT NULL PRIMARY KEY,
          trek_id TEXT NOT NULL DEFAULT 'legacy-trek',
          route_id TEXT NOT NULL DEFAULT 'legacy-route',
          started_at TEXT NOT NULL,
          ended_at TEXT NOT NULL,
          effective_seconds REAL NOT NULL,
          meters_earned INTEGER NOT NULL DEFAULT 0,
          pause_seconds INTEGER NOT NULL DEFAULT 0,
          distract_seconds INTEGER NOT NULL DEFAULT 0,
          distract_count INTEGER NOT NULL DEFAULT 0,
          convert_rate INTEGER NOT NULL DEFAULT 100,
          tag_id TEXT NULL,
          timer_mode TEXT NULL
        )
      ''');
      raw.execute('''
        INSERT INTO plan_blocks
          (id, kind, weekday, start_minute, duration_minutes, enabled, created_at, done)
        VALUES
          ('old-plan', 'plan', 2, 1200, 45, 1, '2026-11-01T00:00:00Z', 0)
      ''');
      raw.execute('''
        INSERT INTO focus_sessions
          (id, started_at, ended_at, effective_seconds)
        VALUES ('old-session', '2026-11-01T00:00:00Z', '2026-11-01T00:25:00Z', 1500)
      ''');
      raw.execute('PRAGMA user_version = 6');
      raw.dispose();

      final AppDatabase migrated = AppDatabase(NativeDatabase(File(path)));
      addTearDown(() async {
        await migrated.close();
        await temp.delete(recursive: true);
      });

      final List<PlanItemRow> items = await migrated
          .select(migrated.planItems)
          .get();
      expect(items, isEmpty);

      final List<PlanOccurrenceOverrideRow> overrides = await migrated
          .select(migrated.planOccurrenceOverrides)
          .get();
      expect(overrides, isEmpty);

      final QueryRow? legacy = await migrated
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'plan_blocks'",
          )
          .getSingleOrNull();
      expect(legacy, isNull);

      // 丢弃前整表留档：旧课表仍可在备份表里回捞。
      final QueryRow backup = await migrated
          .customSelect('SELECT COUNT(*) AS c FROM plan_blocks_pre_v7_backup')
          .getSingle();
      expect(backup.read<int>('c'), 1);

      final FocusSessionRow session = await migrated
          .select(migrated.focusSessions)
          .getSingle();
      expect(session.planOccurrenceId, isNull);
      expect(session.effectiveSeconds, 1500);
    });

    test('v9 → v10 补 seeded_at 并为老安装回填', () async {
      final Directory temp = await Directory.systemTemp.createTemp(
        'focustrail_migration_v10',
      );
      final String path = p.join(temp.path, 'migrate.sqlite');

      final sqlite.Database raw = sqlite.sqlite3.open(path);
      raw.execute('''
        CREATE TABLE app_state (
          id INTEGER NOT NULL DEFAULT 1,
          has_seen_onboarding INTEGER NOT NULL DEFAULT 0,
          is_pro INTEGER NOT NULL DEFAULT 0,
          streak_days INTEGER NOT NULL DEFAULT 0,
          last_active_date TEXT NOT NULL DEFAULT '',
          last_tag_id TEXT NOT NULL DEFAULT 'tag-work',
          last_timer_mode TEXT NOT NULL DEFAULT 'countdown',
          active_focus_snapshot TEXT NULL,
          plan_started_json TEXT NOT NULL DEFAULT '{}',
          PRIMARY KEY (id)
        )
      ''');
      raw.execute('INSERT INTO app_state (id) VALUES (1)');
      raw.execute('PRAGMA user_version = 9');
      raw.dispose();

      final AppDatabase migrated = AppDatabase(NativeDatabase(File(path)));
      addTearDown(() async {
        await migrated.close();
        await temp.delete(recursive: true);
      });

      final AppStateRow state = await migrated
          .select(migrated.appState)
          .getSingle();
      expect(state.seededAt, isNotNull);
    });

    test('v10 → v11 丢弃死表并建手账四表', () async {
      final Directory temp = await Directory.systemTemp.createTemp(
        'focustrail_migration_v11',
      );
      final String path = p.join(temp.path, 'migrate.sqlite');

      final sqlite.Database raw = sqlite.sqlite3.open(path);
      raw.execute('''
        CREATE TABLE app_state (
          id INTEGER NOT NULL DEFAULT 1,
          has_seen_onboarding INTEGER NOT NULL DEFAULT 0,
          is_pro INTEGER NOT NULL DEFAULT 0,
          streak_days INTEGER NOT NULL DEFAULT 0,
          last_active_date TEXT NOT NULL DEFAULT '',
          last_tag_id TEXT NOT NULL DEFAULT 'tag-work',
          last_timer_mode TEXT NOT NULL DEFAULT 'countdown',
          active_focus_snapshot TEXT NULL,
          plan_started_json TEXT NOT NULL DEFAULT '{}',
          seeded_at TEXT NULL,
          PRIMARY KEY (id)
        )
      ''');
      raw.execute('''
        CREATE TABLE souvenirs (
          souvenir_id TEXT NOT NULL PRIMARY KEY
        )
      ''');
      raw.execute(
        'INSERT INTO souvenirs (souvenir_id) VALUES (\'souvenir-legacy\')',
      );
      raw.execute('INSERT INTO app_state (id) VALUES (1)');
      raw.execute('PRAGMA user_version = 10');
      raw.dispose();

      final AppDatabase migrated = AppDatabase(NativeDatabase(File(path)));
      addTearDown(() async {
        await migrated.close();
        await temp.delete(recursive: true);
      });

      Future<bool> tableExists(String name) async {
        final QueryRow? row = await migrated
            .customSelect(
              'SELECT name FROM sqlite_master '
              "WHERE type = 'table' AND name = '$name'",
            )
            .getSingleOrNull();
        return row != null;
      }

      expect(await tableExists('souvenirs'), isFalse);
      expect(await tableExists('journal_entries'), isFalse);
      expect(await tableExists('trip_photos'), isFalse);
      expect(await tableExists('unlocked_encounters'), isFalse);
      expect(await tableExists('cozy_profiles'), isFalse);
      expect(await tableExists('cozy_furniture'), isFalse);
      expect(await tableExists('cozy_unlocked_collectibles'), isFalse);
      expect(await tableExists('cozy_diary_entries'), isFalse);

      expect(await tableExists('journal_pages'), isTrue);
      expect(await tableExists('journal_draft'), isTrue);
      expect(await tableExists('journal_claimed_achievements'), isTrue);
      expect(await tableExists('journal_creative_stats'), isTrue);

      // 保留体系不受迁移影响。
      final AppStateRow state = await migrated
          .select(migrated.appState)
          .getSingle();
      expect(state.streakDays, 0);
    });

    test('v11 → v12 迁移补齐查询索引', () async {
      final Directory temp = await Directory.systemTemp.createTemp(
        'focustrail_migration_v12',
      );
      final String path = p.join(temp.path, 'migrate.sqlite');
      addTearDown(() => temp.delete(recursive: true));

      // 先用当前 schema 建完整 v12 库，再降级为 v11（删索引 + 回退 user_version），
      // 验证重开后迁移分支会幂等补回索引且不破坏数据。
      final AppDatabase seed = AppDatabase(NativeDatabase(File(path)));
      await seed.customStatement('PRAGMA user_version = 11');
      await seed.close();

      final sqlite.Database raw = sqlite.sqlite3.open(path);
      for (final String name in <String>[
        'idx_focus_sessions_route_id',
        'idx_focus_sessions_tag_id',
        'idx_treks_route_id',
        'idx_treks_status',
        'idx_journal_pages_trip_id',
      ]) {
        raw.execute('DROP INDEX IF EXISTS $name');
      }
      raw.execute('PRAGMA user_version = 11');
      raw.dispose();

      final AppDatabase migrated = AppDatabase(NativeDatabase(File(path)));
      addTearDown(migrated.close);

      final List<QueryRow> rows = await migrated
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND name LIKE 'idx_%'",
          )
          .get();
      final Set<String> names = rows
          .map((QueryRow row) => row.read<String>('name'))
          .toSet();
      expect(
        names,
        containsAll(<String>[
          'idx_focus_sessions_route_id',
          'idx_focus_sessions_tag_id',
          'idx_treks_route_id',
          'idx_treks_status',
          'idx_journal_pages_trip_id',
        ]),
      );
      expect(await migrated.quickCheck(), isTrue);
    });

    test('v12 → v13 迁移新建 roam_sessions 表与索引且保留旧数据', () async {
      final Directory temp = await Directory.systemTemp.createTemp(
        'focustrail_migration_v13',
      );
      final String path = p.join(temp.path, 'migrate.sqlite');
      addTearDown(() => temp.delete(recursive: true));

      final AppDatabase seed = AppDatabase(NativeDatabase(File(path)));
      await seed
          .into(seed.treks)
          .insert(
            TreksCompanion.insert(
              id: 'trek-old',
              routeId: 'wugongshan-classic',
              status: 'active',
              walkedMeters: 1200,
              focusSecondsTotal: 720,
              distractionCount: 0,
              abandonCount: 0,
              startedAt: '2026-11-20T10:00:00.000Z',
              updatedAt: '2026-11-20T10:00:00.000Z',
            ),
          );
      await seed.close();

      final sqlite.Database raw = sqlite.sqlite3.open(path);
      raw.execute('DROP INDEX IF EXISTS idx_roam_sessions_route_id');
      raw.execute('DROP TABLE IF EXISTS roam_sessions');
      raw.execute('PRAGMA user_version = 12');
      raw.dispose();

      final AppDatabase migrated = AppDatabase(NativeDatabase(File(path)));
      addTearDown(migrated.close);

      final List<QueryRow> tables = await migrated
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name = 'roam_sessions'",
          )
          .get();
      expect(tables, hasLength(1));
      final List<QueryRow> indexes = await migrated
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND name = 'idx_roam_sessions_route_id'",
          )
          .get();
      expect(indexes, hasLength(1));

      final TrekRow trek = await migrated.select(migrated.treks).getSingle();
      expect(trek.id, 'trek-old');
      expect(trek.walkedMeters, 1200);

      await migrated
          .into(migrated.roamSessions)
          .insert(
            RoamSessionsCompanion.insert(
              id: 'roam-after-migrate',
              routeId: 'roam:test:seed',
              placeId: 'test',
              seed: 'seed',
              startedAt: '2026-12-27T10:00:00.000Z',
              endedAt: '2026-12-27T10:05:00.000Z',
              distanceM: 100,
              effectiveSeconds: 60,
              durationMinutes: 5,
              timerMode: 'countdown',
              createdAt: '2026-12-27T10:00:00.000Z',
              encountersJson: const Value<String>('[]'),
            ),
          );
      expect(await migrated.select(migrated.roamSessions).get(), hasLength(1));
      expect(await migrated.quickCheck(), isTrue);
    });

    test('v13 → v14 迁移新建心愿 / 未来信 / 世界明信片三表与索引且保留旧数据', () async {
      final Directory temp = await Directory.systemTemp.createTemp(
        'focustrail_migration_v14',
      );
      final String path = p.join(temp.path, 'migrate.sqlite');
      addTearDown(() => temp.delete(recursive: true));

      final AppDatabase seed = AppDatabase(NativeDatabase(File(path)));
      await seed
          .into(seed.treks)
          .insert(
            TreksCompanion.insert(
              id: 'trek-v13',
              routeId: 'wugongshan-classic',
              status: 'active',
              walkedMeters: 2400,
              focusSecondsTotal: 1440,
              distractionCount: 0,
              abandonCount: 0,
              startedAt: '2026-12-20T10:00:00.000Z',
              updatedAt: '2026-12-20T10:00:00.000Z',
            ),
          );
      await seed.close();

      final sqlite.Database raw = sqlite.sqlite3.open(path);
      raw.execute('DROP INDEX IF EXISTS idx_aspirations_status');
      raw.execute('DROP INDEX IF EXISTS idx_future_letters_aspiration_id');
      raw.execute('DROP INDEX IF EXISTS idx_world_postcards_route_id');
      raw.execute('DROP INDEX IF EXISTS idx_world_postcards_created_at');
      raw.execute('DROP TABLE IF EXISTS aspirations');
      raw.execute('DROP TABLE IF EXISTS future_letters');
      raw.execute('DROP TABLE IF EXISTS world_postcards');
      raw.execute('PRAGMA user_version = 13');
      raw.dispose();

      final AppDatabase migrated = AppDatabase(NativeDatabase(File(path)));
      addTearDown(migrated.close);

      final List<QueryRow> tables = await migrated
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name IN ('aspirations', 'future_letters', 'world_postcards')",
          )
          .get();
      expect(
        tables.map((QueryRow row) => row.read<String>('name')).toSet(),
        <String>{'aspirations', 'future_letters', 'world_postcards'},
      );
      final List<QueryRow> indexes = await migrated
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND name IN ('idx_aspirations_status', "
            "'idx_future_letters_aspiration_id', "
            "'idx_world_postcards_route_id', "
            "'idx_world_postcards_created_at')",
          )
          .get();
      expect(indexes, hasLength(4));

      final TrekRow trek = await migrated.select(migrated.treks).getSingle();
      expect(trek.id, 'trek-v13');
      expect(trek.walkedMeters, 2400);

      await migrated
          .into(migrated.aspirations)
          .insert(
            AspirationsCompanion.insert(
              id: 'asp-after-migrate',
              kind: 'place',
              title: '京都',
              createdAt: '2026-12-28T10:00:00.000Z',
              updatedAt: '2026-12-28T10:00:00.000Z',
            ),
          );
      await migrated
          .into(migrated.futureLetters)
          .insert(
            FutureLettersCompanion.insert(
              id: 'letter-after-migrate',
              body: '做到那天，记得抬头看看。',
              createdAt: '2026-12-28T10:00:00.000Z',
            ),
          );
      await migrated
          .into(migrated.worldPostcards)
          .insert(
            WorldPostcardsCompanion.insert(
              id: 'postcard-after-migrate',
              routeId: 'wugongshan-classic',
              trekId: 'trek-v13',
              completionCount: 1,
              placeId: 'wugongshan',
              createdAt: '2026-12-28T10:00:00.000Z',
            ),
          );
      expect(await migrated.select(migrated.aspirations).get(), hasLength(1));
      expect(await migrated.select(migrated.futureLetters).get(), hasLength(1));
      expect(
        await migrated.select(migrated.worldPostcards).get(),
        hasLength(1),
      );
      expect(await migrated.quickCheck(), isTrue);
    });
  });
}
