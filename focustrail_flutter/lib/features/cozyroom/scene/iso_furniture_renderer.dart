import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' hide Gradient;

import '../../../domain/models/cozy_profile.dart';
import 'cozy_room_palette.dart';
import 'iso_character_renderer.dart';
import 'iso_math.dart';
import 'sprite_catalog.dart';

/// 与源项目一致的 sprite 底部中心锚点矩形。
@immutable
class SpriteDrawRect {
  const SpriteDrawRect({required this.rect, required this.anchor});

  final Rect rect;
  final Offset anchor;
}

SpriteDrawRect computeCozySpriteDstRect(
  IsoMetrics metrics,
  CozyFurnitureItem item,
  Image image,
) {
  final SpritePlacementSpec spec = SpritePlacementSpec.catalog[item.type]!;
  final double dstW = metrics.tileW * spec.widthTiles;
  final double dstH = dstW * image.height / image.width;
  final Offset anchor = metrics.project(item.gx + 0.5, item.gy + 0.5);
  return SpriteDrawRect(
    rect: Rect.fromLTWH(
      anchor.dx - dstW * 0.5,
      anchor.dy - dstH * spec.anchorYRatio,
      dstW,
      dstH,
    ),
    anchor: anchor,
  );
}

/// 地面层先绘制，elevated 家具与角色按 gx + gy 稳定排序。
void drawCozyRoomScene(
  Canvas canvas,
  IsoStageLayout layout,
  CozyRoomSpritePack sprites, {
  List<CozyFurnitureItem> furniture = defaultCozyFurniture,
  CozyProfile profile = const CozyProfile(),
  bool isBuildMode = false,
  String? selectedFurnitureId,
  String? animatingTargetId,
  double bounceProgress = 0,
  double idleBob = 0,
  String? feedbackLabel,
  bool showFurnitureLabels = false,
  Map<CozyFurnitureType, String> furnitureLabels =
      const <CozyFurnitureType, String>{},
}) {
  _drawStage(
    canvas,
    layout,
    sprites,
    furniture,
    isBuildMode: isBuildMode,
    selectedId: selectedFurnitureId,
  );
  for (final CozyFurnitureItem item in furniture) {
    if (item.type.isGroundLayer) {
      _drawFurniture(
        canvas,
        layout.metrics,
        sprites,
        item,
        isBuildMode: isBuildMode,
        selected: selectedFurnitureId == item.id,
        bounce: animatingTargetId == item.id ? bounceProgress : 0,
      );
    }
  }
  final List<CozyFurnitureItem> elevated =
      furniture
          .where((CozyFurnitureItem item) => !item.type.isGroundLayer)
          .toList()
        ..sort(
          (CozyFurnitureItem a, CozyFurnitureItem b) =>
              a.depth.compareTo(b.depth),
        );
  int characterIndex = 0;
  while (characterIndex < elevated.length &&
      elevated[characterIndex].depth <= characterGx + characterGy) {
    _drawFurniture(
      canvas,
      layout.metrics,
      sprites,
      elevated[characterIndex],
      isBuildMode: isBuildMode,
      selected: selectedFurnitureId == elevated[characterIndex].id,
      bounce: animatingTargetId == elevated[characterIndex].id
          ? bounceProgress
          : 0,
    );
    characterIndex += 1;
  }
  drawCozyCharacter(
    canvas,
    layout.metrics,
    profile: profile,
    idleBob: idleBob,
    bounceProgress: animatingTargetId == 'character' ? bounceProgress : 0,
  );
  for (int i = characterIndex; i < elevated.length; i += 1) {
    _drawFurniture(
      canvas,
      layout.metrics,
      sprites,
      elevated[i],
      isBuildMode: isBuildMode,
      selected: selectedFurnitureId == elevated[i].id,
      bounce: animatingTargetId == elevated[i].id ? bounceProgress : 0,
    );
  }
  if (showFurnitureLabels) {
    _drawFurnitureLabels(
      canvas,
      layout.metrics,
      sprites,
      furniture,
      furnitureLabels,
    );
  }
  if (feedbackLabel != null && animatingTargetId != null) {
    _drawFeedback(canvas, layout, furniture, animatingTargetId, feedbackLabel);
  }
}

