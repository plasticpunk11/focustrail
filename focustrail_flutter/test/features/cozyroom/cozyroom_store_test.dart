import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/store/web_memory_cozy_room_store.dart';
import 'package:focustrail_flutter/domain/catalog/cozy_collectible_catalog.dart';
import 'package:focustrail_flutter/domain/models/cozy_outfit.dart';
import 'package:focustrail_flutter/domain/models/cozy_profile.dart';
import 'package:focustrail_flutter/domain/services/cozy_room_rules.dart';

void main() {
  late WebMemoryCozyRoomStore store;
  DateTime now = DateTime(2026, 11, 27, 10);

  setUp(() async {
    now = DateTime(2026, 11, 27, 10);
    store = WebMemoryCozyRoomStore(clock: () => now);
    await store.ensureSeeded();
  });

  test('首次 seed 与源默认值一致', () async {
    expect(await store.watchProfile().first, const CozyProfile());
    expect(await store.watchFurniture().first, hasLength(7));
    expect(
      await store.watchUnlockedCollectibleIds().first,
      initialCozyCollectibleIds,
    );
    expect(await store.watchDiaryEntries().first, hasLength(2));
  });

  test('零宝箱不发金币，连续开启原子扣减', () async {
    expect((await store.openChest())!.coins, 350);
    expect((await store.openChest())!.collectibleId, 'c_globe');
    expect((await store.openChest())!.collectibleId, 'c_trophy');
    final before = await store.watchProfile().first;
    expect(await store.openChest(), isNull);
    final after = await store.watchProfile().first;
    expect(after.coins, before.coins);
    expect(after.unopenedChests, 0);
  });

  test('每日补给快速连点只生效一次并阻止时间回拨', () async {
    final results = await Future.wait<CozyClaimResult>(
      <Future<CozyClaimResult>>[
        for (int i = 0; i < 10; i += 1)
          store.claimDailyBonus(today: '2026-11-27'),
      ],
    );
    expect(
      results.where((result) => result == CozyClaimResult.claimed),
      hasLength(1),
    );
    final profile = await store.watchProfile().first;
    expect(profile.coins, 2600);
    expect(profile.unopenedChests, 4);
    expect(
      await store.claimDailyBonus(today: '2026-11-26'),
      CozyClaimResult.clockMovedBackwards,
    );
  });

  test('收集品扣款和解锁原子完成，不能重复购买', () async {
    expect(
      await store.unlockCollectible('c_camera', price: 300),
      CozyUnlockResult.unlocked,
    );
    final profile = await store.watchProfile().first;
    expect(profile.coins, 2100);
    expect(
      (await store.watchUnlockedCollectibleIds().first).contains('c_camera'),
      isTrue,
    );
    expect(
      await store.unlockCollectible('c_camera', price: 300),
      CozyUnlockResult.alreadyUnlocked,
    );
    expect((await store.watchProfile().first).coins, 2100);
    expect(
      await store.unlockCollectible('c_compass', price: 750),
      CozyUnlockResult.unlocked,
    );
    expect(
      await store.unlockCollectible('c_trophy', price: 600),
      CozyUnlockResult.unlocked,
    );
    expect(
      await store.unlockCollectible('c_cactus', price: 400),
      CozyUnlockResult.unlocked,
    );
    expect(
      await store.unlockCollectible('c_globe', price: 450),
      CozyUnlockResult.insufficientCoins,
    );
  });

  test('移动边界、占地和地毯重叠规则', () async {
    expect(
      await store.moveFurniture('wardrobe_main', -1, 0),
      CozyMoveResult.outOfBounds,
    );
    expect(
      await store.moveFurniture('wardrobe_main', 3, 0),
      CozyMoveResult.occupied,
    );
    expect(
      await store.moveFurniture('wardrobe_main', 2, 2),
      CozyMoveResult.moved,
    );
    expect(await store.moveFurniture('rug_center', 2, 2), CozyMoveResult.moved);
    expect(
      (await store.watchFurniture().first)
          .singleWhere((item) => item.id == 'wardrobe_main')
          .gx,
      2,
    );
  });

  test('换装、镜像和台灯状态可更新', () async {
    await store.updateOutfit(
      const CozyOutfit(
        hatId: 'crown_gold',
        hairId: 'ink_black',
        topColorId: 'sky',
        bottomColorId: 'charcoal',
      ),
    );
    expect((await store.watchProfile().first).hatId, 'crown_gold');
    await store.flipFurniture('wardrobe_main');
    expect(
      (await store.watchFurniture().first)
          .singleWhere((item) => item.id == 'wardrobe_main')
          .orientation,
      0,
    );
    await store.toggleFurnitureActive('lamp_warm');
    expect(
      (await store.watchFurniture().first)
          .singleWhere((item) => item.id == 'lamp_warm')
          .isActive,
      isFalse,
    );
  });

  test('日记编辑保留创建时间，删空后不重新 seed', () async {
    final original = (await store.watchDiaryEntries().first).first;
    now = now.add(const Duration(hours: 2));
    final edited = await store.saveDiary(
      id: original.id,
      title: '',
      content: '更新正文',
      mood: '灵感',
    );
    // 空标题按「未设置」存储（空串），展示层经 displayCozyDiaryTitle 回落
    // 当前语言的「无题随记」；存储值不再注入默认文案。
    expect(edited!.title, '');
    expect(edited.createdAt, original.createdAt);
    expect(edited.updatedAt, now);
    expect(
      await store.saveDiary(title: '空正文', content: '   ', mood: '开心'),
      isNull,
    );
    for (final entry in await store.watchDiaryEntries().first) {
      await store.deleteDiary(entry.id);
    }
    await store.ensureSeeded();
    expect(await store.watchDiaryEntries().first, isEmpty);
  });
}
