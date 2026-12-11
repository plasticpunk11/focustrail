import 'dart:io';

import 'package:drift/drift.dart' show QueryRow;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/store/drift_cozy_room_store.dart';
import 'package:focustrail_flutter/domain/services/cozy_room_rules.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Drift 仓库与 Web 共享奖励、防连点和日记规则', () async {
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    final DriftCozyRoomStore store = DriftCozyRoomStore(
      db,
      clock: () => DateTime(2026, 11, 27, 10),
    );
    await store.ensureSeeded();
    expect((await store.watchProfile().first).coins, 2400);
    final results = await Future.wait<CozyClaimResult>(
      <Future<CozyClaimResult>>[
        for (int i = 0; i < 8; i += 1)
          store.claimDailyBonus(today: '2026-11-27'),
      ],
    );
    expect(
      results.where((result) => result == CozyClaimResult.claimed),
      hasLength(1),
    );
    expect((await store.watchProfile().first).coins, 2600);
    expect(
      await store.unlockCollectible('c_camera', price: 300),
      CozyUnlockResult.unlocked,
    );
    expect((await store.watchProfile().first).coins, 2300);
    for (int i = 0; i < 4; i += 1) {
      await store.openChest();
    }
    final before = await store.watchProfile().first;
    expect(await store.openChest(), isNull);
    expect((await store.watchProfile().first).coins, before.coins);

    final original = (await store.watchDiaryEntries().first).first;
    final edited = await store.saveDiary(
      id: original.id,
      title: '编辑',
      content: '新内容',
      mood: '灵感',
    );
    expect(edited!.createdAt, original.createdAt);
    expect(edited.updatedAt, isNot(original.updatedAt));
    for (final entry in await store.watchDiaryEntries().first) {
      await store.deleteDiary(entry.id);
    }
    await store.ensureSeeded();
    expect(await store.watchDiaryEntries().first, isEmpty);
  });

  test('v2 旧库迁移到当前版本只新增 CozyRoom 表并保留 FocusTrail 数据', () async {
    final Directory temp = Directory.systemTemp.createTempSync('cozyroom-v2-');
    addTearDown(() => temp.deleteSync(recursive: true));
    final File file = File('${temp.path}/v2.sqlite');
    final Database raw = sqlite3.open(file.path);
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
        cloud_synced_email TEXT,
        last_synced_at TEXT,
        screen_always_on INTEGER NOT NULL DEFAULT 1,
        PRIMARY KEY (id)
      )
    ''');
    raw.execute("INSERT INTO app_settings (id, nickname) VALUES (1, '保留昵称')");
    raw.execute('''
      CREATE TABLE app_state (
        id INTEGER NOT NULL DEFAULT 1,
        has_seen_onboarding INTEGER NOT NULL DEFAULT 0,
        is_pro INTEGER NOT NULL DEFAULT 0,
        streak_days INTEGER NOT NULL DEFAULT 0,
        last_active_date TEXT NOT NULL DEFAULT '',
        last_tag_id TEXT NOT NULL DEFAULT 'tag-work',
        last_timer_mode TEXT NOT NULL DEFAULT 'countdown',
        active_focus_snapshot TEXT,
        PRIMARY KEY (id)
      )
    ''');
    raw.execute(
      'INSERT INTO app_state (id, has_seen_onboarding) VALUES (1, 1)',
    );
    raw.execute('''
      CREATE TABLE journal_entries (
        id TEXT NOT NULL PRIMARY KEY,
        route_id TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        mood TEXT NOT NULL,
        weather TEXT NOT NULL,
        created_at TEXT NOT NULL,
        location_label TEXT,
        elevation_m REAL,
        session_id TEXT,
        is_auto_generated INTEGER NOT NULL DEFAULT 0
      )
    ''');
    raw.execute(
      '''INSERT INTO journal_entries (id, route_id, title, content, mood, weather, created_at)
      VALUES ('journal-keep', 'route-keep', '保留日记', '正文', '平静', '晴朗微风', '2026-11-28T09:00:00')''',
    );
    raw.execute('''
      CREATE TABLE souvenirs (
        souvenir_id TEXT NOT NULL PRIMARY KEY
      )
    ''');
    raw.execute(
      '''INSERT INTO souvenirs (souvenir_id) VALUES ('souvenir-keep')''',
    );
    raw.execute('PRAGMA user_version = 2');
    raw.dispose();

    final AppDatabase migrated = AppDatabase(NativeDatabase(file));
    addTearDown(migrated.close);
    expect(
      (await migrated.select(migrated.appSettings).getSingle()).nickname,
      '保留昵称',
    );
    expect(
      (await migrated.select(migrated.appState).getSingle()).hasSeenOnboarding,
      isTrue,
    );
    expect(
      (await migrated.select(migrated.journalEntries).getSingle()).title,
      '保留日记',
    );
    expect(
      (await migrated.select(migrated.souvenirs).getSingle()).souvenirId,
      'souvenir-keep',
    );
    final QueryRow version = await migrated
        .customSelect('PRAGMA user_version')
        .getSingle();
    // 目标版本随 schema 演进变化（现为 9），从迁移后实例推导而非硬编码。
    expect(version.read<int>('user_version'), migrated.schemaVersion);
    expect(await migrated.select(migrated.cozyProfiles).get(), isEmpty);
    final DriftCozyRoomStore store = DriftCozyRoomStore(migrated);
    await store.ensureSeeded();
    expect(await migrated.select(migrated.cozyProfiles).get(), hasLength(1));
    expect(await migrated.select(migrated.cozyFurniture).get(), hasLength(7));
    expect(
      await migrated.select(migrated.cozyDiaryEntries).get(),
      hasLength(2),
    );
  });

  test('clearAllData 删除新表，下次访问重新初始化', () async {
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    final DriftCozyRoomStore store = DriftCozyRoomStore(db);
    await store.ensureSeeded();
    await db.clearAllData();
    expect(await db.select(db.cozyProfiles).get(), isEmpty);
    await store.ensureSeeded();
    expect((await store.watchProfile().first).coins, 2400);
    expect(await store.watchDiaryEntries().first, hasLength(2));
  });
}
