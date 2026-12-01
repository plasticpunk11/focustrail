import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/cozyroom/controller/cozy_room_controller.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/iso_furniture_renderer.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/iso_math.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/iso_room_canvas.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/sprite_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('IsoMath', () {
    test('投影与逆投影往返保持源公式精度', () {
      const IsoMetrics metrics = IsoMetrics(
        origin: Offset(120, 80),
        tileW: 30,
        tileH: 13,
        elevScale: 17.4,
      );
      for (final (double gx, double gy, double gz)
          in <(double, double, double)>[
            (0, 0, 0),
            (3.45, 3.55, 0),
            (6, 6, 1.5),
            (2.25, 4.75, 2.15),
          ]) {
        final Offset projected = metrics.project(gx, gy, gz);
        final ({double gx, double gy}) grid = metrics.screenToGrid(
          Offset(projected.dx, projected.dy + gz * metrics.elevScale),
        );
        expect(grid.gx, closeTo(gx, 1e-10));
        expect(grid.gy, closeTo(gy, 1e-10));
      }
    });

    test('320 / 390 / 430dp 的 stage 完整落在视口内', () {
      for (final Size viewport in <Size>[
        const Size(320, 640),
        const Size(390, 844),
        const Size(430, 932),
      ]) {
        final IsoStageLayout layout = IsoStageLayout.compute(
          viewport: viewport,
          stageImageSize: const Size(1024, 937),
        );
        expect(layout.stage.left, greaterThanOrEqualTo(0));
        expect(layout.stage.top, greaterThanOrEqualTo(0));
        expect(layout.stage.right, lessThanOrEqualTo(viewport.width));
        expect(layout.stage.bottom, lessThanOrEqualTo(viewport.height));
        expect(layout.stage.width, closeTo(viewport.width * 0.94, 1e-10));
        expect(layout.metrics.origin.dx, closeTo(viewport.width * 0.5, 1e-10));
      }
    });

    test('角色 boxBounds 覆盖投影后的八个顶点', () {
      const IsoMetrics metrics = IsoMetrics(
        origin: Offset.zero,
        tileW: 40,
        tileH: 18,
        elevScale: 23.2,
      );
      final Rect bounds = metrics.boxBounds(
        gx: 1,
        gy: 2,
        gz: 0.5,
        sx: 2,
        sy: 3,
        sz: 1.5,
      );
      expect(bounds.left, metrics.project(1, 5, 0.5).dx);
      expect(bounds.right, metrics.project(3, 2, 0.5).dx);
      expect(bounds.top, metrics.project(1, 2, 2).dy);
      expect(bounds.bottom, metrics.project(3, 5, 0.5).dy);
    });
  });

  group('SpriteCatalog', () {
    test('默认布局与源项目逐项一致，orientation 只有 0/1', () {
      expect(defaultCozyFurniture, hasLength(7));
      expect(
        defaultCozyFurniture.map((CozyFurnitureItem item) => item.id),
        <String>[
          'wardrobe_main',
          'desk_diary',
          'drawer_collect',
          'bed_cozy',
          'lamp_warm',
          'plant_monstera',
          'rug_center',
        ],
      );
      expect(
        defaultCozyFurniture.every(
          (CozyFurnitureItem item) =>
              item.orientation == 0 || item.orientation == 1,
        ),
        isTrue,
      );
      expect(
        defaultCozyFurniture
            .singleWhere(
              (CozyFurnitureItem item) => item.type == CozyFurnitureType.lamp,
            )
            .isActive,
        isTrue,
      );
    });

    test('placement 与 sprite 底部中心锚点符合源参数', () {
      const IsoMetrics metrics = IsoMetrics(
        origin: Offset(100, 120),
        tileW: 30,
        tileH: 13,
        elevScale: 17.4,
      );
      final CozyFurnitureItem wardrobe = defaultCozyFurniture.first;
      final SpriteDrawRect drawRect = computeCozySpriteDstRect(
        metrics,
        wardrobe,
        _FakeImage(260, 404),
      );
      expect(drawRect.rect.width, closeTo(30 * 1.28, 1e-10));
      expect(drawRect.rect.height, closeTo(30 * 1.28 * 404 / 260, 1e-10));
      expect(drawRect.anchor, metrics.project(0.5, 1.5));
      expect(drawRect.rect.center.dx, closeTo(drawRect.anchor.dx, 1e-10));
      expect(
        drawRect.rect.bottom - drawRect.anchor.dy,
        closeTo(drawRect.rect.height * 0.08, 1e-10),
      );
    });

    test('真实 assets 可异步解码九张 sprite，并缓存同一 ui.Image', () async {
      final CozyRoomSpriteLoader loader = CozyRoomSpriteLoader();
      addTearDown(loader.dispose);
      final CozyRoomSpritePack first = await loader.load();
      final CozyRoomSpritePack second = await loader.load();
      expect(identical(first, second), isTrue);
      expect(first.furniture, hasLength(7));
      expect(first.stage.width, 1024);
      expect(first.stage.height, 937);
      expect(first.chest.width, greaterThan(0));
      for (final ui.Image image in first.furniture.values) {
        expect(image.width, greaterThan(0));
        expect(image.height, greaterThan(0));
      }
    });

    test('资源首次加载失败后允许重试且不缓存失败 Future', () async {
      final _FlakyAssetBundle bundle = _FlakyAssetBundle();
      final CozyRoomSpriteLoader loader = CozyRoomSpriteLoader(bundle: bundle);
      addTearDown(loader.dispose);

      await expectLater(
        loader.load(),
        throwsA(
          isA<CozyRoomSpriteLoadException>().having(
            (CozyRoomSpriteLoadException error) => error.assetPath,
            'assetPath',
            cozyStageAsset,
          ),
        ),
      );
      final CozyRoomSpritePack retried = await loader.load();
      expect(retried.stage.width, 1024);
      expect(bundle.stageAttempts, 2);
    });

    test('资源缺失时返回带路径的明确异常', () async {
      final CozyRoomSpriteLoader loader = CozyRoomSpriteLoader(
        bundle: _MissingAssetBundle(),
      );
      addTearDown(loader.dispose);
      await expectLater(
        loader.load(),
        throwsA(
          isA<CozyRoomSpriteLoadException>().having(
            (CozyRoomSpriteLoadException error) => error.assetPath,
            'assetPath',
            cozyStageAsset,
          ),
        ),
      );
    });
  });

  testWidgets('角色前方的家具优先命中，与源项目深度顺序一致', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final CozyRoomSpriteLoader loader = CozyRoomSpriteLoader();
    addTearDown(loader.dispose);
    final CozyRoomSpritePack sprites = (await tester.runAsync(loader.load))!;
    final CozyFurnitureItem wardrobe = defaultCozyFurniture.first.copyWith(
      gx: 3,
      gy: 4,
    );
    final CozyRoomController controller = CozyRoomController(
      furniture: <CozyFurnitureItem>[wardrobe],
    );
    addTearDown(controller.dispose);
    CozyFurnitureItem? activated;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 390,
          height: 844,
          child: CozyRoomSceneView(
            controller: controller,
            reduceMotion: true,
            onFurnitureActivated: (CozyFurnitureItem item) => activated = item,
          ),
        ),
      ),
    );
    for (int attempt = 0; attempt < 20; attempt += 1) {
      if (find
          .byKey(const ValueKey<String>('cozyroom-interactive-canvas'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(
      find.byKey(const ValueKey<String>('cozyroom-interactive-canvas')),
      findsOneWidget,
    );

    final IsoStageLayout layout = IsoStageLayout.compute(
      viewport: const Size(390, 844),
      stageImageSize: Size(
        sprites.stage.width.toDouble(),
        sprites.stage.height.toDouble(),
      ),
    );
    final Rect sprite = computeCozySpriteDstRect(
      layout.metrics,
      wardrobe,
      sprites.imageFor(wardrobe.type),
    ).rect;
    final Rect character = layout.metrics
        .boxBounds(
          gx: characterGx - 0.38,
          gy: characterGy - 0.38,
          gz: 0,
          sx: 0.76,
          sy: 0.76,
          sz: 1.45,
        )
        .inflate(14);
    final Rect overlap = sprite
        .inflate(-sprite.width * 0.06)
        .intersect(character);
    expect(overlap.isEmpty, isFalse);

    await tester.tapAt(Offset(overlap.center.dx, overlap.bottom - 0.01));
    await tester.pump();
    expect(activated?.id, wardrobe.id);
  });

  testWidgets('场景在暗色父容器中保持纯白，并提供 Semantics', (WidgetTester tester) async {
    final CozyRoomSpriteLoader loader = CozyRoomSpriteLoader();
    addTearDown(loader.dispose);
    final CozyRoomSpritePack sprites = (await tester.runAsync(loader.load))!;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: const Color(0xFF000000),
          child: RepaintBoundary(
            key: const ValueKey<String>('scene-white-check'),
            child: SizedBox(
              width: 390,
              height: 844,
              child: CustomPaint(painter: CozyRoomScenePainter(sprites)),
            ),
          ),
        ),
      ),
    );
    final ByteData pixels = (await tester.runAsync(() async {
      final RenderRepaintBoundary boundary = tester
          .renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey<String>('scene-white-check')),
          );
      final ui.Image image = await boundary.toImage();
      final ByteData data = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      image.dispose();
      return data;
    }))!;
    expect(pixels.buffer.asUint8List().take(4), <int>[255, 255, 255, 255]);

    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(width: 390, height: 844, child: CozyRoomSceneView()),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(
      find.bySemanticsLabel('CozyRoom 卧室场景：木质衣柜、书桌日记、抽屉柜、床、暖光台灯、盆栽和地毯'),
      findsOneWidget,
    );
    handle.dispose();
  });
}

class _FlakyAssetBundle extends CachingAssetBundle {
  int stageAttempts = 0;

  @override
  Future<ByteData> load(String key) async {
    if (key == cozyStageAsset) {
      stageAttempts += 1;
      if (stageAttempts == 1) {
        throw FlutterError('transient missing $key');
      }
    }
    return rootBundle.load(key);
  }
}

class _MissingAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    throw FlutterError('missing $key');
  }
}

class _FakeImage implements ui.Image {
  _FakeImage(this.width, this.height);

  @override
  final int width;

  @override
  final int height;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
