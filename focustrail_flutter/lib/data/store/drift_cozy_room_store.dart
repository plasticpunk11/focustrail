import 'package:drift/drift.dart';

import '../../../domain/catalog/cozy_collectible_catalog.dart';
import '../../../domain/catalog/cozy_furniture_catalog.dart';
import '../../../domain/models/cozy_diary_entry.dart';
import '../../../domain/models/cozy_furniture.dart';
import '../../../domain/models/cozy_outfit.dart';
import '../../../domain/models/cozy_profile.dart';
import '../../../domain/services/cozy_room_rules.dart';
import '../../../domain/services/cozy_room_store.dart';
import '../database/app_database.dart';
import '../seed/cozy_room_seeder.dart';

class DriftCozyRoomStore implements CozyRoomStore {
  DriftCozyRoomStore(this.db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase db;
  final DateTime Function() _clock;
  CozyRoomSeeder? _seeder;
  Future<void>? _seeding;

  CozyRoomSeeder get _seed => _seeder ??= CozyRoomSeeder(db);

  @override
  Future<void> ensureSeeded() => _seeding ??= _seed
      .seed(now: _clock())
      .whenComplete(() => _seeding = null);

  @override
  Stream<CozyProfile> watchProfile() async* {
    await ensureSeeded();
    yield* (db.select(
      db.cozyProfiles,
    )..where((row) => row.id.equals(1))).watchSingle().map(_profile);
  }

  @override
  Stream<List<CozyFurnitureItem>> watchFurniture() async* {
    await ensureSeeded();
    yield* db.select(db.cozyFurniture).watch().map(_furniture);
  }

  @override
  Stream<Set<String>> watchUnlockedCollectibleIds() async* {
    await ensureSeeded();
    yield* db
        .select(db.cozyUnlockedCollectibles)
        .watch()
        .map((rows) => rows.map((row) => row.collectibleId).toSet());
  }

  @override
  Stream<List<CozyDiaryEntry>> watchDiaryEntries() async* {
    await ensureSeeded();
    yield* (db.select(db.cozyDiaryEntries)
          ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
        .watch()
        .map(_diaries);
  }

  @override
  Future<CozyClaimResult> claimDailyBonus({required String today}) async {
    await ensureSeeded();
    return db.transaction(() async {
      final row = await _profileRow();
      final CozyProfile profile = _profile(row);
      final CozyClaimResult result = CozyRoomRules.dailyStatus(profile, today);
      if (result != CozyClaimResult.claimed) return result;
      final next = CozyRoomRules.claimDaily(profile, today);
      await _writeProfile(next);
      return result;
    });
  }

  @override
  Future<CozyReward?> openChest() async {
    await ensureSeeded();
    return db.transaction(() async {
      final profile = _profile(await _profileRow());
      if (profile.unopenedChests <= 0) return null;
      final Set<String> unlocked = await _unlocked();
      String? prize;
      for (final item in cozyCollectibles) {
        if (!unlocked.contains(item.id)) {
          prize = item.id;
          break;
        }
      }
      await _writeProfile(CozyRoomRules.openChest(profile, unlocked));
      if (prize != null) {
        await db
            .into(db.cozyUnlockedCollectibles)
            .insert(
              CozyUnlockedCollectiblesCompanion(collectibleId: Value(prize)),
              mode: InsertMode.insertOrIgnore,
            );
      }
      return CozyReward(coins: cozyChestCoins, collectibleId: prize);
    });
  }

  @override
  Future<CozyUnlockResult> unlockCollectible(
    String id, {
    required int price,
  }) async {
    await ensureSeeded();
    return db.transaction(() async {
      final profile = _profile(await _profileRow());
      final Set<String> unlocked = await _unlocked();
      final CozyUnlockResult result = CozyRoomRules.canUnlock(
        profile,
        id,
        unlocked,
        cozyCollectibles.map((item) => item.id),
      );
      if (result == CozyUnlockResult.insufficientCoins) return result;
      if (result != CozyUnlockResult.unlocked) return result;
      if (profile.coins < price) return CozyUnlockResult.insufficientCoins;
      await _writeProfile(profile.copyWith(coins: profile.coins - price));
      await db
          .into(db.cozyUnlockedCollectibles)
          .insert(CozyUnlockedCollectiblesCompanion(collectibleId: Value(id)));
      return result;
    });
  }

  @override
  Future<void> updateOutfit(CozyOutfit outfit) async {
    await ensureSeeded();
    await db.transaction(() async {
      final profile = _profile(await _profileRow());
      await _writeProfile(
        profile.copyWith(
          hatId: outfit.hatId,
          hairId: outfit.hairId,
          topColorId: outfit.topColorId,
          bottomColorId: outfit.bottomColorId,
        ),
      );
    });
  }

  @override
  Future<CozyMoveResult> moveFurniture(String id, int gx, int gy) async {
    await ensureSeeded();
    return db.transaction(() async {
      final items = _furniture(await db.select(db.cozyFurniture).get());
      final result = CozyRoomRules.canMove(items, id, gx, gy);
      if (result == CozyMoveResult.moved) {
        await (db.update(db.cozyFurniture)..where((row) => row.id.equals(id)))
            .write(CozyFurnitureCompanion(gx: Value(gx), gy: Value(gy)));
      }
      return result;
    });
  }

  @override
  Future<void> flipFurniture(String id) async {
    await ensureSeeded();
    await db.transaction(() async {
      final row = await (db.select(
        db.cozyFurniture,
      )..where((item) => item.id.equals(id))).getSingleOrNull();
      if (row == null) return;
      await (db.update(
        db.cozyFurniture,
      )..where((item) => item.id.equals(id))).write(
        CozyFurnitureCompanion(orientation: Value(1 - row.orientation)),
      );
    });
  }

  @override
  Future<void> toggleFurnitureActive(String id) async {
    await ensureSeeded();
    await db.transaction(() async {
      final row = await (db.select(
        db.cozyFurniture,
      )..where((item) => item.id.equals(id))).getSingleOrNull();
      if (row == null) return;
      await (db.update(db.cozyFurniture)..where((item) => item.id.equals(id)))
          .write(CozyFurnitureCompanion(isActive: Value(!row.isActive)));
    });
  }

  @override
  Future<void> resetLayout() async {
    await ensureSeeded();
    await db.transaction(() async {
      await db.delete(db.cozyFurniture).go();
      for (final item in defaultCozyFurniture) {
        await db
            .into(db.cozyFurniture)
            .insert(
              CozyFurnitureCompanion(
                id: Value(item.id),
                type: Value(item.type.wire),
                gx: Value(item.gx),
                gy: Value(item.gy),
                orientation: Value(item.orientation),
                isActive: Value(item.isActive),
              ),
            );
      }
    });
  }

  @override
  Future<CozyDiaryEntry?> saveDiary({
    int? id,
    required String title,
    required String content,
    required String mood,
  }) async {
    await ensureSeeded();
    final draft = CozyRoomRules.normalizeDiary(title, content);
    if (draft.content.isEmpty) return null;
    final DateTime timestamp = _clock();
    final String now = timestamp.toIso8601String();
    return db.transaction(() async {
      if (id == null) {
        final int newId = await db
            .into(db.cozyDiaryEntries)
            .insert(
              CozyDiaryEntriesCompanion(
                title: Value(draft.title),
                content: Value(draft.content),
                mood: Value(mood),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
        return CozyDiaryEntry(
          id: newId,
          title: draft.title,
          content: draft.content,
          mood: mood,
          createdAt: timestamp,
          updatedAt: timestamp,
        );
      }
      final row = await (db.select(
        db.cozyDiaryEntries,
      )..where((entry) => entry.id.equals(id))).getSingleOrNull();
      if (row == null) return null;
      await (db.update(
        db.cozyDiaryEntries,
      )..where((entry) => entry.id.equals(id))).write(
        CozyDiaryEntriesCompanion(
          title: Value(draft.title),
          content: Value(draft.content),
          mood: Value(mood),
          updatedAt: Value(now),
        ),
      );
      return CozyDiaryEntry(
        id: id,
        title: draft.title,
        content: draft.content,
        mood: mood,
        createdAt: DateTime.parse(row.createdAt),
        updatedAt: DateTime.parse(now),
      );
    });
  }

  @override
  Future<void> deleteDiary(int id) async {
    await ensureSeeded();
    await (db.delete(
      db.cozyDiaryEntries,
    )..where((row) => row.id.equals(id))).go();
  }

  Future<CozyProfileRow> _profileRow() async {
    final row = await (db.select(
      db.cozyProfiles,
    )..where((profile) => profile.id.equals(1))).getSingle();
    return row;
  }

  Future<void> _writeProfile(CozyProfile profile) async {
    await (db.update(db.cozyProfiles)..where((row) => row.id.equals(1))).write(
      CozyProfilesCompanion(
        coins: Value(profile.coins),
        hatId: Value(profile.hatId),
        hairId: Value(profile.hairId),
        topColorId: Value(profile.topColorId),
        bottomColorId: Value(profile.bottomColorId),
        unopenedChests: Value(profile.unopenedChests),
        lastDailyBonusDate: Value(profile.lastDailyBonusDate),
        seedVersion: Value(profile.seedVersion),
      ),
    );
  }

  Future<Set<String>> _unlocked() async =>
      (await db.select(db.cozyUnlockedCollectibles).get())
          .map((row) => row.collectibleId)
          .toSet();

  List<CozyFurnitureItem> _furniture(List<CozyFurnitureRow> rows) => rows
      .map(
        (row) => CozyFurnitureItem(
          id: row.id,
          type: CozyFurnitureType.fromWire(row.type),
          gx: row.gx,
          gy: row.gy,
          orientation: row.orientation,
          isActive: row.isActive,
        ),
      )
      .toList();

  CozyProfile _profile(CozyProfileRow row) => CozyProfile(
    id: row.id,
    coins: row.coins,
    hatId: row.hatId,
    hairId: row.hairId,
    topColorId: row.topColorId,
    bottomColorId: row.bottomColorId,
    unopenedChests: row.unopenedChests,
    lastDailyBonusDate: row.lastDailyBonusDate,
    seedVersion: row.seedVersion,
  );

  List<CozyDiaryEntry> _diaries(List<CozyDiaryEntryRow> rows) => rows
      .map(
        (row) => CozyDiaryEntry(
          id: row.id,
          title: row.title,
          content: row.content,
          mood: row.mood,
          createdAt: DateTime.parse(row.createdAt),
          updatedAt: DateTime.parse(row.updatedAt),
        ),
      )
      .toList();
}
