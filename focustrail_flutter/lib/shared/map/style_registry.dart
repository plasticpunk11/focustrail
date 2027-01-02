import 'package:flutter/widgets.dart';

import '../../domain/models/enums.dart';
import 'map_label_localization.dart';

/// 一次解析结果：样式地址 + 调色板 + attribution。
@immutable
class MapStyleSpec {
  const MapStyleSpec({
    required this.variant,
    required this.styleString,
    required this.attribution,
  });

  /// 样式变体 id；用于地图实例 key，只有变体真变化才重建底图。
  final String variant;

  /// 样式地址：asset 路径。
  final String styleString;
  final String attribution;

  /// 底图是否为深色。用于轨迹与标签配色（深色描边 + 白色描边芯）。
  ///
  /// 由变体名推导（`*_dark`），Storybook 恒为亮色；`gomap` 回退仍可读。
  bool get isDarkSurface => variant.endsWith('_dark');

  /// 是否为 Storybook 亮色家族。
  bool get isStorybook => variant.startsWith('storybook');
}

/// 底图家族开关。
///
/// 默认 `storybook`（全 App 亮色 2D Storybook）；
/// `--dart-define=MAP_STYLE_FAMILY=gomap` 回退到既有 GoMap 家族，
/// 与 `EXPLORE_CINEMATIC_V1` 互不依赖。
abstract final class MapStyleFamily {
  static const String _raw = String.fromEnvironment(
    'MAP_STYLE_FAMILY',
    defaultValue: 'storybook',
  );

  static bool get usesStorybook => _raw != 'gomap';
}

/// 全 App 统一底图：亮色 Storybook（参考项目 `buildStorybookMapStyle('ne2')`）。
///
/// 图层结构见 `assets/mapstyles/storybook_light.json`（43 层，由
/// `tools/port_storybook_style.mjs` 生成、`tools/check_storybook_style.mjs` 校验）。
/// OpenFreeMap 矢量瓦片 + Natural Earth II 浮雕，免注册、无 API key。
///
/// `gomap_*` 与 `soft_*` / `nav_*` 资产保留，仅作回退。
abstract final class MapStyleRegistry {
  static const String vectorAttribution =
      'OpenFreeMap © OpenMapTiles · Data from OpenStreetMap';
  static const String naturalEarthAttribution = 'Natural Earth II (CC0)';

  /// Storybook 完整署名（合规要求含 NE2）。
  static const String storybookAttribution =
      '$vectorAttribution · $naturalEarthAttribution';

  static const String storybookLightAsset =
      'assets/mapstyles/storybook_light.json';
  static const String storybookLightVariant = 'storybook_light';

  /// 回退家族：本地烘焙样式（基于 soft_light 调色）。
  static const String gomapLightAsset = 'assets/mapstyles/gomap_light.json';
  static const String gomapDarkAsset = 'assets/mapstyles/gomap_dark.json';
  static const String gomapLightVariant = 'gomap_light';
  static const String gomapDarkVariant = 'gomap_dark';

  /// 按 App locale 选择 Storybook 静态样式资产（4 语言，避免底图地名简繁混用）。
  static String storybookAssetForLocale(Locale? locale) {
    final String key = MapLabelLocalization.localeKey(locale);
    return key == 'zh'
        ? storybookLightAsset
        : 'assets/mapstyles/storybook_light_$key.json';
  }

  /// 地名语言纳入样式变体：locale 切换时重建底图以加载对应静态样式。
  static String storybookVariantForLocale(Locale? locale) {
    final String key = MapLabelLocalization.localeKey(locale);
    return key == 'zh'
        ? storybookLightVariant
        : '${storybookLightVariant}_$key';
  }

  /// 解析当前底图。
  ///
  /// - 默认：无论 App 主题与模式，统一返回亮色 Storybook（2D 永远亮色）；
  ///   按 [locale] 选择对应语言的静态样式资产（缺省为简体基线）；
  /// - `MAP_STYLE_FAMILY=gomap`：恢复「随主题深浅切换」的 GoMap 家族。
  ///
  /// [focusMode] 仅为兼容既有调用保留：专注页复用同一底图，
  /// 3D 建筑与地形增强由 `focus_extras` 装配。
  static MapStyleSpec resolve({
    required AppThemeMode theme,
    bool focusMode = false,
    Locale? locale,
  }) {
    if (MapStyleFamily.usesStorybook) {
      return MapStyleSpec(
        variant: storybookVariantForLocale(locale),
        styleString: storybookAssetForLocale(locale),
        attribution: storybookAttribution,
      );
    }
    return resolveGomap(theme);
  }

