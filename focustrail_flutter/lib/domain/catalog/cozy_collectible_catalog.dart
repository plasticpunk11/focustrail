import '../models/cozy_collectible.dart';

/// 收集品目录：只保留稳定 id 与价格/图标等数据。
///
/// 名称/分类/描述属于展示文案，在 UI 层按 id 查 ARB
/// （见 `features/cozyroom/ui/cozy_catalog_l10n.dart`，多语言计划 D1/D6）。
const List<CozyCollectible> cozyCollectibles = <CozyCollectible>[
  CozyCollectible(id: 'c_rocket', price: 0, iconType: 'rocket'),
  CozyCollectible(id: 'c_cat', price: 0, iconType: 'cat'),
  CozyCollectible(id: 'c_vinyl', price: 0, iconType: 'vinyl'),
  CozyCollectible(id: 'c_camera', price: 300, iconType: 'camera'),
  CozyCollectible(id: 'c_globe', price: 450, iconType: 'globe'),
  CozyCollectible(id: 'c_trophy', price: 600, iconType: 'trophy'),
  CozyCollectible(id: 'c_cactus', price: 400, iconType: 'cactus'),
  CozyCollectible(id: 'c_compass', price: 750, iconType: 'compass'),
];

const Set<String> initialCozyCollectibleIds = <String>{
  'c_rocket',
  'c_cat',
  'c_vinyl',
};
