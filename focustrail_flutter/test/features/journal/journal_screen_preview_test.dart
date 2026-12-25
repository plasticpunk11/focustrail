@Tags(<String>['manual'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/text_styles.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/services/journal_achievement_defs.dart';
import 'package:focustrail_flutter/domain/services/journal_layout_engine.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_page.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/achievement_passport_view.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/journal_achievement_l10n.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/passport_sticker_detail.dart';
import 'package:focustrail_flutter/features/journal/ui/studio/journal_studio_page.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../helpers/journal_generation_test_copy.dart';
import '../../helpers/journal_memory_store.dart';
import 'journal_canvas_test.dart';
import 'journal_test_harness.dart';

void main() {
  testWidgets('生成屏幕预览', (tester) async {
    const enabled = bool.fromEnvironment(
      'JOURNAL_SCREEN_PREVIEW',
      defaultValue: false,
    );
    if (!enabled) return;
    final directory = Directory('test/features/journal/journal-screen-preview');
    directory.createSync(recursive: true);
    await setJournalSurface(tester);
    await _loadFonts();

    final trip = buildJournalTestTrip();
    final elements = generateJournalLayoutElements(
      trip,
      JournalTemplateId.routeGuide,
      styleVariant: 0,
      copy: journalTestCopy,
    );
    final editor = JournalEditorSnapshot(
      trip: trip,
      templateId: JournalTemplateId.routeGuide,
      styleVariant: 0,
      paperStyle: JournalPaperStyle.mintDots,
      fontStyle: JournalFontStyle.handwriting,
      elements: elements,
      strokes: const <JournalBrushStroke>[],
    );
    final store = MemoryJournalStore();
    final page = await store.savePage(editor);
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    AppFonts.applyLocale(const Locale('zh'));

    Future<void> capture(String name, Finder finder) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await expectLater(
        finder,
        matchesGoldenFile('journal-screen-preview/$name.png'),
      );
    }

    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await _precacheImages(tester);
    await capture('hub-pages', find.byType(JournalPage));
    await tester.tap(find.text('成就').last);
    await _precacheImages(tester);
    await capture('passport', find.byType(AchievementPassportView));

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AchievementPassportView)),
    );
    await tester.tap(find.text(l10n.journalPassportFilterClaimable(1)));
    await tester.pump();
    await _precacheImages(tester);
    await capture('passport-filter', find.byType(AchievementPassportView));

    final String firstJournalTitle = requireJournalAchievementDefinition(
      'ach-first-journal',
    ).title(l10n);
    await tester.tap(find.text(firstJournalTitle));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    await _precacheImages(tester);
    await capture('passport-detail', find.byType(PassportStickerDetail));
    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));

    container.read(journalStudioControllerProvider.notifier).restorePage(page);
    await tester.pumpWidget(
      journalTestApp(container, const JournalStudioPage()),
    );
    await _precacheImages(tester);
    await capture('studio', find.byType(JournalStudioPage));
    for (final entry in <String, String>{
      'template': '换版',
      'sticker': '图贴',
      'brush': '画笔',
      'style': '样式',
    }.entries) {
      await tester.tap(find.text(entry.value).last);
      await capture('dock-${entry.key}', find.byType(JournalStudioPage));
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  }, timeout: const Timeout(Duration(seconds: 90)));
}

Future<void> _precacheImages(WidgetTester tester) async {
  for (final Element element in find.byType(Image).evaluate()) {
    final Image widget = element.widget as Image;
    await tester.runAsync(() => precacheImage(widget.image, element));
  }
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _loadFonts() async {
  const Map<String, String> families = <String, String>{
    'MaShanZheng': 'assets/journal/fonts/MaShanZheng.ttf',
    'NotoSerifSC': 'assets/journal/fonts/NotoSerifSC.ttf',
    'NotoSerifTC': 'assets/fonts/NotoSerifTC-Subset.ttf',
    'NotoSerifJP': 'assets/fonts/NotoSerifJP-Subset.ttf',
    'ZCOOLKuaiLe': 'assets/journal/fonts/ZCOOLKuaiLe.ttf',
    'ZCOOLXiaoWei': 'assets/journal/fonts/ZCOOLXiaoWei.ttf',
    'NotoSansSC': 'assets/fonts/NotoSansSC-Subset.ttf',
    'PlusJakartaSans': 'assets/fonts/PlusJakartaSans-Variable.ttf',
  };
  for (final MapEntry<String, String> entry in families.entries) {
    final File file = File(entry.value);
    final FontLoader loader = FontLoader(entry.key)
      ..addFont(
        Future<ByteData>.value(file.readAsBytesSync().buffer.asByteData()),
      );
    await loader.load();
  }
}
