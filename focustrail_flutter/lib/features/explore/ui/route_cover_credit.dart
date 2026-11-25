/// 路线封面照片的作者与许可信息（CC 授权素材需保留署名）。
class RouteCoverCredit {
  const RouteCoverCredit({
    required this.author,
    required this.license,
    required this.source,
    this.sourceUrl,
  });

  final String author;
  final String license;
  final String source;
  final String? sourceUrl;

  String get summary => '$author · $license · $source';
}

/// routeId → 封面照片署名。
const Map<String, RouteCoverCredit> routeCoverCredits =
    <String, RouteCoverCredit>{
      'wugongshan-classic': RouteCoverCredit(
        author: 'Huangdan2060',
        license: 'CC0',
        source: 'Wikimedia Commons',
        sourceUrl:
            'https://commons.wikimedia.org/wiki/File:Wugong_Mountains,_17_June_2018,_Picture1.jpg',
      ),
      'xiangshan-loop': RouteCoverCredit(
        author: 'Yinan Chen',
        license: 'Public Domain',
        source: 'Wikimedia Commons',
        sourceUrl:
            'https://commons.wikimedia.org/wiki/File:Gfp-beijing-hills-near-beijing.jpg',
      ),
      'fuji-yoshida': RouteCoverCredit(
        author: 'Photos of Japan',
        license: 'CC0',
        source: 'Wikimedia Commons',
        sourceUrl:
            'https://commons.wikimedia.org/wiki/File:Mt._Fuji_Yoshida_Trail_Jun_21_621am.jpg',
      ),
      'camino-sarria': RouteCoverCredit(
        author: 'tunante80',
        license: 'Public Domain',
        source: 'Wikimedia Commons',
        sourceUrl:
            'https://commons.wikimedia.org/wiki/File:O_m%C3%A1xico_Cami%C3%B1o_Xacobeo_(18703502189).jpg',
      ),
      'gedisi-canyon': RouteCoverCredit(
        author: 'hoyo jo',
        license: 'Pexels License',
        source: 'Pexels',
        sourceUrl:
            'https://www.pexels.com/photo/scenic-mountain-valley-in-autumn-sunshine-35454379/',
      ),
      'yubeng-trek': RouteCoverCredit(
        author: 'kimbridges',
        license: 'CC BY-SA 3.0',
        source: 'Wikimedia Commons',
        sourceUrl:
            'https://commons.wikimedia.org/wiki/File:Approaching_Yubeng_through_the_Rhododendrons_-_panoramio.jpg',
      ),
      'kailash-kora': RouteCoverCredit(
        author: 'Amitbalani',
        license: 'CC0',
        source: 'Wikimedia Commons',
        sourceUrl:
            'https://commons.wikimedia.org/wiki/File:Mount_Kailash_with_coulds.jpg',
      ),
      'everest-ebc': RouteCoverCredit(
        author: 'Vyacheslav Argenberg',
        license: 'CC BY 4.0',
        source: 'Wikimedia Commons',
        sourceUrl:
            'https://commons.wikimedia.org/wiki/File:Everest,_Himalayas.jpg',
      ),
      'tour-du-mont-blanc': RouteCoverCredit(
        author: 'Yann Forget',
        license: 'CC BY-SA 4.0',
        source: 'Wikimedia Commons',
        sourceUrl:
            'https://commons.wikimedia.org/wiki/File:Mont-Blanc,_Mont_Tondu,_Aiguille_des_Glaciers.jpg',
      ),
      'kula-kangri': RouteCoverCredit(
        author: 'Mars You',
        license: 'Pexels License',
        source: 'Pexels',
        sourceUrl:
            'https://www.pexels.com/photo/kula-kangri-mountain-in-the-himalayas-14038834/',
      ),
    };