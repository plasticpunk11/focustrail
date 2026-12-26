@Tags(<String>['golden'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/services/journal_achievement_defs.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/achievement_passport_view.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/journal_achievement_l10n.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/passport_sticker_detail.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import 'journal_test_harness.dart';

/// 成就手帐三态黄金基准（Windows 参考环境）。
///
/// 关闭动效保证可领取贴纸的呼吸/星芒不会造成像素漂移。
void main() {
  setUpAll(_loadFonts);

  testWidgets('贴纸墙：全部 / 待揭筛选 / 详情', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    // 显式时间戳：WebMemoryJournalStore 用 microsecondsSinceEpoch 生成 page id，
    // 连续 savePage 若落在同一微秒会互相覆盖，导致页数在 2/3 之间抖动。
    await store.savePage(
      testJournalEditor(),
      now: DateTime.utc(2026, 12, 13, 8, 0, 1),
    );
    await store.savePage(
      testJournalEditor(),
      now: DateTime.utc(2026, 12, 13, 8, 0, 2),
    );
    await store.savePage(
      testJournalEditor(),
      now: DateTime.utc(2026, 12, 13, 8, 0, 3),
    );
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);

    await setJournalSurface(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      journalTestApp(container, const AchievementPassportView()),
    );
    await _settle(tester);
    await tester.pump(const Duration(milliseconds: 300));

    final BuildContext passportContext = tester.element(
      find.byType(AchievementPassportView),
    );
    final l10n = AppLocalizations.of(passportContext);
    await expectLater(
      find.byType(AchievementPassportView),
      matchesGoldenFile('passport-golden/wall.png'),
    );

    // 筛选到「待揭」：ach-first-journal 可领取。
    await tester.tap(find.text(l10n.journalPassportFilterClaimable(1)));
    await _settle(tester);
    await expectLater(
      find.byType(AchievementPassportView),
      matchesGoldenFile('passport-golden/filter.png'),
    );

    final String title = requireJournalAchievementDefinition(
      'ach-first-journal',
    ).title(l10n);
    await tester.tap(find.text(title));
    await _settle(tester);
    await expectLater(
      find.byType(PassportStickerDetail),
      matchesGoldenFile('passport-golden/detail.png'),
    );
  });
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 120));
  for (final Element element in find.byType(Image).evaluate()) {
    final Image image = element.widget as Image;
    await tester.runAsync(() => precacheImage(image.image, element));
  }
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 120));
}

Future<void> _loadFonts() async {
  const Map<String, List<String>> families = <String, List<String>>{
    'MaShanZheng': <String>['assets/journal/fonts/MaShanZheng.ttf'],
    'NotoSerifSC': <String>['assets/journal/fonts/NotoSerifSC.ttf'],
    'NotoSerifTC': <String>['assets/fonts/NotoSerifTC-Subset.ttf'],
    'NotoSerifJP': <String>['assets/fonts/NotoSerifJP-Subset.ttf'],
    'NotoSansSC': <String>['assets/fonts/NotoSansSC-Subset.ttf'],
    'PlayfairDisplay': <String>['assets/fonts/PlayfairDisplay-Variable.ttf'],
    'PlusJakartaSans': <String>['assets/fonts/PlusJakartaSans-Variable.ttf'],
  };
  for (final MapEntry<String, List<String>> entry in families.entries) {
    final FontLoader loader = FontLoader(entry.key);
    for (final String asset in entry.value) {
      final File file = File(asset);
      loader.addFont(
        Future<ByteData>.value(file.readAsBytesSync().buffer.asByteData()),
      );
    }
    await loader.load();
  }
  final File systemCjk = File('C:/Windows/Fonts/msyh.ttc');
  if (systemCjk.existsSync()) {
    final FontLoader loader = FontLoader('NotoSansSC')
      ..addFont(
        Future<ByteData>.value(systemCjk.readAsBytesSync().buffer.asByteData()),
      );
    await loader.load();
  }
  await _loadPackageIconFont();
}

Future<void> _loadPackageIconFont() async {
  final File config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return;
  final Map<String, dynamic> json =
      jsonDecode(config.readAsStringSync()) as Map<String, dynamic>;
  for (final Object? entry in json['packages'] as List<Object?>) {
    final Map<String, dynamic> package = entry! as Map<String, dynamic>;
    if (package['name'] != 'lucide_icons_flutter') continue;
    final String root = (package['rootUri'] as String).replaceFirst(
      'file:///',
      '',
    );
    final File font = File(
      Uri.decodeComponent('$root/assets/lucide.ttf').replaceAll('\\', '/'),
    );
    if (!font.existsSync()) return;
    final FontLoader loader = FontLoader('packages/lucide_icons_flutter/Lucide')
      ..addFont(
        Future<ByteData>.value(font.readAsBytesSync().buffer.asByteData()),
      );
    await loader.load();
    return;
  }
}