  /// `MAP_STYLE_FAMILY=gomap` 回退路径（随主题深浅切换）。
  @visibleForTesting
  static MapStyleSpec resolveGomap(AppThemeMode theme) {
    final bool dark = theme == AppThemeMode.dark;
    return MapStyleSpec(
      variant: dark ? gomapDarkVariant : gomapLightVariant,
      styleString: dark ? gomapDarkAsset : gomapLightAsset,
      attribution: vectorAttribution,
    );
  }
}

/// Storybook 底图配色（Dart 侧唯一色源）。
///
/// 色值来自参考 `MAP_PALETTE`，与 `tools/storybook_style.mjs` 保持一致；
/// 3D 地球海色 `#69c2e0` / `#4aa8d1` 与交接背景色同源。
abstract final class StorybookMapPalette {
  // 海与海岸
  static const Color ocean = Color(0xFF69C2E0);
  static const Color oceanDeep = Color(0xFF4AA8D1);
  static const Color coastalHalo = Color(0xFFE3F5F7);

  // 羊皮纸陆地基底
  static const Color land = Color(0xFFEEE4CD);

  // 路线暖橙系
  static const Color routePrimary = Color(0xFFF28B30);
  static const Color routeGlow = Color(0xFFFFCF73);
  static const Color routeInactive = Color(0xFFD99B66);

  /// 路线描边（暗墨棕）：亮底图上相对陆地 6.58:1、海面 4.12:1，
  /// 满足 WCAG 1.4.11 对「理解内容所必需的图形」3:1 的要求（A7 §6.4）。
  static const Color routeCasing = Color(0xFF7A3E10);

  // 墨色与标注
  static const Color ink = Color(0xFF2F3D48);
  static const Color inkMuted = Color(0xFF586975);
  static const Color inkWater = Color(0xFF216583);
  static const Color labelHalo = Color(0xEBFFFDF6);
  static const Color borderCountry = Color(0xFFFFFFFF);

  // 交互强调（选中/hover）
  static const Color accent = Color(0xFFFBBF24);

  // Pin 卡照片加载失败时的兜底渐变（与参考 DestinationPinCard 一致）
  static const Color pinFallbackTop = Color(0xFF83C8DC);
  static const Color pinFallbackMid = Color(0xFF84C561);
  static const Color pinFallbackBottom = Color(0xFFEBE3BA);
}

/// 地图内浮层表面 token：按「浮层所在背景」选择，而不是跟随 App 主题。
///
/// - [MapSurfaceTokens.storybook]：2D 亮色地图上（气泡、Pin 卡、聚合、控件、
///   attribution）与跨交接保留的 Pin/气泡；
/// - [MapSurfaceTokens.gomapDark]：`MAP_STYLE_FAMILY=gomap` 深色底图回退；
/// - [MapSpaceTokens.deepSpace]：3D 深空上的浮层（昼夜切换、回到全球）。
@immutable
class MapSurfaceTokens {
  const MapSurfaceTokens({
    required this.surface,
    required this.surfaceStrong,
    required this.ink,
    required this.inkMuted,
    required this.hairline,
    required this.accent,
    required this.shadow,
  });

  /// 亮色 2D 地图表面（白纸 + 墨色 + 琥珀选中）。
  static const MapSurfaceTokens storybook = MapSurfaceTokens(
    surface: Color(0xF7FFFFFF),
    surfaceStrong: Color(0xFFF3F0E5),
    ink: StorybookMapPalette.ink,
    inkMuted: StorybookMapPalette.inkMuted,
    hairline: Color(0x1F2F3D48),
    accent: StorybookMapPalette.accent,
    shadow: Color(0x2E081A20),
  );

  /// 深色底图回退（GoMap dark）上的地图内浮层。
  static const MapSurfaceTokens gomapDark = MapSurfaceTokens(
    surface: Color(0xF21C1C20),
    surfaceStrong: Color(0xFF131315),
    ink: Color(0xFFF5F5F3),
    inkMuted: Color(0xFFA1A1A8),
    hairline: Color(0x2EFFFFFF),
    accent: StorybookMapPalette.accent,
    shadow: Color(0x66000000),
  );

  /// 按底图变体选择（`isDarkSurface` 推导，不写死）。
  static MapSurfaceTokens forSpec(MapStyleSpec spec) =>
      spec.isDarkSurface ? gomapDark : storybook;

  final Color surface;
  final Color surfaceStrong;
  final Color ink;
  final Color inkMuted;
  final Color hairline;
  final Color accent;
  final Color shadow;
}

/// 3D 深空浮层 token（地球态控件、深空提示）。
abstract final class MapSpaceTokens {
  /// 深空上的玻璃底：沿用 App 深色 chrome，不随 2D 亮色换肤。
  static const MapSurfaceTokens deepSpace = MapSurfaceTokens(
    surface: Color(0xE60F1014),
    surfaceStrong: Color(0xFF1C1C20),
    ink: Color(0xFFF5F5F3),
    inkMuted: Color(0xFFA1A1A8),
    hairline: Color(0x2EFFFFFF),
    accent: StorybookMapPalette.accent,
    shadow: Color(0x66000000),
  );
}

