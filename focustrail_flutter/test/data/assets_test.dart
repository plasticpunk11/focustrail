import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('打包资产', () {
    test('10 款字体与 66 张图片均可从 asset bundle 读取', () async {
      const List<String> fonts = <String>[
        'assets/fonts/AlloVariable.ttf',
        'assets/fonts/PlusJakartaSans-Variable.ttf',
        'assets/fonts/PlayfairDisplay-Variable.ttf',
        'assets/fonts/PlayfairDisplay-Italic-Variable.ttf',
        'assets/fonts/JetBrainsMono-Variable.ttf',
        // P5：CJK 按语言子集化（tool/fonts/subset_fonts.py）。
        'assets/fonts/NotoSansSC-Subset.ttf',
        'assets/fonts/NotoSansTC-Subset.ttf',
        'assets/fonts/NotoSansJP-Subset.ttf',
        // P1-1：NotoSerifSC 只用 assets/journal/fonts/ 下的全量版（子集码位被其完全包含）。
        'assets/fonts/NotoSerifTC-Subset.ttf',
        'assets/fonts/NotoSerifJP-Subset.ttf',
      ];
      for (final String path in fonts) {
        final ByteData data = await rootBundle.load(path);
        expect(data.lengthInBytes, greaterThan(100000), reason: path);
      }

      const List<String> images = <String>[
        'assets/images/photo_canyon_stream_1795263782009.jpg',
        'assets/images/photo_glacier_lake_1795263781697.jpg',
        'assets/images/photo_pilgrim_stonepath_1795263781643.jpg',
        'assets/images/photo_ridge_sunrise_1795263782120.jpg',
        'assets/images/photo_volcano_gravel_1795263782445.jpg',
        'assets/images/route_alpine_snow_1795256401267.jpg',
        'assets/images/route_pilgrim_valley_1795256400874.jpg',
        'assets/images/route_wugongshan_1795256401142.jpg',
        'assets/images/splash_mist_forest_1795256401111.jpg',
        'assets/images/route_cover_wugongshan-classic.jpg',
        'assets/images/route_cover_xiangshan-loop.jpg',
        'assets/images/route_cover_fuji-yoshida.jpg',
        'assets/images/route_cover_camino-sarria.jpg',
        'assets/images/route_cover_yubeng-trek.jpg',
        'assets/images/route_cover_kailash-kora.jpg',
        'assets/images/route_cover_everest-ebc.jpg',
        'assets/images/route_cover_tour-du-mont-blanc.jpg',
        'assets/images/route_cover_fitz-roy.jpg',
        'assets/images/route_cover_milford-track.jpg',
        'assets/images/route_cover_tongariro-crossing.jpg',
        'assets/images/route_cover_alta-via-1.jpg',
        'assets/images/route_cover_bryce-queens-garden.jpg',
        'assets/images/route_cover_camino-frances.jpg',
        'assets/images/route_cover_cinque-terre.jpg',
        'assets/images/route_cover_great-ocean-walk.jpg',
        'assets/images/route_cover_huangshan.jpg',
        'assets/images/route_cover_inca-trail.jpg',
        'assets/images/route_cover_kalalau-trail.jpg',
        'assets/images/route_cover_kilimanjaro-machame.jpg',
        'assets/images/route_cover_kumano-nakahechi.jpg',
        'assets/images/route_cover_larapinta-trail.jpg',
        'assets/images/route_cover_laugavegur.jpg',
        'assets/images/route_cover_mist-trail.jpg',
        'assets/images/route_cover_mount-toubkal.jpg',
        'assets/images/route_cover_nakasendo.jpg',
        'assets/images/route_cover_overland-track.jpg',
        'assets/images/route_cover_santa-cruz-trek.jpg',
        'assets/images/route_cover_south-kaibab.jpg',
        'assets/images/route_cover_table-mountain.jpg',
        'assets/images/route_cover_tiger-leaping-gorge.jpg',
        'assets/images/route_cover_tre-cime.jpg',
        'assets/images/route_cover_w-trek.jpg',
        'assets/images/route_cover_west-highland-way.jpg',
        'assets/images/route_cover_zion-narrows.jpg',
        'assets/images/route_cover_angels-landing.jpg',
        'assets/images/route_cover_cascade-pass.jpg',
        'assets/images/route_cover_drakensberg-traverse.jpg',
        'assets/images/route_cover_fimmvorduhals.jpg',
        'assets/images/route_cover_hadrians-wall.jpg',
        'assets/images/route_cover_huayhuash-circuit.jpg',
        'assets/images/route_cover_jeju-olle-7.jpg',
        'assets/images/route_cover_kepler-track.jpg',
        'assets/images/route_cover_kings-canyon.jpg',
        'assets/images/route_cover_maclehose-sec2.jpg',
        'assets/images/route_cover_madeira-pr1.jpg',
        'assets/images/route_cover_quiraing.jpg',
        'assets/images/route_cover_rinjani-sembalun.jpg',
        'assets/images/route_cover_rockwall-trail.jpg',
        'assets/images/route_cover_routeburn-track.jpg',
        'assets/images/route_cover_samaria-gorge.jpg',
        'assets/images/route_cover_sentiero-dei.jpg',
        'assets/images/route_cover_skyline-jasper.jpg',
        'assets/images/route_cover_west-coast-trail.jpg',
        'assets/images/route_cover_yushan-main-peak.jpg',
      ];
      for (final String path in images) {
        final ByteData data = await rootBundle.load(path);
        expect(data.lengthInBytes, greaterThan(100000), reason: path);
      }
    });
  });
}
