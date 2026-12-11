/// 首页策展内容引用的路线 id 清单。
///
/// 这些 id 与 `assets/data/routes.json` 强耦合：目录改名或删线后，对应卡片
/// 会**静默消失**（`routeById` 返回 null 后整卡被过滤），既没有告警也没有
/// 测试锚点。集中在这里 + `test/features/home/curated_routes_test.dart`
/// 的 seed 校验，让漂移在 CI 直接失败（A3-home-03）。
abstract final class CuratedRouteIds {
  /// 「结伴徒步」入口在没有进行中路线时的默认回退路线。
  static const String partyFallback = 'wugongshan-classic';

  /// 精选编辑位（首页「编辑手记」横滑）。
  static const List<String> editorialPicks = <String>[
    'tour-du-mont-blanc',
    'fuji-yoshida',
    'kailash-kora',
  ];

  /// 世界路线横滑架。
  static const List<String> worldShelf = <String>[
    'wugongshan-classic',
    'camino-frances',
    'everest-ebc',
    'xiangshan-loop',
  ];

  /// 季节卡引用的路线。
  static const List<String> seasonal = <String>[
    'kula-kangri',
    'xiangshan-loop',
    'wugongshan-classic',
    'fuji-yoshida',
  ];

  /// 心情卡引用的路线。
  static const List<String> moods = <String>[
    'wugongshan-classic',
    'camino-frances',
    'everest-ebc',
    'xiangshan-loop',
  ];

  /// 全部被策展内容引用的 id（测试与 seed 校验用）。
  static const List<String> all = <String>[
    ...editorialPicks,
    ...worldShelf,
    ...seasonal,
    ...moods,
  ];
}
