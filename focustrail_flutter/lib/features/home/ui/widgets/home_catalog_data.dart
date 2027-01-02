import '../../../../domain/models/route.dart';
import '../../../../l10n/generated/app_localizations.dart';

// ---------------------------------------------------------------------------
// 编辑策划数据（仅旅程页使用）
// ---------------------------------------------------------------------------

class HomeSeasonPick {
  const HomeSeasonPick({
    required this.season,
    required this.kicker,
    required this.title,
    required this.desc,
    required this.routeId,
  });

  /// 卡片左上角季节短标签（demo `homeSeasonNSeason`）。
  final String season;
  final String kicker;
  final String title;
  final String desc;
  final String routeId;
}

class HomeMood {
  const HomeMood(this.title, this.routeId);
  final String title;
  final String routeId;
}

class HomePick {
  const HomePick(this.route, this.quote);
  final Route route;
  final String quote;
}

List<HomeSeasonPick> homeSeasonalPicks(AppLocalizations l10n) =>
    <HomeSeasonPick>[
      HomeSeasonPick(
        season: l10n.homeSeason1Season,
        kicker: l10n.homeSeason1Kicker,
        title: l10n.homeSeason1Title,
        desc: l10n.homeSeason1Desc,
        routeId: 'everest-ebc',
      ),
      HomeSeasonPick(
        season: l10n.homeSeason2Season,
        kicker: l10n.homeSeason2Kicker,
        title: l10n.homeSeason2Title,
        desc: l10n.homeSeason2Desc,
        routeId: 'xiangshan-loop',
      ),
      HomeSeasonPick(
        season: l10n.homeSeason3Season,
        kicker: l10n.homeSeason3Kicker,
        title: l10n.homeSeason3Title,
        desc: l10n.homeSeason3Desc,
        routeId: 'wugongshan-classic',
      ),
      HomeSeasonPick(
        season: l10n.homeSeason4Season,
        kicker: l10n.homeSeason4Kicker,
        title: l10n.homeSeason4Title,
        desc: l10n.homeSeason4Desc,
        routeId: 'fuji-yoshida',
      ),
    ];

List<HomeMood> homeMoods(AppLocalizations l10n) => <HomeMood>[
  HomeMood(l10n.homeMoodCloudSea, 'wugongshan-classic'),
  HomeMood(l10n.homeMoodPilgrimage, 'camino-frances'),
  HomeMood(l10n.homeMoodSnowline, 'everest-ebc'),
  HomeMood(l10n.homeMoodDayHike, 'xiangshan-loop'),
];

const List<String> homeEditorialPickIds = <String>[
  'tour-du-mont-blanc',
  'fuji-yoshida',
  'kailash-kora',
];

const List<String> homeWorldShelfIds = <String>[
  'yubeng-trek',
  'tour-du-mont-blanc',
  'everest-ebc',
  'camino-frances',
  'fuji-yoshida',
  'kailash-kora',
];

/// 路线卡编辑文案与底部手记共用的句子池（书籍 / 名言 / 诗句）。
/// 每次冷启动按下标洗牌（见 `_HomeViewState._quoteOrder`），为各卡分配不同句子。
List<String> homeEditorialQuotes(AppLocalizations l10n) => <String>[
  l10n.homeQuote1,
  l10n.homeQuote2,
  l10n.homeQuote3,
  l10n.homeQuote4,
  l10n.homeQuote5,
  l10n.homeQuote6,
  l10n.homeQuote7,
  l10n.homeQuote8,
  l10n.homeQuote9,
  l10n.homeQuote10,
  l10n.homeQuote11,
  l10n.homeQuote12,
];
