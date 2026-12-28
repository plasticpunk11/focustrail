import 'dart:ui' show Locale;

/// 底图地名本地化：把 Flutter [Locale] 归一到 Storybook 静态样式变体键。
///
/// 地名语言与字形由构建期生成的样式资产固化（4 份 `storybook_light*.json`），
/// 字段优先级与 `/` 并列双名清洗的真源在 `tools/storybook_style.mjs` 的
/// `MAP_LABEL_NAME_FIELDS`，由 `tools/port_storybook_style.mjs` 落盘、
/// `tools/check_storybook_style.mjs` 校验。这样跨端零运行时样式改写，
/// 避免 `setLayerProperties` 传 null 重置其他标注属性。
abstract final class MapLabelLocalization {
  /// 支持的底图地名语言键（与 `STORYBOOK_LOCALE_VARIANTS` 同源）。
  static const Set<String> supportedLocales = <String>{
    'zh',
    'zh_Hant',
    'en',
    'ja',
  };

  /// 把 [Locale] 归一到策略键；未支持语言回退简体中文基线。
  static String localeKey(Locale? locale) {
    if (locale == null) return 'zh';
    final String language = locale.languageCode.toLowerCase();
    if (language.contains('hant')) return 'zh_Hant';
    if (language != 'zh') {
      return supportedLocales.contains(language) ? language : 'zh';
    }
    final String script = locale.scriptCode?.toLowerCase() ?? '';
    if (script == 'hant') return 'zh_Hant';
    // 部分平台把繁体报成 zh_TW / zh_HK / zh_MO。
    final String country = locale.countryCode?.toUpperCase() ?? '';
    if (const <String>{'TW', 'HK', 'MO'}.contains(country)) return 'zh_Hant';
    return 'zh';
  }
}
