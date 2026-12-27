import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/world_now.dart';
import 'package:focustrail_flutter/domain/services/world_now_engine.dart';
import 'package:focustrail_flutter/shared/painting/world_postcard_painter.dart';

import '../../helpers/catalog_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final TrailCatalog catalog = loadFullCatalogFromDisk();
  final WorldPostcardData data = WorldNowEngine(catalog: catalog).postcardFor(
    completedAt: DateTime.utc(2026, 1, 15, 18),
    effectiveSeconds: 45 * 60,
    route: catalog.requireRoute('wugongshan-classic'),
    completionCount: 1,
  )!;

  testWidgets('世界明信片竖版 720×960 渲染非空', (WidgetTester tester) async {
    final Uint8List bytes = (await tester.runAsync(
      () => renderWorldPostcardPng(
        data: data,
        catalog: catalog.worldNow,
        route: catalog.requireRoute('wugongshan-classic'),
        backNote: '你走过的每一步，都算数。',
      ),
    ))!;
    expect(bytes, isNotEmpty);
    await tester.runAsync(() async {
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frame = await codec.getNextFrame();
      expect(frame.image.width, 720);
      expect(frame.image.height, 960);
      frame.image.dispose();
      codec.dispose();
    });
  });

  testWidgets('世界明信片横版 960×640 渲染非空', (WidgetTester tester) async {
    final Uint8List bytes = (await tester.runAsync(
      () => renderWorldPostcardPng(
        data: data,
        catalog: catalog.worldNow,
        route: catalog.requireRoute('wugongshan-classic'),
        landscape: true,
      ),
    ))!;
    expect(bytes, isNotEmpty);
    await tester.runAsync(() async {
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frame = await codec.getNextFrame();
      expect(frame.image.width, 960);
      expect(frame.image.height, 640);
      frame.image.dispose();
      codec.dispose();
    });
  });
}
