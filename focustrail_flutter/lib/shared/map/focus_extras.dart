import 'package:flutter/widgets.dart' hide Route;
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../domain/models/enums.dart';
import '../../domain/models/route.dart';
import '../../domain/services/track_geometry.dart';
import 'style_registry.dart';

/// 专注页 3D 导航图层的运行期 id（附录 C.8：仅允许 `focus-*`）。
abstract final class FocusLayerIds {
  static const String demSource = 'focus-dem';
  static const String hillshade = 'focus-hillshade';
  static const String colorRelief = 'focus-color-relief';

  /// Storybook 底图没有 Liberty 的 `building-3d`：专注页按需自建
  /// 暖色建筑拉伸层（来自 `openmaptiles` 的 `building` 源图层）。
  static const String buildings = 'focus-buildings';
}

/// AWS terrarium DEM（附录 D：免费、允许商用，无 SLA）。
const String terrariumTileTemplate =
    'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png';

/// 高程数据署名（附录 D.4）。
const String terrariumAttribution =
    'Terrain data © Mapzen, OpenStreetMap, and others';

/// 专注相机与 3D 参数（对齐 Web `FocusTrailMap25D`）。
abstract final class FocusCamera {
  /// 导航俯仰角。伪 3D 无地形网格，过大会压缩远景，取 50°（48–52 区间）。
  static const double tilt = 50;

  /// 相机缩放范围（随路线长度取 12.4–14.0）。
  static const double minZoom = 12;
  static const double maxZoom = 14.5;

  /// 每次跟随的动画时长；短于 tick 间隔，保证 60× 连续跟随不排队。
  static const Duration followDuration = Duration(milliseconds: 260);

  /// 根据官方里程选取相机缩放（Web 固定 13.8，这里按路线长度分档避免长线越界）。
  static double zoomForRoute(Route route) {
    final double km = route.distanceKm;
    if (km <= 10) return 14;
    if (km <= 18) return 13.6;
    if (km <= 30) return 13;
    return 12.4;
  }

  /// 当前位置 + 前进方向 + 固定俯仰的相机位姿。
  static CameraPosition positionFor({
    required CumulativeTrack track,
    required double walkedMeters,
    required double zoom,
    bool tilted = true,
    double? tiltOverride,
  }) {
    final TrackPosition position = getPositionAtMeters(track, walkedMeters);
    return CameraPosition(
      target: LatLng(position.lat, position.lng),
      zoom: zoom,
      tilt: tilted ? (tiltOverride ?? tilt) : 0,
      bearing: tilted ? computeForwardBearing(track, walkedMeters) : 0,
    );
  }

  /// 漫游追尾相机：`target = 角色位置`、`bearing = 前进方向`、`tilt 50`。
  static CameraPosition roamPositionFor({
    required CumulativeTrack track,
    required double walkedMeters,
    required double zoom,
    double? tiltOverride,
    double? bearingOverride,
  }) {
    final TrackPosition position = getPositionAtMeters(track, walkedMeters);
    return CameraPosition(
      target: LatLng(position.lat, position.lng),
      zoom: zoom,
      tilt: tiltOverride ?? tilt,
      bearing: bearingOverride ?? computeForwardBearing(track, walkedMeters),
    );
  }
}

/// 漫游缩放：按地点 `radiusM` 取 14–15（范围越小越近）。
double roamZoomForRadius(double radiusM) {
  if (radiusM <= 350) return 15.0;
  if (radiusM <= 600) return 14.6;
  if (radiusM <= 900) return 14.3;
  return 14.0;
}

/// 最短角插值：把 [target] 归一到离 [current] 最近的等价方位角（±180° 内）。
double resolveRoamBearing(double current, double target) {
  double delta = (target - current) % 360;
  if (delta > 180) delta -= 360;
  if (delta < -180) delta += 360;
  return current + delta;
}

/// 漫游轨迹：跳过 Catmull-Rom 加密，直接使用 OSM way 原始几何（或 ≤1 m 简化）。
CumulativeTrack buildRoamTrack(Route route) =>
    buildCumulativeTrack(route.coordinates, route.distanceKm);

/// 专注页 3D 图层装配结果（供阶段自检与日志使用）。
class FocusExtrasResult {
  const FocusExtrasResult({
    required this.hillshade,
    required this.colorRelief,
    required this.elevationSource,
  });

  final bool hillshade;
  final bool colorRelief;
  final bool elevationSource;

  bool get any => hillshade || colorRelief || elevationSource;
}

