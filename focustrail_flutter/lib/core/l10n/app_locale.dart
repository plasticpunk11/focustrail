import 'package:flutter/widgets.dart';

import '../../domain/models/enums.dart';
import '../../l10n/generated/app_localizations.dart';

/// 繁体中文 locale。
///
/// 注意：`Locale('zh', 'Hant')` 的第二个位置参数是 **countryCode**，不是
/// scriptCode，必须用 `Locale.fromSubtags`，否则生成类会退回简体。
const Locale kZhHantLocale = Locale.fromSubtags(
  languageCode: 'zh',
  scriptCode: 'Hant',
);

/// 伪语言（`dart run tool/i18n.dart pseudo` 生成）：只用于溢出巡检，不对外发布。
///
/// 用 `zh_XA` 而非 `qps`：gen-l10n 会拒绝 `qps` 这类非 IANA 语言子标签，
/// `XA` 是保留区号，不会与真实地区冲突。
const Locale kPseudoAppLocale = Locale.fromSubtags(
  languageCode: 'zh',
  countryCode: 'XA',
);

/// `flutter run --dart-define=I18N_PSEUDO=true` 时强制伪语言。
const bool kPseudoLocaleEnabled = bool.fromEnvironment('I18N_PSEUDO');

/// 应用支持的语言集合（顺序即匹配优先级）。
///
/// 简体用 base `zh` 而不是 `zh_Hans`：gen-l10n 在有 `zh_Hant` 时强制要求
/// base `zh` 存在（见 docs/i18n-localization-execution-plan.md D2）。
///
/// 放在 core 层而不是 app 层：`features/**` 允许依赖 core，不允许依赖
/// `app/**`（见 tool/check_layers.dart 规则 7）。
const List<Locale> kSupportedAppLocales = <Locale>[
  Locale('zh'),
  Locale('en'),
  Locale('ja'),
  kZhHantLocale,
  if (kPseudoLocaleEnabled) kPseudoAppLocale,
];

/// 手选偏好 → 强制的 app locale；`system` 返回 null 交给系统解析。
Locale? appLocaleOverride(AppLocalePref pref) => switch (pref) {
  AppLocalePref.system => null,
  AppLocalePref.zh => const Locale('zh'),
  AppLocalePref.en => const Locale('en'),
  AppLocalePref.ja => const Locale('ja'),
  AppLocalePref.zhHant => kZhHantLocale,
};

/// 系统 locale 的应用侧解析。
///
/// 必须显式处理 `zh-TW / zh-HK / zh-MO` 这种**不带 script** 的 locale：
/// Flutter 默认的 base locale 匹配会把它们落到简体 `zh`。
Locale resolveAppLocale(Locale? locale, Iterable<Locale> supported) {
  if (locale == null) return const Locale('zh');

  final String language = locale.languageCode.toLowerCase();
  if (language == 'ja') return const Locale('ja');
  if (language == 'zh') {
    final String? script = locale.scriptCode;
    final String country = (locale.countryCode ?? '').toUpperCase();
    if (country == 'XA') return kPseudoAppLocale;
    if (script == 'Hant' ||
        country == 'TW' ||
        country == 'HK' ||
        country == 'MO') {
      return kZhHantLocale;
    }
    return const Locale('zh');
  }
  // 兜底：语言码直接出现在 supported 里就返回它（新增语言只改
  // `kSupportedAppLocales`，不需要再改这个函数）。
  for (final Locale candidate in supported) {
    if (candidate.languageCode.toLowerCase() == language) {
      return candidate;
    }
  }
  return const Locale('en');
}

/// 昵称展示值：数据库存空串表示「未设置」，回落当前语言的默认名。
String displayNickname(AppLocalizations l10n, String? raw) {
  final String trimmed = (raw ?? '').trim();
  return trimmed.isEmpty ? l10n.settingsDefaultNickname : trimmed;
}

/// CozyRoom 随记标题展示值：空串回落当前语言的「无题随记」。
String displayCozyDiaryTitle(AppLocalizations l10n, String? raw) {
  final String trimmed = (raw ?? '').trim();
  return trimmed.isEmpty ? l10n.cozyDiaryUntitled : trimmed;
}
