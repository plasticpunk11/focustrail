import 'package:flutter/material.dart';

import '../../domain/models/enums.dart';

/// 一次解析结果：样式地址 + 调色板 + attribution。
@immutable
class MapStyleSpec {
  const MapStyleSpec({
    required this.mapStyle,
    required this.variant,
    required this.styleString,
    required this.attribution,
  });

  final MapStyle mapStyle;

  /// `liberty` 等样式变体 id。
  final String variant;

  /// 样式地址：asset 路径或远程 style URL。
  final String styleString;
  final String attribution;

  /// 标准路网 Liberty 为浅色底图，因此恒为 false；保留该字段用于
  /// 轨迹与标签配色（深色描边 + 白色描边芯）。
  bool get isDarkSurface => variant.endsWith('_dark');
}

/// 图层切换菜单项。
@immutable
class MapStyleOption {
  const MapStyleOption({
    required this.style,
    required this.label,
    required this.description,
  });

  final MapStyle style;
  final String label;
  final String description;
}

/// OpenFreeMap Liberty 标准路网样式：OSM 数据 + 标准彩色路网，免注册、
/// 无 API key、允许商用（附录 D）。
const String libertyStyleUrl = 'https://tiles.openfreemap.org/styles/liberty';

/// 样式变体 id；用于地图实例 key，切换主题时不再重建底图。
const String libertyVariant = 'liberty';

/// OpenTopoMap 地形栅格底图（附录 D：免费、注明署名即可商用）。
const String topoStyleAsset = 'assets/mapstyles/topo.json';

/// OpenStreetMap 标准栅格底图（官方瓦片，仅低频使用场景）。
const String osmStyleAsset = 'assets/mapstyles/osm.json';

/// Carto 矢量底图（暗色 Dark Matter / 浅色 Positron），免注册、无 API key。
const String cartoDarkStyleUrl =
    'https://basemaps.cartocdn.com/gl/dark-matter-gl-style/style.json';
const String cartoLightStyleUrl =
    'https://basemaps.cartocdn.com/gl/positron-gl-style/style.json';

/// 各栅格底图署名（附录 D.4）。
const String topoAttribution =
    'Map data © OpenStreetMap contributors, SRTM · Style © OpenTopoMap (CC-BY-SA)';
const String osmAttribution = '© OpenStreetMap contributors';
const String cartoAttribution = '© OpenStreetMap contributors · © CARTO';

/// 样式变体 id 表；用于地图实例 key，切换样式时重建底图、切主题时不重建。
const String topoVariant = 'topo';
const String osmVariant = 'osm';
const String cartoDarkVariant = 'carto_dark';
const String cartoLightVariant = 'carto_light';

/// `mapStyle` → 底图。
///
/// - `auto` 与 `satellite`（菜单外遗留值）→ OpenFreeMap Liberty 标准路网；
/// - `topo` / `osm` → 栅格底图 asset；
/// - `cartoDark` / `cartoLight` → Carto 矢量底图（`carto_dark` 以 `_dark`
///   结尾，`isDarkSurface` 随之为 true，轨迹启用深色配色）。
abstract final class MapStyleRegistry {
  static const String vectorAttribution =
      'OpenFreeMap © OpenMapTiles · Data from OpenStreetMap';

  static const List<MapStyleOption> layerOptions = <MapStyleOption>[
    MapStyleOption(
      style: MapStyle.auto,
      label: '标准路网',
      description: 'OpenStreetMap 彩色路网 · OpenFreeMap Liberty',
    ),
    MapStyleOption(
      style: MapStyle.topo,
      label: '地形图',
      description: '山体地形晕渲 · OpenTopoMap',
    ),
    MapStyleOption(
      style: MapStyle.osm,
      label: 'OSM 标准',
      description: 'OpenStreetMap 官方栅格底图',
    ),
    MapStyleOption(
      style: MapStyle.cartoDark,
      label: '暗色底图',
      description: 'Carto Dark Matter · 深色矢量',
    ),
    MapStyleOption(
      style: MapStyle.cartoLight,
      label: '浅色底图',
      description: 'Carto Positron · 极简浅色矢量',
    ),
  ];

  static MapStyleOption optionFor(MapStyle style) => layerOptions
      .firstWhere((MapStyleOption option) => option.style == style,
          orElse: () => layerOptions.first);

