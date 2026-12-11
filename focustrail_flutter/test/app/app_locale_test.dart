import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app_frame.dart';
import 'package:focustrail_flutter/core/l10n/app_locale.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';

import '../helpers/app_harness.dart';

void main() {
  group('resolveAppLocale', () {
    Locale resolve(String? language, [String? country, String? script]) =>
        resolveAppLocale(
          language == null
              ? null
              : Locale.fromSubtags(
                  languageCode: language,
                  scriptCode: script,
                  countryCode: country,
                ),
          kSupportedAppLocales,
        );

    test('简体候选全部落到 zh', () {
      expect(resolve('zh'), const Locale('zh'));
      expect(resolve('zh', 'CN'), const Locale('zh'));
      expect(resolve('zh', 'SG'), const Locale('zh'));
      expect(resolve('zh', 'CN', 'Hans'), const Locale('zh'));
    });

    test('繁体候选全部落到 zh_Hant（含不带 script 的 TW/HK/MO）', () {
      expect(resolve('zh', 'TW'), kZhHantLocale);
      expect(resolve('zh', 'HK'), kZhHantLocale);
      expect(resolve('zh', 'MO'), kZhHantLocale);
      expect(resolve('zh', null, 'Hant'), kZhHantLocale);
    });

    test('ja 与其他语言', () {
      expect(resolve('ja'), const Locale('ja'));
      expect(resolve('ja', 'JP'), const Locale('ja'));
      expect(resolve('en', 'US'), const Locale('en'));
      expect(resolve('de'), const Locale('en'));
    });

    test('系统无 locale 时保持中文', () {
      expect(resolve(null), const Locale('zh'));
    });

    test('手选偏好映射', () {
      expect(appLocaleOverride(AppLocalePref.system), isNull);
      expect(appLocaleOverride(AppLocalePref.zh), const Locale('zh'));
      expect(appLocaleOverride(AppLocalePref.ja), const Locale('ja'));
      expect(
        appLocaleOverride(AppLocalePref.zhHant),
        kZhHantLocale,
      );
    });
  });

  group('AppLocalizations 接入', () {
    Future<String> boot(WidgetTester tester, AppLocalePref pref) async {
      await pumpSeededApp(tester, locale: pref);
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(AppFrame).first),
      );
      expect(l10n.localeName, isNotEmpty);
      return l10n.settingsLanguage;
    }

    testWidgets('zh 生效', (WidgetTester tester) async {
      expect(await boot(tester, AppLocalePref.zh), '语言');
    });

    testWidgets('zh_Hant 生效', (WidgetTester tester) async {
      await pumpSeededApp(tester, locale: AppLocalePref.zhHant);
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(AppFrame).first),
      );
      expect(l10n.localeName, 'zh_Hant');
      expect(l10n.settingsLanguage, '語言');
    });

    testWidgets('ja 生效', (WidgetTester tester) async {
      expect(await boot(tester, AppLocalePref.ja), '言語');
    });

    testWidgets('en 生效', (WidgetTester tester) async {
      expect(await boot(tester, AppLocalePref.en), 'Language');
    });
  });
}
