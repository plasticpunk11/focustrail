import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/overlay_host.dart';
import 'package:focustrail_flutter/core/widgets/app_button.dart';
import 'package:focustrail_flutter/core/widgets/app_icon_button.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_notebook_view.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_page.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/achievement_passport_view.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/holo_sticker_card.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/passport_palette.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/passport_sticker_detail.dart';
import 'package:focustrail_flutter/features/journal/ui/postcards/postcard_gallery_view.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import 'diary_ui_harness.dart';
import 'journal_test_harness.dart';

List<FocusSession> get _sampleDiarySessions => <FocusSession>[
  diaryHike(
    id: 's-layout-1',
    startedLocal: DateTime(2026, 12, 26, 8, 0),
    endedLocal: DateTime(2026, 12, 26, 9, 20),
    effectiveSeconds: 4800,
    metersEarned: 4100,
  ),
];

void main() {
  for (final Locale locale in <Locale>[
    const Locale('zh'),
    const Locale('en'),
    const Locale('ja'),
    const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ]) {
    testWidgets('${locale.toLanguageTag()} 320 大字号旅记三分区无溢出且图标有语义', (
      WidgetTester tester,
    ) async {
      final ProviderContainer container = diaryTestContainer(
        sessions: _sampleDiarySessions,
      );
      addTearDown(container.dispose);
      await setJournalSurface(
        tester,
        size: const Size(320, 700),
        textScaler: const TextScaler.linear(1.3),
      );
      await tester.pumpWidget(
        diaryTestShell(
          container: container,
          home: const JournalPage(),
          locale: locale,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);

      final SemanticsHandle semantics = tester.ensureSemantics();
      expect(
        find.byWidgetPredicate(
          (Widget w) =>
              w is Semantics &&
              w.properties.button == true &&
              w.properties.label?.isNotEmpty == true,
        ),
        findsWidgets,
      );
      semantics.dispose();
      _expectMinimumButtonHitSizes(tester);

      // 打开月历弹窗、一级切换明信片，窄屏大字号均不溢出。
      await tester.tap(
        find.byKey(const ValueKey<String>('journal-diary-calendar-button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.byKey(const ValueKey<String>('diary-calendar-sheet')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.byKey(const ValueKey<String>('diary-calendar-close')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);

      await tester.tap(
        find.byKey(const ValueKey<String>('journal-section-postcards')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(PostcardGalleryView), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('390×844 深色成就墙保持浅色画布且减少动态效果可渲染', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    await store.savePage(testJournalEditor());
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      journalTestApp(
        container,
        const AchievementPassportView(),
        brightness: Brightness.dark,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    expect(find.byType(AchievementPassportView), findsOneWidget);
    expect(find.byType(HoloStickerCard), findsWidgets);
    // 深色模式下成就页仍是浅色暖纸画布。
    final ColoredBox canvas = tester.widget<ColoredBox>(
      find.byKey(const ValueKey<String>('journal-passport-canvas')),
    );
    expect(canvas.color, PassportPalette.canvas);
    expect(canvas.color.computeLuminance(), greaterThan(0.6));
    _expectMinimumButtonHitSizes(tester);
  });

  for (final Locale locale in <Locale>[
    const Locale('zh'),
    const Locale('en'),
    const Locale('ja'),
    const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ]) {
    testWidgets('${locale.toLanguageTag()} 320×700 大字号成就墙与详情无溢出', (
      WidgetTester tester,
    ) async {
      final store = MemoryJournalStore();
      await store.savePage(testJournalEditor());
      final container = ProviderContainer(
        overrides: journalProviderOverrides(store),
      );
      addTearDown(container.dispose);
      await setJournalSurface(
        tester,
        size: const Size(320, 700),
        textScaler: const TextScaler.linear(1.3),
      );
      await tester.pumpWidget(
        journalTestApp(
          container,
          const Stack(
            children: <Widget>[
              Positioned.fill(child: JournalPage()),
              Positioned.fill(child: OverlayHost()),
            ],
          ),
          locale: locale,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final BuildContext context = tester.element(find.byType(JournalPage));
      final l10n = AppLocalizations.of(context);
      await tester.tap(find.text(l10n.journalSectionAchievements).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byType(AchievementPassportView), findsOneWidget);

      // 打开第一枚贴纸的全屏详情再返回，检查拼贴墙与轮播在窄屏大字号下可布局。
      final Finder firstSticker = find.byType(HoloStickerCard).first;
      await tester.ensureVisible(firstSticker);
      await tester.pump();
      await tester.tap(firstSticker);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(find.byType(PassportStickerDetail), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-100, 0), 1000);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.byKey(const ValueKey<String>('passport-detail-back')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(PassportStickerDetail), findsNothing);
      expect(tester.takeException(), isNull);

      // 逐个切换 4 个状态筛选，列表与空态都不溢出。
      for (final String label in <String>[
        l10n.journalPassportFilterClaimable(1),
        l10n.journalPassportFilterLocked(23),
        l10n.journalPassportFilterClaimed(0),
        l10n.journalPassportFilterAll(24),
      ]) {
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.takeException(), isNull);
      }

      final SemanticsHandle semantics = tester.ensureSemantics();
      expect(
        find.byWidgetPredicate(
          (Widget w) =>
              w is Semantics &&
              w.properties.button == true &&
              w.properties.label?.isNotEmpty == true,
        ),
        findsWidgets,
      );
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('390×844 日记时间流首内容 ≤150dp 且不裁切/不横向溢出', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: _sampleDiarySessions,
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(container: container, home: const JournalPage()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byType(DiaryNotebookView), findsOneWidget);
    final Rect content = tester.getRect(find.byType(DiaryNotebookView));
    expect(content.top, lessThanOrEqualTo(150));
    expect(content.right, lessThanOrEqualTo(390));
    expect(content.left, greaterThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
  });
}

void _expectMinimumButtonHitSizes(WidgetTester tester) {
  for (final Element element in find.byType(AppIconButton).evaluate()) {
    final Size size = tester.getSize(find.byWidget(element.widget));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, greaterThanOrEqualTo(48));
  }
  for (final Element element in find.byType(AppButton).evaluate()) {
    final Size size = tester.getSize(find.byWidget(element.widget));
    expect(size.height, greaterThanOrEqualTo(48));
  }
}
