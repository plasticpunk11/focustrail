@Tags(<String>['manual'])
library;

import 'dart:convert';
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
import 'package:focustrail_flutter/features/journal/ui/passport/holo_sticker_card.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/journal_achievement_l10n.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/passport_sticker_detail.dart';
import 'package:focustrail_flutter/features/journal/ui/studio/journal_studio_page.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../helpers/journal_generation_test_copy.dart';
import '../../helpers/journal_memory_store.dart';
import 'journal_canvas_test.dart';
import 'journal_test_harness.dart';

/// 验收截图（Task 3/5/6/8/11 的 rubric 证据）。
///
/// 只在显式开启时运行并写入 PNG：
///   flutter test --update-goldens \
///     --dart-define=JOURNAL_EVIDENCE=true \
///     test/features/journal/journal_evidence_capture_test.dart
///
/// 产物目录：test/features/journal/journal-evidence/
void main() {
  testWidgets('生成验收截图矩阵', (WidgetTester tester) async {
    const bool enabled = bool.fromEnvironment(
      'JOURNAL_EVIDENCE',
      defaultValue: false,
    );
    if (!enabled) return;

    Directory(
      'test/features/journal/journal-evidence',
    ).createSync(recursive: true);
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
      strokes: List<JournalBrushStroke>.generate(
        12,
        (int i) => JournalBrushStroke(
          id: 'stroke-$i',
          points: <JournalBrushPoint>[
            JournalBrushPoint(x: 40.0 + i * 8, y: 60.0 + i * 4),
            JournalBrushPoint(x: 80.0 + i * 8, y: 66.0 + i * 4),
          ],
          color: '#1F1F1F',
          width: 4,
          mode: JournalBrushMode.pen,
        ),
        growable: false,
      ),
    );

    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);

    Future<void> capture(String name, Finder finder) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      await expectLater(
        finder,
        matchesGoldenFile('journal-evidence/$name.png'),
      );
    }

    // ---- Hub 空态 / 单页 / 多页（zh, 390x844, 浅色） ----
    AppFonts.applyLocale(const Locale('zh'));
    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await _precacheImages(tester);
    await capture('hub-empty', find.byType(JournalPage));

    final SavedJournalPage page = await store.savePage(editor);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    await _precacheImages(tester);
    await capture('hub-single-page', find.byType(JournalPage));

    for (final JournalTemplateId other in <JournalTemplateId>[
      JournalTemplateId.timelineNotes,
      JournalTemplateId.fieldAtlas,
    ]) {
      await store.savePage(
        JournalEditorSnapshot(
          trip: trip,
          templateId: other,
          styleVariant: 0,
          paperStyle: JournalPaperStyle.creamDots,
          fontStyle: JournalFontStyle.literary,
          elements: generateJournalLayoutElements(
            trip,
            other,
            styleVariant: 0,
            copy: journalTestCopy,
          ),
          strokes: const <JournalBrushStroke>[],
        ),
      );
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    await _precacheImages(tester);
    await capture('hub-multi-pages', find.byType(JournalPage));

    // ---- 成就贴纸墙：全部 / 待揭筛选 / 详情 ----
    await tester.tap(find.text('成就').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    await _precacheImages(tester);
    await capture('passport-wall', find.byType(AchievementPassportView));

    final BuildContext passportContext = tester.element(
      find.byType(AchievementPassportView),
    );
    final l10n = AppLocalizations.of(passportContext);
    await tester.tap(find.text(l10n.journalPassportFilterClaimable(1)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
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

    // ---- Holo 贴纸三态细节 ----
    await tester.pumpWidget(
      journalTestApp(
        container,
        const ColoredBox(
          color: Color(0xFFF6F6F4),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                HoloStickerCard(
                  assetPath: 'assets/journal/stickers/ach-first-journal.png',
                  claimed: false,
                  claimable: false,
                  semanticLabel: 'locked',
                ),
                SizedBox(width: 12),
                HoloStickerCard(
                  assetPath: 'assets/journal/stickers/ach-first-journal.png',
                  claimed: false,
                  claimable: true,
                  semanticLabel: 'claimable',
                ),
                SizedBox(width: 12),
                HoloStickerCard(
                  assetPath: 'assets/journal/stickers/ach-first-journal.png',
                  claimed: true,
                  claimable: false,
                  semanticLabel: 'claimed',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await _precacheImages(tester);
    await capture('holo-states', find.byType(Row).first);

    // ---- 创作台与六类工具抽屉 ----
    container.read(journalStudioControllerProvider.notifier).restorePage(page);
    await tester.pumpWidget(
      journalTestApp(container, const JournalStudioPage()),
    );
    await _precacheImages(tester);
    await capture('studio', find.byType(JournalStudioPage));
    for (final MapEntry<String, String> entry in <String, String>{
      'trip': '旅途',
      'template': '换版',
      'sticker': '图贴',
      'frame': '相框',
      'brush': '画笔',
      'style': '样式',
    }.entries) {
      await tester.tap(find.text(entry.value).last);
      await tester.pump();
      await _precacheImages(tester);
      await capture('dock-${entry.key}', find.byType(JournalStudioPage));
    }

    // ---- 深色模式：Hub / 创作台 / 护照 ----
    await tester.pumpWidget(
      journalTestApp(
        container,
        const JournalPage(),
        brightness: Brightness.dark,
      ),
    );
    await _precacheImages(tester);
    await capture('hub-dark', find.byType(JournalPage));
    container.read(journalStudioControllerProvider.notifier).restorePage(page);
    await tester.pumpWidget(
      journalTestApp(
        container,
        const JournalStudioPage(),
        brightness: Brightness.dark,
      ),
    );
    await _precacheImages(tester);
    await capture('studio-dark', find.byType(JournalStudioPage));
    await tester.pumpWidget(
      journalTestApp(
        container,
        const JournalPage(),
        brightness: Brightness.dark,
      ),
    );
    await tester.pump();
    await tester.tap(find.text('成就').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    await _precacheImages(tester);
    await capture('passport-dark', find.byType(JournalPage));

    // ---- 四语言 Hub ----
    for (final MapEntry<String, Locale> entry in <String, Locale>{
      'en': const Locale('en'),
      'ja': const Locale('ja'),
      'zh-hant': const Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hant',
      ),
    }.entries) {
      await tester.pumpWidget(
        journalTestApp(
          container,
          JournalPage(key: ValueKey<String>('hub-${entry.key}')),
          locale: entry.value,
        ),
      );
      await _precacheImages(tester);
      await capture('hub-${entry.key}', find.byType(JournalPage));
      final l10n = AppLocalizations.of(
        tester.element(find.byType(JournalPage)),
      );
      await tester.tap(find.text(l10n.journalSectionAchievements).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      await _precacheImages(tester);
      await capture(
        'passport-${entry.key}',
        find.byType(AchievementPassportView),
      );
    }

    // ---- 大字号与窄屏 ----
    AppFonts.applyLocale(const Locale('zh'));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await _precacheImages(tester);
    await capture('hub-large-text', find.byType(JournalPage));
    tester.platformDispatcher.clearTextScaleFactorTestValue();

    tester.view.physicalSize = const Size(320, 700);
    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await _precacheImages(tester);
    await capture('hub-narrow', find.byType(JournalPage));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  }, timeout: const Timeout(Duration(minutes: 5)));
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
  const Map<String, List<String>> families = <String, List<String>>{
    'MaShanZheng': <String>['assets/journal/fonts/MaShanZheng.ttf'],
    // P1-1：NotoSerifSC 只用全量版（子集码位被其完全包含）。
    'NotoSerifSC': <String>['assets/journal/fonts/NotoSerifSC.ttf'],
    'NotoSerifTC': <String>['assets/fonts/NotoSerifTC-Subset.ttf'],
    'NotoSerifJP': <String>['assets/fonts/NotoSerifJP-Subset.ttf'],
    'ZCOOLKuaiLe': <String>['assets/journal/fonts/ZCOOLKuaiLe.ttf'],
    'ZCOOLXiaoWei': <String>['assets/journal/fonts/ZCOOLXiaoWei.ttf'],
    'NotoSansSC': <String>['assets/fonts/NotoSansSC-Subset.ttf'],
    'NotoSansTC': <String>['assets/fonts/NotoSansTC-Subset.ttf'],
    'NotoSansJP': <String>['assets/fonts/NotoSansJP-Subset.ttf'],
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
  await _loadPackageIconFont();
  // 子集字体只覆盖 ARB 用字；真机由系统字体兜底。截图环境补一份系统 CJK 字体
  // 作为同族追加，仅用于补齐子集外的繁体/日文字形，避免截图出现空格假象。
  final File systemCjk = File('C:/Windows/Fonts/msyh.ttc');
  if (systemCjk.existsSync()) {
    for (final String family in <String>[
      'NotoSansSC',
      'NotoSansTC',
      'NotoSansJP',
    ]) {
      final FontLoader loader = FontLoader(family)
        ..addFont(
          Future<ByteData>.value(
            systemCjk.readAsBytesSync().buffer.asByteData(),
          ),
        );
      await loader.load();
    }
  }
}

/// Lucide 是 package 字体，测试里不会自动注册，需要按 package 路径手动加载。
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
