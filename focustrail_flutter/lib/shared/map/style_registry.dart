import 'package:flutter/widgets.dart';

import '../../domain/models/enums.dart';

/// 一次解析结果：样式地址 + 调色板 + attribution。
@immutable
class MapStyleSpec {
  const MapStyleSpec({
    required this.variant,
    required this.styleString,
    required this.attribution,
  });

  /// 样式变体 id；用于地图实例 key，切换主题时重建底图。
  final String variant;

  /// 样式地址：asset 路径。
  final String styleString;
  final String attribution;

  /// GoMap 深色版为深色底图；用于轨迹与标签配色
  /// （深色描边 + 白色描边芯）。
  bool get isDarkSurface => variant.endsWith('_dark');
}

/// GoMap 家族底图（奶油底 + 灰绿植被 + 粉蓝水系 + 白色路网 + 低 zoom
/// 山体绿调晕渲；深色版为同家族深暖灰）。OSM 数据 + OpenFreeMap 矢量瓦片，
/// 免注册、无 API key、允许商用。
abstract final class MapStyleRegistry {
  static const String vectorAttribution =
      'OpenFreeMap © OpenMapTiles · Data from OpenStreetMap';

  /// 本地烘焙样式（基于 soft_light 调色；烘焙脚本见仓库 tools）。
  static const String gomapLightAsset = 'assets/mapstyles/gomap_light.json';
  static const String gomapDarkAsset = 'assets/mapstyles/gomap_dark.json';

  /// 样式变体 id；用于地图实例 key，切换主题时不再误重建。
  static const String gomapLightVariant = 'gomap_light';
  static const String gomapDarkVariant = 'gomap_dark';

  /// 解析当前底图：同一家族深浅两版，随 [theme] 自动切换。
  ///
  /// 全 App 仅此一种样式家族；历史遗留的 `mapStyle` 设置值不再影响底图。
  /// [focusMode] 仅为兼容既有调用保留：专注页复用同一底图
  /// （3D 建筑与地形由 `focus_extras` 装配）。
  static MapStyleSpec resolve({
    required AppThemeMode theme,
    bool focusMode = false,
  }) {
    final bool dark = theme == AppThemeMode.dark;
    return MapStyleSpec(
      variant: dark ? gomapDarkVariant : gomapLightVariant,
      styleString: dark ? gomapDarkAsset : gomapLightAsset,
      attribution: vectorAttribution,
    );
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

  /// 专注页配色 —— 方案 A「中性灰纸 + 墨线」。
  ///
  /// 用明度/宽度/形状分层，不靠色相（见 docs/focus-session-map-visual-redesign.md §4）。
  /// 浅色：近黑墨线 `#141416` + 白色 halo + 中灰未走线 `#9a9a96`；
  /// 深色：浅灰墨线 + 深色 halo。与 App 的黑白灰 token 一致。
  factory TrailPalette.forFocus({required bool dark}) {
    if (dark) {
      return const TrailPalette(
        isDarkSurface: true,
        strokePrimary: Color(0xFFEDEDEB),
        strokeCasing: Color(0xE60A0A0C),
        strokeMuted: Color(0x7A9A9A96),
        surface: Color(0xFF131315),
        labelSurface: Color(0xD10F1014),
        labelText: Color(0xFFF5F5F3),
        labelBorder: Color(0x2EFFFFFF),
      );
    }
    return const TrailPalette(
      isDarkSurface: false,
      strokePrimary: Color(0xFF141416),
      strokeCasing: Color(0xF2FFFFFF),
      strokeMuted: Color(0x729A9A96),
      surface: Color(0xFFFFFFFF),
      labelSurface: Color(0xEBFFFFFF),
      labelText: Color(0xFF141416),
      labelBorder: Color(0x29141416),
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
