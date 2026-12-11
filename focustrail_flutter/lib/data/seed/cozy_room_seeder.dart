import 'package:drift/drift.dart';

import '../../../domain/catalog/cozy_collectible_catalog.dart';
import '../../../domain/catalog/cozy_furniture_catalog.dart';
import '../../../domain/services/cozy_room_rules.dart';
import '../database/app_database.dart';

/// CozyRoom 首次 seed；已有 profile 时只补齐缺失记录，不覆盖用户状态。
class CozyRoomSeeder {
  CozyRoomSeeder(this.db);

  final AppDatabase db;

  Future<void> seed({required DateTime now}) async {
    await db.transaction(() async {
      final CozyProfileRow? profile = await (db.select(
        db.cozyProfiles,
      )..where((row) => row.id.equals(1))).getSingleOrNull();
      if (profile == null) {
        await db
            .into(db.cozyProfiles)
            .insert(
              const CozyProfilesCompanion(
                id: Value(1),
                seedVersion: Value(cozySeedVersion),
              ),
            );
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
        for (final id in initialCozyCollectibleIds) {
          await db
              .into(db.cozyUnlockedCollectibles)
              .insert(
                CozyUnlockedCollectiblesCompanion(collectibleId: Value(id)),
              );
        }
        final DateTime first = now.subtract(const Duration(days: 1));
        final DateTime second = now.subtract(const Duration(hours: 1));
        await _insertDiary(
          '搬进新卧室的第一天', // i18n-ignore: demo 种子内容
          '把阳光窗边的书桌摆好了，衣柜和三层抽屉柜也整整齐齐放进斜 45° 的小天地。以后每天的灵感和心情都可以记在这里！', // i18n-ignore: demo 种子内容
          '开心', // i18n-ignore: demo 种子内容
          first,
        );
        await _insertDiary(
          '夜晚的暖黄台灯', // i18n-ignore: demo 种子内容
          '试着点亮床头台灯，低多边形的小角落瞬间变得安静又温暖。', // i18n-ignore: demo 种子内容
          '平静', // i18n-ignore: demo 种子内容
          second,
        );
        return;
      }
      if (profile.seedVersion >= cozySeedVersion) return;
      final Set<String> furnitureIds = (await db.select(db.cozyFurniture).get())
          .map((row) => row.id)
          .toSet();
      for (final item in defaultCozyFurniture) {
        if (!furnitureIds.contains(item.id)) {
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
      }
      final Set<String> unlocked =
          (await db.select(db.cozyUnlockedCollectibles).get())
              .map((row) => row.collectibleId)
              .toSet();
      for (final id in initialCozyCollectibleIds) {
        if (!unlocked.contains(id)) {
          await db
              .into(db.cozyUnlockedCollectibles)
              .insert(
                CozyUnlockedCollectiblesCompanion(collectibleId: Value(id)),
              );
        }
      }
      await (db.update(
        db.cozyProfiles,
      )..where((row) => row.id.equals(1))).write(
        const CozyProfilesCompanion(seedVersion: Value(cozySeedVersion)),
      );
    });
  }

  Future<void> _insertDiary(
    String title,
    String content,
    String mood,
    DateTime time,
  ) async {
    final String iso = time.toIso8601String();
    await db
        .into(db.cozyDiaryEntries)
        .insert(
          CozyDiaryEntriesCompanion(
            title: Value(title),
            content: Value(content),
            mood: Value(mood),
            createdAt: Value(iso),
            updatedAt: Value(iso),
          ),
        );
  }
}
