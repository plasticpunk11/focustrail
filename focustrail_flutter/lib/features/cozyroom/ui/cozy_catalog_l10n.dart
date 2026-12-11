import '../../../l10n/generated/app_localizations.dart';

/// CozyRoom 目录的展示文案解析。
///
/// 领域层只保留稳定 id（见 `domain/catalog/cozy_*_catalog.dart`），名称/分类/
/// 描述在这里按 id 查 ARB（多语言计划 D1/D6）；中文值与迁移前逐字一致。
/// 未知 id 回落到 id 本身，避免出现空白。

/// 收集品名称。
String cozyCollectibleName(AppLocalizations l10n, String id) => switch (id) {
  'c_rocket' => l10n.cozyCollectibleRocketName,
  'c_cat' => l10n.cozyCollectibleCatName,
  'c_vinyl' => l10n.cozyCollectibleVinylName,
  'c_camera' => l10n.cozyCollectibleCameraName,
  'c_globe' => l10n.cozyCollectibleGlobeName,
  'c_trophy' => l10n.cozyCollectibleTrophyName,
  'c_cactus' => l10n.cozyCollectibleCactusName,
  'c_compass' => l10n.cozyCollectibleCompassName,
  _ => id,
};

/// 收集品分类。
String cozyCollectibleCategory(AppLocalizations l10n, String id) =>
    switch (id) {
      'c_rocket' => l10n.cozyCollectibleRocketCategory,
      'c_cat' => l10n.cozyCollectibleCatCategory,
      'c_vinyl' => l10n.cozyCollectibleVinylCategory,
      'c_camera' => l10n.cozyCollectibleCameraCategory,
      'c_globe' => l10n.cozyCollectibleGlobeCategory,
      'c_trophy' => l10n.cozyCollectibleTrophyCategory,
      'c_cactus' => l10n.cozyCollectibleCactusCategory,
      'c_compass' => l10n.cozyCollectibleCompassCategory,
      _ => id,
    };

/// 收集品详情描述。
String cozyCollectibleDescription(AppLocalizations l10n, String id) =>
    switch (id) {
      'c_rocket' => l10n.cozyCollectibleRocketDescription,
      'c_cat' => l10n.cozyCollectibleCatDescription,
      'c_vinyl' => l10n.cozyCollectibleVinylDescription,
      'c_camera' => l10n.cozyCollectibleCameraDescription,
      'c_globe' => l10n.cozyCollectibleGlobeDescription,
      'c_trophy' => l10n.cozyCollectibleTrophyDescription,
      'c_cactus' => l10n.cozyCollectibleCactusDescription,
      'c_compass' => l10n.cozyCollectibleCompassDescription,
      _ => id,
    };

/// 装扮名（帽子/发型/上衣/下装的 id 目前全局唯一，故共用一张表）。
String cozyOutfitName(AppLocalizations l10n, String id) => switch (id) {
  'none' => l10n.cozyOutfitHatNone,
  'beanie_coral' => l10n.cozyOutfitHatBeanieCoral,
  'cap_sky' => l10n.cozyOutfitHatCapSky,
  'crown_gold' => l10n.cozyOutfitHatCrownGold,
  'beret_mint' => l10n.cozyOutfitHatBeretMint,
  'bob_brown' => l10n.cozyOutfitHairBobBrown,
  'sunny_blonde' => l10n.cozyOutfitHairSunnyBlonde,
  'ink_black' => l10n.cozyOutfitHairInkBlack,
  'berry_pink' => l10n.cozyOutfitHairBerryPink,
  'coral' => l10n.cozyOutfitTopCoral,
  'sky' => l10n.cozyOutfitTopSky,
  'sunny' => l10n.cozyOutfitTopSunny,
  'mint' => l10n.cozyOutfitTopMint,
  'lavender' => l10n.cozyOutfitTopLavender,
  'denim' => l10n.cozyOutfitBottomDenim,
  'charcoal' => l10n.cozyOutfitBottomCharcoal,
  'khaki' => l10n.cozyOutfitBottomKhaki,
  'cream' => l10n.cozyOutfitBottomCream,
  _ => id,
};
