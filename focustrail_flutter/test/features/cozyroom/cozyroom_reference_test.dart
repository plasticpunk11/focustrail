import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/iso_room_canvas.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/sprite_catalog.dart';

/// 阶段 1 场景对拍：与阶段 0 离线参考图逐像素比较。
/// 差异阈值 36/255，允许抗锯齿与 Skia 边缘采样差异。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final Size viewport in <Size>[
    const Size(320, 640),
    const Size(390, 844),
    const Size(430, 932),
  ]) {
    testWidgets('${viewport.width.toInt()}dp 场景与源参考图差异不超过 1%', (
      WidgetTester tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = viewport;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final CozyRoomSpriteLoader loader = CozyRoomSpriteLoader();
      addTearDown(loader.dispose);
      final CozyRoomSpritePack sprites = (await tester.runAsync(loader.load))!;
      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey<String>('cozyroom-reference-capture'),
          child: SizedBox(
            width: viewport.width,
            height: viewport.height,
            child: CustomPaint(painter: CozyRoomScenePainter(sprites)),
          ),
        ),
      );
      final ByteData actual = (await tester.runAsync(() async {
        final RenderRepaintBoundary boundary = tester
            .renderObject<RenderRepaintBoundary>(
              find.byKey(const ValueKey<String>('cozyroom-reference-capture')),
            );
        final ui.Image image = await boundary.toImage();
        final ByteData data = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        image.dispose();
        return data;
      }))!;
      final ByteData? reference = await tester.runAsync(() async {
        final File file = File(
          '../docs/baselines/cozyroom-phase-0/references/'
          'cozyroom_${viewport.width.toInt()}x${viewport.height.toInt()}_scene.png',
        );
        final ui.Codec codec = await ui.instantiateImageCodec(
          await file.readAsBytes(),
        );
        final ui.FrameInfo frame = await codec.getNextFrame();
        codec.dispose();
        final ByteData data = (await frame.image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        frame.image.dispose();
        return data;
      });
      expect(reference, isNotNull);
      final ByteData referenceData = reference!;
      final Uint8List actualBytes = actual.buffer.asUint8List();
      final Uint8List referenceBytes = referenceData.buffer.asUint8List();
      expect(actualBytes.length, referenceBytes.length);
      int changedPixels = 0;
      int totalDelta = 0;
      for (int i = 0; i < actualBytes.length; i += 4) {
        final int referenceAlpha = referenceBytes[i + 3];
        final int delta = <int>[
          for (int channel = 0; channel < 3; channel += 1)
            (actualBytes[i + channel] -
                    ((referenceBytes[i + channel] * referenceAlpha +
                            255 * (255 - referenceAlpha)) ~/
                        255))
                .abs(),
          (actualBytes[i + 3] - 255).abs(),
        ].reduce((int a, int b) => a > b ? a : b);
        if (delta > 36) changedPixels += 1;
        totalDelta += delta;
      }
      final int pixelCount = actualBytes.length ~/ 4;
      final double changedRatio = changedPixels / pixelCount;
      final double meanDelta = totalDelta / pixelCount;
      debugPrint(
        'CozyRoom ${viewport.width.toInt()}dp: changed=${(changedRatio * 100).toStringAsFixed(3)}%, '
        'meanDelta=${meanDelta.toStringAsFixed(3)}',
      );
      expect(changedRatio, lessThanOrEqualTo(0.01));
      expect(meanDelta, lessThanOrEqualTo(2));
    });
  }
}
