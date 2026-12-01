import '../models/cozy_collectible.dart';

const List<CozyCollectible> cozyCollectibles = <CozyCollectible>[
  CozyCollectible(
    id: 'c_rocket',
    name: '低多边形火箭',
    category: '桌面摆件',
    description: '红白配色几何小火箭，放在抽屉第一格的童年梦。',
    price: 0,
    iconType: 'rocket',
  ),
  CozyCollectible(
    id: 'c_cat',
    name: '几何招财猫',
    category: '幸运好物',
    description: '用六个三角面拼出的奶白小猫，总在安静地看着卧室。',
    price: 0,
    iconType: 'cat',
  ),
  CozyCollectible(
    id: 'c_vinyl',
    name: '晴空黑胶唱片',
    category: '音乐记忆',
    description: '封套印着斜 45° 的海浪线条，适合夜晚配着台灯聆听。',
    price: 0,
    iconType: 'vinyl',
  ),
  CozyCollectible(
    id: 'c_camera',
    name: '复古胶片机',
    category: '旅行纪念',
    description: '珊瑚橙蒙皮的低多边形小相机，记录生活里的好天气。',
    price: 300,
    iconType: 'camera',
  ),
  CozyCollectible(
    id: 'c_globe',
    name: '水晶雪花球',
    category: '奇趣小物',
    description: '摇一摇就会飘起几何雪花的小玻璃球。',
    price: 450,
    iconType: 'globe',
  ),
  CozyCollectible(
    id: 'c_trophy',
    name: '阳光小金杯',
    category: '成就徽章',
    description: '送给每天认真记录心情和打理小屋的你。',
    price: 600,
    iconType: 'trophy',
  ),
  CozyCollectible(
    id: 'c_cactus',
    name: '迷你仙人掌',
    category: '植物标本',
    description: '陶土盆里的低多边形小刺球，几乎不用浇水。',
    price: 400,
    iconType: 'cactus',
  ),
  CozyCollectible(
    id: 'c_compass',
    name: '黄铜指南针',
    category: '探险收藏',
    description: '无论走到哪里，指针总会带你回到舒适的小窝。',
    price: 750,
    iconType: 'compass',
  ),
];

const Set<String> initialCozyCollectibleIds = <String>{
  'c_rocket',
  'c_cat',
  'c_vinyl',
};
