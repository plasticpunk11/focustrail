import '../../../l10n/generated/app_localizations.dart';

/// 山行日记 · 心境与天气预设。
///
/// 列表里的值就是**数据库存储值**（保持中文原样，历史记录与
/// `test/fixtures/golden_expectations.json` 都依赖它们），界面展示统一走
/// [journalMoodLabel] / [journalWeatherLabel] 映射到 ARB——切语言只换标签，
/// 不重写已落库的记录。
const List<String> kMoodOptions = <String>[
  '沉静心流', // i18n-ignore: 持久化存储值
  '充实舒展', // i18n-ignore: 持久化存储值
  '从容蓄力', // i18n-ignore: 持久化存储值
  '豁然开朗', // i18n-ignore: 持久化存储值
  '微倦扎营', // i18n-ignore: 持久化存储值
];

const List<String> kWeatherOptions = <String>[
  '晴朗微风', // i18n-ignore: 持久化存储值
  '山脊薄雾', // i18n-ignore: 持久化存储值
  '云海初开', // i18n-ignore: 持久化存储值
  '星夜清寒', // i18n-ignore: 持久化存储值
  '林间细雨', // i18n-ignore: 持久化存储值
];

/// 心境展示名；未知值（历史导入 / 自定义）原样返回，不吞数据。
String journalMoodLabel(AppLocalizations l10n, String raw) =>
    switch (kMoodOptions.indexOf(raw)) {
      0 => l10n.cabinMoodCalm,
      1 => l10n.cabinMoodUpright,
      2 => l10n.cabinMoodSteady,
      3 => l10n.cabinMoodClear,
      4 => l10n.cabinMoodTired,
      _ => raw,
    };

/// 天气展示名；未知值原样返回。
String journalWeatherLabel(AppLocalizations l10n, String raw) =>
    switch (kWeatherOptions.indexOf(raw)) {
      0 => l10n.cabinWeatherClearBreeze,
      1 => l10n.cabinWeatherRidgeMist,
      2 => l10n.cabinWeatherCloudSea,
      3 => l10n.cabinWeatherStarryCold,
      4 => l10n.cabinWeatherForestRain,
      _ => raw,
    };
