import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/shared/painting/share_poster_painter.dart';

import '../../helpers/catalog_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('漫游分享海报可生成 PNG（无进度条，含路线缩略图）', (
    WidgetTester tester,
  ) async {
    final catalog = loadCatalogFromDisk();
    final Route route = catalog.requireRoute('wugongshan-classic');
    const FocusSession session = FocusSession(
      id: 'sess-roam',
      trekId: 'trek-roam',
      routeId: 'roam:paris:seed-a',
      startedAt: '2026-12-27T02:00:00.000Z',
      endedAt: '2026-12-27T02:15:00.000Z',
      effectiveSeconds: 900,
      metersEarned: 1200,
      pauseSeconds: 0,
      distractSeconds: 0,
      distractCount: 0,
      convertRate: ConvertRate.rate100,
    );
    final Uint8List? bytes = await tester.runAsync(
      () => renderSharePosterPng(
        route: route,
        session: session,
        tagName: '漫游',
        nickname: '漫游者',
        progressPct: 0,
        date: DateTime(2026, 12, 27),
        roam: const RoamPosterData(
          placeName: '巴黎',
          placeRegion: '玛黑区 · 塞纳河左岸',
          walkedMeters: 1200,
          effectiveSeconds: 900,
          encounterCount: 2,
          encounterLines: <String>[
            '路过「Café de Flore」，咖啡香从门缝里飘出来，忍不住停下喝了一杯。',
            '路过「Shakespeare and Company」，在门口翻了几页书。',
          ],
          routeCoordinates: <LatLngPoint>[
            LatLngPoint(lat: 48.8566, lng: 2.3522, ele: 0),
            LatLngPoint(lat: 48.857, lng: 2.353, ele: 0),
            LatLngPoint(lat: 48.8575, lng: 2.354, ele: 0),
          ],
        ),
      ),
    );
    expect(bytes, isNotNull);
    expect(bytes!.length, greaterThan(1000));
    // PNG 签名。
    expect(bytes.sublist(0, 8), <int>[137, 80, 78, 71, 13, 10, 26, 10]);
  });
}