  /// 解析当前 mapStyle。
  ///
  /// [theme] 与 [focusMode] 仅为兼容既有调用保留：浅色底图不随主题反转，
  /// 专注页复用同一底图（3D 建筑由 `focus_extras` 装配）。
  static MapStyleSpec resolve({
    required MapStyle mapStyle,
    required AppThemeMode theme,
    bool focusMode = false,
  }) {
    switch (mapStyle) {
      case MapStyle.topo:
        return MapStyleSpec(
          mapStyle: mapStyle,
          variant: topoVariant,
          styleString: topoStyleAsset,
          attribution: topoAttribution,
        );
      case MapStyle.osm:
        return MapStyleSpec(
          mapStyle: mapStyle,
          variant: osmVariant,
          styleString: osmStyleAsset,
          attribution: osmAttribution,
        );
      case MapStyle.cartoDark:
        return MapStyleSpec(
          mapStyle: mapStyle,
          variant: cartoDarkVariant,
          styleString: cartoDarkStyleUrl,
          attribution: cartoAttribution,
        );
      case MapStyle.cartoLight:
        return MapStyleSpec(
          mapStyle: mapStyle,
          variant: cartoLightVariant,
          styleString: cartoLightStyleUrl,
          attribution: cartoAttribution,
        );
      case MapStyle.auto:
      case MapStyle.satellite:
        return MapStyleSpec(
          mapStyle: mapStyle,
          variant: libertyVariant,
          styleString: libertyStyleUrl,
          attribution: vectorAttribution,
        );
    }
  }
}

/// 轨迹与标签配色（源自 Web `TrailMap.tsx`）。
@immutable
class TrailPalette {
  const TrailPalette({
    required this.isDarkSurface,
    required this.strokePrimary,
    required this.strokeCasing,
    required this.strokeMuted,
    required this.surface,
    required this.labelSurface,
    required this.labelText,
    required this.labelBorder,
  });

  factory TrailPalette.forSpec(MapStyleSpec spec) {
    if (spec.isDarkSurface) {
      return const TrailPalette(
        isDarkSurface: true,
        strokePrimary: Color(0xFFF5F5F3),
        strokeCasing: Color(0xB80A0C10),
        strokeMuted: Color(0x6BF5F5F3),
        surface: Color(0xFF131315),
        labelSurface: Color(0xD10F1014),
        labelText: Color(0xFFF5F5F3),
        labelBorder: Color(0x2EFFFFFF),
      );
    }
    return const TrailPalette(
      isDarkSurface: false,
      strokePrimary: Color(0xFF18181B),
      strokeCasing: Color(0xD1FFFFFF),
      strokeMuted: Color(0x5C18181B),
      surface: Color(0xFFFFFFFF),
      labelSurface: Color(0xEBFFFFFF),
      labelText: Color(0xFF18181B),
      labelBorder: Color(0x2918181B),
    );
  }

  /// 专注页配色（对齐 Web `FocusTrailMap25D` 的蓝色信标）。
  factory TrailPalette.forFocus({required bool dark}) {
    if (dark) {
      return const TrailPalette(
        isDarkSurface: true,
        strokePrimary: Color(0xFF38BDF8),
        strokeCasing: Color(0xE60F172A),
        strokeMuted: Color(0x59CBD5E1),
        surface: Color(0xFF131315),
        labelSurface: Color(0xD10F1014),
        labelText: Color(0xFFF5F5F3),
        labelBorder: Color(0x2EFFFFFF),
      );
    }
    return const TrailPalette(
      isDarkSurface: false,
      strokePrimary: Color(0xFF0EA5E9),
      strokeCasing: Color(0xF2FFFFFF),
      strokeMuted: Color(0x471E293B),
      surface: Color(0xFFFFFFFF),
      labelSurface: Color(0xEBFFFFFF),
      labelText: Color(0xFF18181B),
      labelBorder: Color(0x2918181B),
    );
  }

  final bool isDarkSurface;
  final Color strokePrimary;
  final Color strokeCasing;
  final Color strokeMuted;
  final Color surface;
  final Color labelSurface;
  final Color labelText;
  final Color labelBorder;

  /// 地标符号强调色（对齐 Web 的 peak/water/pass/town）。
  static const Map<String, Color> landmarkAccents = <String, Color>{
    'peak': Color(0xFFF59E0B),
    'water': Color(0xFF38BDF8),
    'pass': Color(0xFFFB923C),
    'town': Color(0xFF34D399),
  };
}

/// CSS 颜色字符串（MapLibre 属性使用）。
String maplibreColor(Color color) {
  final int r = (color.r * 255).round();
  final int g = (color.g * 255).round();
  final int b = (color.b * 255).round();
  final double a = color.a;
  if (a >= 0.999) {
    String hex(int value) => value.toRadixString(16).padLeft(2, '0');
    return '#${hex(r)}${hex(g)}${hex(b)}';
  }
  return 'rgba($r,$g,$b,${a.toStringAsFixed(3)})';
}
