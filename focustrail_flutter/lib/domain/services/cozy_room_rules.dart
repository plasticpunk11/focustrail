import '../models/cozy_diary_entry.dart';
import '../models/cozy_furniture.dart';
import '../models/cozy_profile.dart';

const int cozySeedVersion = 1;
const int cozyGridSize = 7;
const int cozyDailyCoins = 200;
const int cozyChestCoins = 350;
const int cozyMaxChests = 9;

enum CozyMoveResult { moved, outOfBounds, occupied, notFound }

enum CozyClaimResult { claimed, alreadyClaimed, clockMovedBackwards }

enum CozyUnlockResult { unlocked, alreadyUnlocked, insufficientCoins, notFound }

enum CozyDiarySaveResult { saved, emptyContent }

class CozyReward {
  const CozyReward({required this.coins, this.collectibleId});
  final int coins;
  final String? collectibleId;
}

/// IO 与 Web 共用的纯规则；不依赖 Flutter 或数据库。
abstract final class CozyRoomRules {
  static CozyProfile claimDaily(CozyProfile profile, String today) {
    final String? last = profile.lastDailyBonusDate;
    if (last != null && last == today) return profile;
    if (last != null && today.compareTo(last) < 0) return profile;
    return profile.copyWith(
      coins: profile.coins + cozyDailyCoins,
      unopenedChests: (profile.unopenedChests + 1).clamp(0, cozyMaxChests),
      lastDailyBonusDate: today,
    );
  }

  static CozyClaimResult dailyStatus(CozyProfile profile, String today) {
    final String? last = profile.lastDailyBonusDate;
    if (last == today) return CozyClaimResult.alreadyClaimed;
    if (last != null && today.compareTo(last) < 0) {
      return CozyClaimResult.clockMovedBackwards;
    }
    return CozyClaimResult.claimed;
  }

  static CozyProfile openChest(CozyProfile profile, Set<String> unlocked) {
    if (profile.unopenedChests <= 0) return profile;
    return profile.copyWith(
      coins: profile.coins + cozyChestCoins,
      unopenedChests: profile.unopenedChests - 1,
    );
  }

  static CozyUnlockResult canUnlock(
    CozyProfile profile,
    String id,
    Set<String> unlocked,
    Iterable<String> knownIds,
  ) {
    if (!knownIds.contains(id)) return CozyUnlockResult.notFound;
    if (unlocked.contains(id)) return CozyUnlockResult.alreadyUnlocked;
    return CozyUnlockResult.unlocked;
  }

  static CozyMoveResult canMove(
    List<CozyFurnitureItem> items,
    String id,
    int gx,
    int gy,
  ) {
    if (gx < 0 || gy < 0 || gx >= cozyGridSize || gy >= cozyGridSize) {
      return CozyMoveResult.outOfBounds;
    }
    final CozyFurnitureItem? target = items
        .where((item) => item.id == id)
        .firstOrNull;
    if (target == null) return CozyMoveResult.notFound;
    if (!target.type.isGroundLayer &&
        items.any(
          (item) =>
              item.id != id &&
              !item.type.isGroundLayer &&
              item.gx == gx &&
              item.gy == gy,
        )) {
      return CozyMoveResult.occupied;
    }
    return CozyMoveResult.moved;
  }

  static CozyDiaryDraft normalizeDiary(String title, String content) {
    final String cleanTitle = title.trim();
    return CozyDiaryDraft(
      title: cleanTitle.isEmpty ? '无题随记' : cleanTitle,
      content: content.trim(),
      mood: '开心',
    );
  }
}
