import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/foundation.dart';

/// CozyRoom 源项目的 7×7 等距投影参数。
///
/// 所有比例均以 stage sprite 的实际尺寸为基准，不随 FocusTrail 主题变化。
@immutable
class IsoMetrics {
  const IsoMetrics({
    required this.origin,
    required this.tileW,
    required this.tileH,
    required this.elevScale,
  });

  factory IsoMetrics.fromStage({
    required Rect stage,
    required Size stageImageSize,
  }) {
    assert(stageImageSize.width > 0 && stageImageSize.height > 0);
    final double stageW = stage.width;
    final double stageH = stage.height;
    final double tileW = (stageW * 0.750) / roomGridSize;
    return IsoMetrics(
      origin: Offset(stage.left + stageW * 0.500, stage.top + stageH * 0.445),
      tileW: tileW,
      tileH: (stageH * 0.410) / roomGridSize,
      elevScale: tileW * 0.58,
    );
  }

  final Offset origin;
  final double tileW;
  final double tileH;
  final double elevScale;

  Offset project(double gx, double gy, [double gz = 0]) {
    return Offset(
      origin.dx + (gx - gy) * (tileW * 0.5),
      origin.dy + (gx + gy) * (tileH * 0.5) - gz * elevScale,
    );
  }

  ({double gx, double gy}) screenToGrid(Offset screen) {
    final double dx = screen.dx - origin.dx;
    final double dy = screen.dy - origin.dy;
    final double halfW = tileW * 0.5;
    final double halfH = tileH * 0.5;
    return (
      gx: (dx / halfW + dy / halfH) * 0.5,
      gy: (dy / halfH - dx / halfW) * 0.5,
    );
  }

  Rect boxBounds({
    required double gx,
    required double gy,
    required double gz,
    required double sx,
    required double sy,
    required double sz,
  }) {
    final List<Offset> points = <Offset>[
      project(gx, gy, gz),
      project(gx + sx, gy, gz),
      project(gx, gy + sy, gz),
      project(gx + sx, gy + sy, gz),
      project(gx, gy, gz + sz),
      project(gx + sx, gy, gz + sz),
      project(gx, gy + sy, gz + sz),
      project(gx + sx, gy + sy, gz + sz),
    ];
    double minX = points.first.dx;
    double minY = points.first.dy;
    double maxX = points.first.dx;
    double maxY = points.first.dy;
    for (final Offset point in points) {
      minX = math.min(minX, point.dx);
      minY = math.min(minY, point.dy);
      maxX = math.max(maxX, point.dx);
      maxY = math.max(maxY, point.dy);
    }
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }
}

@immutable
class IsoStageLayout {
  const IsoStageLayout({required this.stage, required this.metrics});

  final Rect stage;
  final IsoMetrics metrics;

  factory IsoStageLayout.compute({
    required Size viewport,
    required Size stageImageSize,
    double zoom = 1,
    Offset pan = Offset.zero,
    double viewportHeightFactor = 0.66,
    double centerFactor = 0.46,
    double widthFactor = 0.94,
  }) {
    final double baseStageW = math.min(
      viewport.width * widthFactor,
      viewport.height * viewportHeightFactor,
    );
    final double stageW = baseStageW * zoom;
    final double stageH = stageW * stageImageSize.height / stageImageSize.width;
    final Rect stage = Rect.fromLTWH(
      viewport.width * 0.5 - stageW * 0.5 + pan.dx,
      viewport.height * centerFactor - stageH * 0.5 + pan.dy,
      stageW,
      stageH,
    );
    return IsoStageLayout(
      stage: stage,
      metrics: IsoMetrics.fromStage(
        stage: stage,
        stageImageSize: stageImageSize,
      ),
    );
  }
}

const int roomGridSize = 7;
const double characterGx = 3.45;
const double characterGy = 3.55;
