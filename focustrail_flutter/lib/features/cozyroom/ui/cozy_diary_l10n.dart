import '../../../l10n/generated/app_localizations.dart';

/// 生活日记 · 心境预设。
///
/// 列表里的值就是**数据库存储值**（保持中文原样，历史记录与
/// `test/features/cozyroom` 的断言都依赖它们），界面展示统一走
/// [cozyMoodLabel] 映射到 ARB——切语言只换标签，不重写已落库的记录。
const List<String> kCozyDiaryMoods = <String>[
  '开心', // i18n-ignore: 持久化存储值
  '平静', // i18n-ignore: 持久化存储值
  '灵感', // i18n-ignore: 持久化存储值
  '小确幸', // i18n-ignore: 持久化存储值
];

/// 心境展示名；未知值（历史导入 / 自定义）原样返回，不吞数据。
String cozyMoodLabel(AppLocalizations l10n, String raw) =>
    switch (kCozyDiaryMoods.indexOf(raw)) {
      0 => l10n.cozyDiaryMoodHappy,
      1 => l10n.cozyDiaryMoodCalm,
      2 => l10n.cozyDiaryMoodInspired,
      3 => l10n.cozyDiaryMoodJoy,
      _ => raw,
    };