/// 家具名标签由 UI 层解析后传入（渲染器没有 context，不能读 ARB）。
void _drawFurnitureLabels(
  Canvas canvas,
  IsoMetrics metrics,
  CozyRoomSpritePack sprites,
  List<CozyFurnitureItem> furniture,
  Map<CozyFurnitureType, String> labels,
) {
  for (final CozyFurnitureItem item in furniture) {
    if (item.type.isGroundLayer) continue;
    final String? name = labels[item.type];
    if (name == null || name.isEmpty) continue;
    final SpriteDrawRect drawRect = computeCozySpriteDstRect(
      metrics,
      item,
      sprites.imageFor(item.type),
    );
    final TextPainter text = TextPainter(
      text: TextSpan(
        text: name,
        style: const TextStyle(
          color: CozyRoomPalette.inkPrimary,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final double width = text.width + 16;
    final Rect label = Rect.fromLTWH(
      drawRect.anchor.dx - width * 0.5,
      drawRect.rect.top - 28,
      width,
      22,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(label, const Radius.circular(11)),
      Paint()..color = const Color(0xF2FFFFFF),
    );
    text.paint(canvas, Offset(label.left + 8, label.top + 4));
  }
}

void _drawStage(
  Canvas canvas,
  IsoStageLayout layout,
  CozyRoomSpritePack sprites,
  List<CozyFurnitureItem> furniture, {
  required bool isBuildMode,
  String? selectedId,
}) {
  canvas.drawImageRect(
    sprites.stage,
    Rect.fromLTWH(
      0,
      0,
      sprites.stage.width.toDouble(),
      sprites.stage.height.toDouble(),
    ),
    layout.stage,
    Paint()..filterQuality = FilterQuality.medium,
  );

  for (final CozyFurnitureItem lamp in furniture) {
    if (lamp.type != CozyFurnitureType.lamp || !lamp.isActive) continue;
    final Offset center = layout.metrics.project(
      lamp.gx + 0.5,
      lamp.gy + 0.5,
      0.05,
    );
    final double radius = layout.metrics.tileW * 1.45;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = Gradient.radial(
          center,
          radius,
          const <Color>[
            CozyRoomPalette.floorGlowCenter,
            CozyRoomPalette.floorGlowMiddle,
            Color(0x00000000),
          ],
          const <double>[0, 0.55, 1],
        ),
    );
  }
  if (isBuildMode) {
    final Paint fill = Paint()..color = const Color(0x3322C55E);
    final Paint border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0xFF16A34A);
    for (int gx = 0; gx < roomGridSize; gx += 1) {
      for (int gy = 0; gy < roomGridSize; gy += 1) {
        final Offset a = layout.metrics.project(gx.toDouble(), gy.toDouble());
        final Offset b = layout.metrics.project(gx + 1, gy.toDouble());
        final Offset c = layout.metrics.project(gx + 1, gy + 1);
        final Offset d = layout.metrics.project(gx.toDouble(), gy + 1);
        final bool occupied = furniture.any(
          (item) => !item.type.isGroundLayer && item.gx == gx && item.gy == gy,
        );
        final Path path = Path()..addPolygon(<Offset>[a, b, c, d], true);
        canvas.drawPath(
          path,
          Paint()..color = occupied ? const Color(0x332563EB) : fill.color,
        );
        canvas.drawPath(
          path,
          Paint()
            ..color = selectedId == null && occupied
                ? const Color(0xFF3B82F6)
                : border.color,
        );
      }
    }
  }
}

void _drawFurniture(
  Canvas canvas,
  IsoMetrics metrics,
  CozyRoomSpritePack sprites,
  CozyFurnitureItem item, {
  required bool isBuildMode,
  required bool selected,
  required double bounce,
}) {
  final Image image = sprites.imageFor(item.type);
  final SpriteDrawRect drawRect = computeCozySpriteDstRect(
    metrics,
    item,
    image,
  );

  if (!item.type.isGroundLayer) {
    canvas.drawCircle(
      drawRect.anchor,
      drawRect.rect.width * 0.48,
      Paint()
        ..shader = Gradient.radial(
          drawRect.anchor,
          drawRect.rect.width * 0.48,
          const <Color>[CozyRoomPalette.shadow, Color(0x000F172A)],
        ),
    );
  }

  final bool mirror = item.orientation % 2 == 1;
  canvas.save();
  canvas.translate(0, -bounce * metrics.tileW * 0.16);
  if (mirror) {
    canvas.translate(drawRect.anchor.dx, drawRect.anchor.dy);
    canvas.scale(-1, 1);
    canvas.translate(-drawRect.anchor.dx, -drawRect.anchor.dy);
  }
  final Paint paint = Paint()..filterQuality = FilterQuality.medium;
  if (item.type == CozyFurnitureType.lamp && !item.isActive) {
    paint.colorFilter = const ColorFilter.matrix(<double>[
      0.488,
      0.490,
      -0.153,
      0,
      0,
      0.488,
      0.490,
      -0.153,
      0,
      0,
      0.488,
      0.490,
      -0.153,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]);
  }
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    drawRect.rect,
    paint,
  );
  canvas.restore();

  if (item.type == CozyFurnitureType.lamp && item.isActive) {
    final Offset center = Offset(
      drawRect.anchor.dx,
      drawRect.rect.top + drawRect.rect.height * 0.28,
    );
    final double radius = drawRect.rect.width * 0.65;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = Gradient.radial(
          center,
          radius,
          const <Color>[
            CozyRoomPalette.lampGlowCenter,
            CozyRoomPalette.lampGlowMiddle,
            Color(0x00000000),
          ],
          const <double>[0, 0.55, 1],
        ),
    );
  }
  if (isBuildMode) {
    canvas.drawPath(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          drawRect.rect.inflate(4),
          const Radius.circular(8),
        ),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? 3 : 1.5
        ..color = selected ? const Color(0xFF16A34A) : const Color(0xFF94A3B8),
    );
  }
}

void _drawFeedback(
  Canvas canvas,
  IsoStageLayout layout,
  List<CozyFurnitureItem> furniture,
  String targetId,
  String label,
) {
  final Offset position;
  if (targetId == 'character') {
    position = layout.metrics.project(characterGx, characterGy, 1.65);
  } else {
    final CozyFurnitureItem? item = furniture
        .where((item) => item.id == targetId)
        .firstOrNull;
    if (item == null) return;
    position = layout.metrics.project(
      item.gx + 0.5,
      item.gy + 0.5,
      SpritePlacementSpec.catalog[item.type]!.tooltipElevationTiles,
    );
  }
  final TextPainter text = TextPainter(
    text: TextSpan(
      text: label,
      style: const TextStyle(
        color: CozyRoomPalette.pureWhite,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final Rect rect = Rect.fromCenter(
    center: position + const Offset(0, -20),
    width: text.width + 28,
    height: 34,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(rect, const Radius.circular(17)),
    Paint()..color = CozyRoomPalette.inkPrimary,
  );
  text.paint(canvas, rect.center - Offset(text.width / 2, text.height / 2));
  text.dispose();
}
