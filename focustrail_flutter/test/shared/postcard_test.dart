import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/domain/models/encounter.dart';
import 'package:focustrail_flutter/shared/painting/postcard_painter.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('明信片 PNG 为 720×900 且包含纸面像素', (WidgetTester tester) async {
    final TrailEncounter encounter = loadCatalogFromDisk().encounters.first;

    final Uint8List? bytes = await tester.runAsync(
      () => renderEncounterPostcardPng(
        encounter: encounter,
        routeName: '武功山经典穿越',
        nickname: '山行者',
        date: DateTime(2026, 11, 22),
      ),
    );
    expect(bytes, isNotNull);
    expect(bytes!.length, greaterThan(2000));

    final (int width, int height, int r, int g, int b) decoded = (await tester
        .runAsync(() async {
          final ui.Codec codec = await ui.instantiateImageCodec(bytes);
          final ui.FrameInfo frame = await codec.getNextFrame();
          final ByteData? data = await frame.image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final int red = data!.getUint8(0);
          final int green = data.getUint8(1);
          final int blue = data.getUint8(2);
          final (int, int, int, int, int) result = (
            frame.image.width,
            frame.image.height,
            red,
            green,
            blue,
          );
          frame.image.dispose();
          codec.dispose();
          return result;
        }))!;

    expect(decoded.$1, 720);
    expect(decoded.$2, 900);
    // 左上角纸面颜色应接近 #F6F4EE（允许 1 的量化误差）。
    expect((decoded.$3 - 246).abs(), lessThanOrEqualTo(1));
    expect((decoded.$4 - 244).abs(), lessThanOrEqualTo(1));
    expect((decoded.$5 - 238).abs(), lessThanOrEqualTo(1));
  });
}