/// 装配 `raster-dem` 源 + `color-relief` + `hillshade`，并设置 3D 打光。
///
/// - [detailed] 为 false（`AnimationQuality.low`）时只装 hillshade，
///   不装 color relief、不显示 `building-3d` extrusion；
/// - 任何一步失败都只降级该步，不影响轨迹与计时（附录 C.8 生命周期）。
Future<FocusExtrasResult> installFocusExtras(
  MapLibreMapController controller, {
  required bool dark,
  required bool detailed,
  String? belowLayerId,
}) async {
  bool source = false;
  bool hillshade = false;
  bool relief = false;
  String? anchor;

  // 避让第一层：专注页不需要底图 POI 文字，让地形退成纸、标签不打架。
  await suppressBasePoi(controller);

  // 专注页用独立的 focus-hillshade（强度更高）；隐藏 gomap 内嵌的
  // hillshade-gomap，避免近景 zoom 提高后双层阴影叠加发脏。
  try {
    await controller.setLayerVisibility('hillshade-gomap', false);
  } catch (error) {
    // i18n-ignore: 调试日志
    debugPrint('[focus-extras] 隐藏 gomap hillshade 失败: $error');
  }

  try {
    await controller.addSource(
      FocusLayerIds.demSource,
      const RasterDemSourceProperties(
        tiles: <String>[terrariumTileTemplate],
        tileSize: 256,
        maxzoom: 15,
        encoding: 'terrarium',
        attribution: terrariumAttribution,
      ),
    );
    source = true;
  } catch (error) {
    // i18n-ignore: 调试日志
    debugPrint('[focus-extras] DEM 源加载失败，已关闭地形阴影: $error');
  }

  // DEM 阴影与建筑拉伸都必须压在底图注记与轨迹之下，
  // 否则会盖住 POI/地名标签。
  anchor = await _resolveInsertionLayer(controller) ?? belowLayerId;

  if (source) {
    if (detailed) {
      try {
        await controller.addColorReliefLayer(
          FocusLayerIds.demSource,
          FocusLayerIds.colorRelief,
          ColorReliefLayerProperties(
            colorReliefOpacity: dark ? 0.50 : 0.45,
            colorReliefColor: _reliefColorExpression(dark),
          ),
          belowLayerId: anchor,
        );
        relief = true;
      } catch (error) {
        // i18n-ignore: 调试日志
        debugPrint('[focus-extras] color relief 不可用，已跳过: $error');
      }
    }

    try {
      await controller.addHillshadeLayer(
        FocusLayerIds.demSource,
        FocusLayerIds.hillshade,
        HillshadeLayerProperties(
          // Storybook：地形退成暖羊皮纸浮雕，起伏压低，让暖橙轨迹成为主角。
          hillshadeExaggeration: dark ? 0.42 : 0.34,
          hillshadeShadowColor: dark ? '#0d0d10' : '#c9b795',
          hillshadeHighlightColor: dark ? '#2a2a2e' : '#fffaf0',
          hillshadeAccentColor: dark ? '#1a1a1e' : '#e7dcc6',
          hillshadeIlluminationAnchor: 'viewport',
          hillshadeMethod: 'multidirectional',
        ),
        belowLayerId: anchor,
      );
      hillshade = true;
    } catch (error) {
      // i18n-ignore: 调试日志
      debugPrint('[focus-extras] hillshade 不可用，已跳过: $error');
    }
  }

  if (detailed) {
    try {
      await controller.setLight(
        LightProperties(
          anchor: 'viewport',
          intensity: 0.4,
          // 暖白日光，避免在羊皮纸底图上打出冷蓝高光。
          color: dark ? '#cfe0ff' : '#fff6e8',
        ),
      );
    } catch (error) {
      // i18n-ignore: 调试日志
      debugPrint('[focus-extras] setLight 失败（保持默认打光）: $error');
    }
  }

  await _applyBuildingExtrusion(
    controller,
    visible: detailed,
    belowLayerId: anchor,
  );
  return FocusExtrasResult(
    hillshade: hillshade,
    colorRelief: relief,
    elevationSource: source,
  );
}

/// 抑制底图文字标注（§3.6 避让第一层）：专注页只关心路线与里程碑，
/// 底图 POI/地名会和里程碑标签挤成一团。隐藏所有 `symbol` 类型图层，
/// 保留 `shield`（道路编号盾牌，仍有导航价值）。失败只降级、不影响轨迹。
Future<void> suppressBasePoi(MapLibreMapController controller) async {
  try {
    final List<String> layers = (await controller.getLayerIds())
        .whereType<String>()
        .toList(growable: false);
    for (final String id in layers) {
      if (id.startsWith('shield')) continue;
      // 标注 id 规律（Liberty/GoMap/Storybook）：
      // poi_* / label_* / label-* / *_label / *-name*。
      final bool isSymbolLabel =
          id.startsWith('poi_') ||
          id.startsWith('label_') ||
          id.startsWith('label-') ||
          id.endsWith('_label') ||
          id.contains('-name');
      if (isSymbolLabel) {
        await controller.setLayerVisibility(id, false);
      }
    }
  } catch (error) {
    // i18n-ignore: 调试日志
    debugPrint('[focus-extras] 抑制底图标注失败: $error');
  }
}

/// 选择 DEM 图层的插入锚点：建筑层之上、道路/注记之下。
///
/// 标准路网 Liberty 自带 `building-3d`；缺失时退到 `building` 填充层，
/// 再退到调用方给的轨迹层（此时仅影响极端样式变体）。
Future<String?> _resolveInsertionLayer(MapLibreMapController controller) async {
  try {
    final List<String> layers = (await controller.getLayerIds())
        .whereType<String>()
        .toList(growable: false);
    for (final String candidate in const <String>[
      'building-3d',
      'building-footprint',
      'building',
      'waterway',
    ]) {
      if (layers.contains(candidate)) return candidate;
    }
  } catch (error) {
    // i18n-ignore: 调试日志
    debugPrint('[focus-extras] 读取图层列表失败: $error');
  }
  return null;
}