/// 轨迹与标签配色。
@immutable
class TrailPalette {
  const TrailPalette({
    required this.isDarkSurface,
    required this.basemap,
    required this.strokePrimary,
    required this.strokeCasing,
    this.strokeCasingStrong,
    required this.strokeMuted,
    required this.glow,
    required this.haloAlpha,
    required this.surface,
    required this.labelSurface,
    required this.labelText,
    required this.labelBorder,
  });

  /// Storybook 亮色：暖橙轨迹 + 纸白描边，落在羊皮纸底图上。
  static const TrailPalette storybook = TrailPalette(
    isDarkSurface: false,
    basemap: StorybookMapPalette.land,
    strokePrimary: StorybookMapPalette.routePrimary,
    strokeCasing: Color(0xFFFFF6E4),
    // WCAG 1.4.11：路线描边相对陆地 6.58:1、相对海面 4.12:1；
    // 橙芯 / 未走点线相对描边 3.37 / 3.50，均 ≥3:1（详见 a7-report §5.5）。
    strokeCasingStrong: StorybookMapPalette.routeCasing,
    strokeMuted: StorybookMapPalette.routeInactive,
    glow: StorybookMapPalette.routeGlow,
    haloAlpha: 0.55,
    surface: Color(0xFFFFFFFF),
    labelSurface: Color(0xF2FFFDF6),
    labelText: StorybookMapPalette.ink,
    labelBorder: Color(0x332F3D48),
  );

  /// GoMap 亮色回退（`MAP_STYLE_FAMILY=gomap`），保持既有墨线观感。
  static const TrailPalette gomapLight = TrailPalette(
    isDarkSurface: false,
    basemap: Color(0xFFEFF3ED),
    strokePrimary: Color(0xFF18181B),
    strokeCasing: Color(0xD1FFFFFF),
    strokeMuted: Color(0x5C18181B),
    glow: Color(0xFF18181B),
    haloAlpha: 0.26,
    surface: Color(0xFFFFFFFF),
    labelSurface: Color(0xEBFFFFFF),
    labelText: Color(0xFF18181B),
    labelBorder: Color(0x2918181B),
  );

  /// GoMap 深色回退。
  static const TrailPalette gomapDark = TrailPalette(
    isDarkSurface: true,
    basemap: Color(0xFF131315),
    strokePrimary: Color(0xFFF5F5F3),
    strokeCasing: Color(0xB80A0C10),
    strokeMuted: Color(0x6BF5F5F3),
    glow: Color(0xFFF5F5F3),
    haloAlpha: 0.28,
    surface: Color(0xFF131315),
    labelSurface: Color(0xD10F1014),
    labelText: Color(0xFFF5F5F3),
    labelBorder: Color(0x2EFFFFFF),
  );

  factory TrailPalette.forSpec(MapStyleSpec spec) {
    if (spec.isDarkSurface) return gomapDark;
    return spec.isStorybook ? storybook : gomapLight;
  }

  /// 专注页配色：Storybook 暖底橙线。
  ///
  /// 保留 `FocusTrailMetrics` 的线宽/光晕/虚线形态分层（不只靠色相）；
  /// `dark` 由 `spec.isDarkSurface` 推导，Storybook 恒 false，
  /// `gomap` 回退时仍是浅线 + 深 halo。
  factory TrailPalette.forFocus({required bool dark}) {
    if (dark) return gomapDark;
    return storybook;
  }

  final bool isDarkSurface;

  /// 底图陆地底色（非 active 占位与离线示意图背景，避免深色闪屏）。
  final Color basemap;

  final Color strokePrimary;
  final Color strokeCasing;
  final Color strokeMuted;

  /// 路线暗色描边（可空）：用于让「橙芯 + 描边」在亮底图上有 ≥3:1 的边界对比。
  ///
  /// 为 null 时回退到 [strokeCasing]（GoMap 亮/深色回退保持既有观感）。
  final Color? strokeCasingStrong;

  /// 路线实际描边色。
  Color get routeCasing => strokeCasingStrong ?? strokeCasing;

  /// 光晕/高亮色（Storybook 为暖金 `#ffcf73`）。
  final Color glow;

  /// 光晕透明度（亮底需要更高不透明度才能形成柔和外扩）。
  final double haloAlpha;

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

/// WCAG 2.x 对比度（1.0–21.0）。
///
/// 用于非文本对比验收（1.4.11 要求「理解内容所必需的图形」≥3:1）；
/// 按 sRGB 相对亮度计算，不做透明度合成。
double wcagContrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}
