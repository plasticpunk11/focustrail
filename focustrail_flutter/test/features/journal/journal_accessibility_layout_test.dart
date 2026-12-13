import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/widgets/app_button.dart';
import 'package:focustrail_flutter/core/widgets/app_icon_button.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/canvas/journal_canvas.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_page.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/achievement_passport_view.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/holo_sticker_card.dart';
import 'package:focustrail_flutter/features/journal/ui/studio/journal_studio_page.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import 'journal_test_harness.dart';

void main() {
  for (final Locale locale in <Locale>[
    const Locale('zh'),
    const Locale('en'),
    const Locale('ja'),
    const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ]) {
    testWidgets('${locale.toLanguageTag()} 大字号 Hub/创作台无溢出且图标有语义', (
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
      final oldOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        FlutterError.dumpErrorToConsole(details);
        oldOnError?.call(details);
      };
      addTearDown(() => FlutterError.onError = oldOnError);
      await tester.pumpWidget(
        journalTestApp(container, const JournalPage(), locale: locale),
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

      final controller = container.read(
        journalStudioControllerProvider.notifier,
      );
      controller.restorePage((await store.getPages()).pages.single);
      await tester.pumpWidget(
        journalTestApp(container, const JournalStudioPage(), locale: locale),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);

      expect(find.byType(JournalStudioPage), findsOneWidget);
      _expectMinimumButtonHitSizes(tester);

      // 逐个打开横向工具抽屉，验证 1.3 字号下抽屉本身无溢出；具体功能由
      // tools_flow 用例覆盖，这里只检查布局与触控区域。
      for (final IconData icon in <IconData>[
        LucideIcons.map,
        LucideIcons.layoutTemplate,
        LucideIcons.imagePlus,
        LucideIcons.frame,
        LucideIcons.brush,
        LucideIcons.palette,
      ]) {
        await tester.tap(find.byIcon(icon));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));
        expect(tester.takeException(), isNull);
        _expectMinimumButtonHitSizes(tester);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('390×844 深色护照与减少动态效果可渲染', (WidgetTester tester) async {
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
    _expectMinimumButtonHitSizes(tester);
  });

  testWidgets('390×844 翻页书完整显示固定画布，不裁切右侧或底部', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    await store.savePage(testJournalEditor());
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final RenderBox box = tester.renderObject<RenderBox>(
      find.byType(JournalCanvas),
    );
    expect(box.size, const Size(kJournalCanvasWidth, kJournalCanvasHeight));
    final Rect rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    expect(rect.width, closeTo(327, 1));
    expect(rect.height, closeTo(545, 1));
    expect(rect.right, lessThanOrEqualTo(390));
    expect(rect.bottom, lessThanOrEqualTo(844));
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.top, greaterThanOrEqualTo(0));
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
