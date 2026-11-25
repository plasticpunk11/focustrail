import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('打包资产', () {
    test('5 款字体与 19 张图片均可从 asset bundle 读取', () async {
      const List<String> fonts = <String>[
        'assets/fonts/PlusJakartaSans-Variable.ttf',
        'assets/fonts/NotoSansSC-Variable.ttf',
        'assets/fonts/PlayfairDisplay-Variable.ttf',
        'assets/fonts/PlayfairDisplay-Italic-Variable.ttf',
        'assets/fonts/NotoSerifSC-Variable.ttf',
        'assets/fonts/JetBrainsMono-Variable.ttf',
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
        'assets/images/route_cover_gedisi-canyon.jpg',
        'assets/images/route_cover_yubeng-trek.jpg',
        'assets/images/route_cover_kailash-kora.jpg',
        'assets/images/route_cover_everest-ebc.jpg',
        'assets/images/route_cover_tour-du-mont-blanc.jpg',
        'assets/images/route_cover_kula-kangri.jpg',
      ];
      for (final String path in images) {
        final ByteData data = await rootBundle.load(path);
        expect(data.lengthInBytes, greaterThan(100000), reason: path);
      }
    });
  });
}