/// 标准路网 Liberty 自带 `building-3d`；高画质显示，低画质隐藏。
/// 缺失该层时静默跳过。
Future<void> _applyBuildingExtrusion(
  MapLibreMapController controller, {
  required bool visible,
  String? belowLayerId,
}) async {
  try {
    final List<String> layers = (await controller.getLayerIds())
        .whereType<String>()
        .toList(growable: false);
    for (final String id in const <String>[
      'building-3d',
      FocusLayerIds.buildings,
    ]) {
      if (layers.contains(id)) {
        await controller.setLayerVisibility(id, visible);
        return;
      }
    }
    if (!visible) return;
    // Storybook：底图只有 `building-footprint`（fill），自建暖色拉伸层。
    await controller.addFillExtrusionLayer(
      'openmaptiles',
      FocusLayerIds.buildings,
      const FillExtrusionLayerProperties(
        fillExtrusionColor: '#e2d2b0',
        fillExtrusionOpacity: 0.72,
        fillExtrusionHeight: <Object?>[
          'coalesce',
          <Object?>['get', 'render_height'],
          <Object?>['get', 'height'],
          8,
        ],
        fillExtrusionBase: 0,
        fillExtrusionVerticalGradient: false,
      ),
      sourceLayer: 'building',
      minzoom: 13.0,
      belowLayerId: belowLayerId,
    );
  } catch (error) {
    // i18n-ignore: 调试日志
    debugPrint('[focus-extras] 建筑拉伸层切换失败: $error');
  }
}

List<Object?> _reliefColorExpression(bool dark) {
  final List<Object?> stops = dark
      ? <Object?>[
          0,
          '#0a1416',
          600,
          '#0d1c1c',
          1200,
          '#132326',
          2000,
          '#1b2b33',
          3000,
          '#26303c',
          4200,
          '#33404f',
        ]
      : <Object?>[
          0,
          '#e7dcc2',
          600,
          '#e1d3b4',
          1200,
          '#d8c8a6',
          2000,
          '#e2d2ad',
          3000,
          '#eee3ca',
          4200,
          '#faf5e7',
        ];
  return <Object?>[
    'interpolate',
    <Object?>['linear'],
    <Object?>['elevation'],
    ...stops,
  ];
}

/// 专注页低画质时的图层档位：共用标准路网，仅关闭 color relief 与
/// 3D 建筑，保留 tilt + hillshade。
bool focusUsesFlatBasemap(AnimationQuality quality) =>
    quality == AnimationQuality.low;

/// 天空与大气用「背景色 + 地平线渐变带」模拟（`setSky` 移动端不可用）。
class FocusHorizonBand extends StatelessWidget {
  const FocusHorizonBand({
    super.key,
    required this.dark,
    this.heightFactor = 0.38,
  });

  final bool dark;
  final double heightFactor;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double height = constraints.maxHeight * heightFactor;
          if (height <= 0) return const SizedBox.shrink();
          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: CustomPaint(painter: _HorizonBandPainter(dark: dark)),
            ),
          );
        },
      ),
    );
  }
}

class _HorizonBandPainter extends CustomPainter {
  const _HorizonBandPainter({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    // 亮色（Storybook）：暖白天光收进浅青地平线，与 2D 海色同族。
    final Color top = dark ? const Color(0xFF0D1522) : const Color(0xFFD3E9F2);
    final Color mid = dark ? const Color(0xFF182436) : const Color(0xFFF4ECDB);
    final Paint sky = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          top.withValues(alpha: 0.86),
          mid.withValues(alpha: 0.36),
          mid.withValues(alpha: 0),
        ],
        stops: const <double>[0, 0.52, 1],
      ).createShader(rect);
    canvas.drawRect(rect, sky);
  }

  @override
  bool shouldRepaint(_HorizonBandPainter oldDelegate) =>
      oldDelegate.dark != dark;
}

/// 专注页的轨迹图层尺寸（Web `trail-halo` / `trail-remaining` / `trail-walked`）。
abstract final class FocusTrailMetrics {
  static const double haloWidth = 12;
  static const double haloBlur = 3;
  static const double remainingWidth = 3.5;
  static const List<double> remainingDash = <double>[2, 2.2];
  static const double walkedCasingWidth = 8.5;
  static const double walkedWidth = 5;
}

/// 专注页轨迹光晕颜色。
Color focusHaloColor(TrailPalette palette) =>
    palette.glow.withValues(alpha: palette.haloAlpha);

/// 专注页未走轨迹颜色。
Color focusRemainingColor(TrailPalette palette) => palette.strokeMuted;

/// 专注页光晕仅在详细画质下绘制。
bool focusHaloEnabled(AnimationQuality quality) =>
    quality == AnimationQuality.high;
