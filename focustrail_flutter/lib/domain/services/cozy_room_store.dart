import '../models/cozy_diary_entry.dart';
import '../models/cozy_furniture.dart';
import '../models/cozy_outfit.dart';
import '../models/cozy_profile.dart';
import 'cozy_room_rules.dart';

/// CozyRoom 持久化门面。实现必须保证奖励/扣款事务原子性。
abstract interface class CozyRoomStore {
  Future<void> ensureSeeded();
  Stream<CozyProfile> watchProfile();
  Stream<List<CozyFurnitureItem>> watchFurniture();
  Stream<Set<String>> watchUnlockedCollectibleIds();
  Stream<List<CozyDiaryEntry>> watchDiaryEntries();

  Future<CozyClaimResult> claimDailyBonus({required String today});
  Future<CozyReward?> openChest();
  Future<CozyUnlockResult> unlockCollectible(String id, {required int price});
  Future<void> updateOutfit(CozyOutfit outfit);
  Future<CozyMoveResult> moveFurniture(String id, int gx, int gy);
  Future<void> flipFurniture(String id);
  Future<void> toggleFurnitureActive(String id);
  Future<void> resetLayout();
  Future<CozyDiaryEntry?> saveDiary({
    int? id,
    required String title,
    required String content,
    required String mood,
  });
  Future<void> deleteDiary(int id);
}
