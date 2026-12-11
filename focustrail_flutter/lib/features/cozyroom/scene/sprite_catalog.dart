import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../domain/models/cozy_furniture.dart';

export '../../../domain/catalog/cozy_furniture_catalog.dart'
    show defaultCozyFurniture;
export '../../../domain/models/cozy_furniture.dart';

@immutable
class SpritePlacementSpec {
  const SpritePlacementSpec({
    required this.widthTiles,
    required this.anchorYRatio,
    required this.tooltipElevationTiles,
  });

  final double widthTiles;
  final double anchorYRatio;
  final double tooltipElevationTiles;

  static const Map<CozyFurnitureType, SpritePlacementSpec> catalog =
      <CozyFurnitureType, SpritePlacementSpec>{
        CozyFurnitureType.wardrobe: SpritePlacementSpec(
          widthTiles: 1.28,
          anchorYRatio: 0.92,
          tooltipElevationTiles: 2.15,
        ),
        CozyFurnitureType.drawer: SpritePlacementSpec(
          widthTiles: 1.24,
          anchorYRatio: 0.91,
          tooltipElevationTiles: 1.55,
        ),
        CozyFurnitureType.deskDiary: SpritePlacementSpec(
          widthTiles: 1.56,
          anchorYRatio: 0.90,
          tooltipElevationTiles: 1.50,
        ),
        CozyFurnitureType.bed: SpritePlacementSpec(
          widthTiles: 1.85,
          anchorYRatio: 0.89,
          tooltipElevationTiles: 1.35,
        ),
        CozyFurnitureType.lamp: SpritePlacementSpec(
          widthTiles: 0.96,
          anchorYRatio: 0.92,
          tooltipElevationTiles: 1.50,
        ),
        CozyFurnitureType.plant: SpritePlacementSpec(
          widthTiles: 1.15,
          anchorYRatio: 0.94,
          tooltipElevationTiles: 1.35,
        ),
        CozyFurnitureType.rug: SpritePlacementSpec(
          widthTiles: 2.35,
          anchorYRatio: 0.50,
          tooltipElevationTiles: 0.55,
        ),
      };
}

const String cozyAssetDirectory = 'assets/scene/cozyroom';
const String cozyStageAsset = '$cozyAssetDirectory/sprite_stage.png';
const String cozyChestAsset = '$cozyAssetDirectory/sprite_chest.png';

String cozyFurnitureAsset(CozyFurnitureType type) =>
    '$cozyAssetDirectory/${type.assetName}';

@immutable
class CozyRoomSpritePack {
  const CozyRoomSpritePack({
    required this.stage,
    required this.chest,
    required this.furniture,
  });

  final ui.Image stage;
  final ui.Image chest;
  final Map<CozyFurnitureType, ui.Image> furniture;

  ui.Image imageFor(CozyFurnitureType type) {
    final ui.Image? image = furniture[type];
    if (image == null) {
      // i18n-ignore: 内部异常消息
      throw StateError('缺少 ${type.assetName}，不能回退到其它家具贴图');
    }
    return image;
  }
}

class CozyRoomSpriteLoadException implements Exception {
  const CozyRoomSpriteLoadException(this.assetPath);

  final String assetPath;

  @override
  // i18n-ignore: 内部异常消息
  String toString() => '无法加载 CozyRoom 场景资源：$assetPath';
}

/// 单次加载、整包缓存；失败 Future 不缓存，允许用户重试。
class CozyRoomSpriteLoader {
  CozyRoomSpriteLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final Map<String, Future<ui.Image>> _images = <String, Future<ui.Image>>{};
  Future<CozyRoomSpritePack>? _packFuture;

  Future<CozyRoomSpritePack> load() {
    return _packFuture ??= _loadPack().catchError((
      Object error,
      StackTrace stack,
    ) {
      _packFuture = null;
      Error.throwWithStackTrace(error, stack);
    });
  }

  Future<ui.Image> _loadImage(String assetPath) {
    final Future<ui.Image>? cached = _images[assetPath];
    if (cached != null) return cached;
    late final Future<ui.Image> loading;
    loading = _decode(assetPath).catchError((Object error, StackTrace stack) {
      if (identical(_images[assetPath], loading)) {
        _images.remove(assetPath);
      }
      Error.throwWithStackTrace(error, stack);
    });
    _images[assetPath] = loading;
    return loading;
  }

  Future<ui.Image> _decode(String assetPath) async {
    try {
      final ByteData data = await _bundle.load(assetPath);
      final ui.Codec codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      final ui.FrameInfo frame = await codec.getNextFrame();
      codec.dispose();
      if (frame.image.width <= 0 || frame.image.height <= 0) {
        frame.image.dispose();
        throw CozyRoomSpriteLoadException(assetPath);
      }
      return frame.image;
    } on CozyRoomSpriteLoadException {
      rethrow;
    } catch (_) {
      throw CozyRoomSpriteLoadException(assetPath);
    }
  }

  Future<CozyRoomSpritePack> _loadPack() async {
    const List<CozyFurnitureType> types = CozyFurnitureType.values;
    final List<Future<ui.Image>> loading = <Future<ui.Image>>[
      _loadImage(cozyStageAsset),
      _loadImage(cozyChestAsset),
      for (final CozyFurnitureType type in types)
        _loadImage(cozyFurnitureAsset(type)),
    ];
    final List<ui.Image> images = await Future.wait<ui.Image>(loading);
    final Map<CozyFurnitureType, ui.Image> furniture =
        <CozyFurnitureType, ui.Image>{
          for (int i = 0; i < types.length; i += 1) types[i]: images[i + 2],
        };
    return CozyRoomSpritePack(
      stage: images[0],
      chest: images[1],
      furniture: furniture,
    );
  }

  void dispose() {
    for (final Future<ui.Image> image in _images.values) {
      unawaited(
        image.then<void>(
          (ui.Image value) => value.dispose(),
          onError: (Object _, StackTrace _) {},
        ),
      );
    }
    _images.clear();
    _packFuture = null;
  }
}
