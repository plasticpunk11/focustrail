import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/services/journal_layout_engine.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_controller.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_state.dart';
import 'package:focustrail_flutter/features/journal/ui/studio/journal_studio_page.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import '../../helpers/sqlite_native.dart';
import 'journal_test_harness.dart';

void main() {
  setUpAll(configureTestSqlite);

  test('同版换风循环 27 变体中的同一模板 3 套主题且可撤销', () async {
    final MemoryJournalStore store = MemoryJournalStore();
    final ProviderContainer container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);

    final JournalStudioController controller = container.read(
      journalStudioControllerProvider.notifier,
    );
    final JournalEditorSnapshot initial = testJournalEditor();
    controller.adoptExternalSnapshot(initial);
    expect(controller.currentState!.styleVariant, 2);

    // 从当前变体 2 起循环：0 → 1 → 2，每次都换纸张/字体主题。
    for (final int expected in <int>[0, 1, 2]) {
      controller.cycleVariant();
      final JournalStudioState state = controller.currentState!;
      final JournalVariantTheme theme = getJournalTemplateVariantTheme(
        initial.templateId,
        expected,
      );
      expect(state.styleVariant, expected);
      expect(state.paperStyle, theme.paperStyle);
      expect(state.fontStyle, theme.fontStyle);
    }

    // 同版换风进入撤销栈，逐步回到原稿。
    controller.undo();
    expect(controller.currentState!.styleVariant, 1);
    controller.undo();
    expect(controller.currentState!.styleVariant, 0);
    controller.undo();
    expect(controller.currentState!.editor, initial);

    // 再次点击当前已选中的模板卡片，同样进入下一个变体。
    controller.selectTemplate(initial.templateId);
    expect(controller.currentState!.styleVariant, 0);
    controller.selectTemplate(initial.templateId);
    expect(controller.currentState!.styleVariant, 1);
    controller.undo();
    expect(controller.currentState!.styleVariant, 0);
  });

  test('随机整理跨流派与内容密度切换，且可撤销', () async {
    final MemoryJournalStore store = MemoryJournalStore();
    final ProviderContainer container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);

    final JournalStudioController controller = container.read(
      journalStudioControllerProvider.notifier,
    );
    final JournalEditorSnapshot initial = testJournalEditor();
    controller.adoptExternalSnapshot(initial);
    final JournalTemplateBlueprint before = getJournalTemplateBlueprint(
      initial.templateId,
    );

    controller.randomRemix();
    final JournalStudioState state = controller.currentState!;
    final JournalTemplateBlueprint after = getJournalTemplateBlueprint(
      state.templateId,
    );
    expect(after.id, isNot(before.id));
    expect(after.genre, isNot(before.genre));
    expect(
      after.photoCount != before.photoCount || after.hasMap != before.hasMap,
      isTrue,
    );
    final JournalVariantTheme theme = getJournalTemplateVariantTheme(
      after.id,
      state.styleVariant,
    );
    expect(state.paperStyle, theme.paperStyle);
    expect(state.fontStyle, theme.fontStyle);
    expect(state.elements, isNotEmpty);

    controller.undo();
    expect(controller.currentState!.editor, initial);
  });

  testWidgets('换版抽屉展示同版换风、随机整理与模板卡', (WidgetTester tester) async {
    final MemoryJournalStore store = MemoryJournalStore();
    final ProviderContainer container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    final JournalStudioController controller = container.read(
      journalStudioControllerProvider.notifier,
    );
    controller.adoptExternalSnapshot(testJournalEditor());
    await setJournalSurface(tester, size: const Size(430, 1000));
    await tester.pumpWidget(
      journalTestApp(container, const JournalStudioPage()),
    );
    await tester.pump();

    await tester.tap(find.text('换版').first);
    await tester.pumpAndSettle();

    expect(find.text('随机整理'), findsOneWidget);
    expect(find.text('同版换风'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('journal-cycle-variant')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('journal-template-route-guide')),
      findsOneWidget,
    );
    expect(find.textContaining('样式'), findsWidgets);

    final int before = controller.currentState!.styleVariant;
    await tester.tap(
      find.byKey(const ValueKey<String>('journal-cycle-variant')),
    );
    await tester.pump();
    expect(controller.currentState!.styleVariant, (before + 1) % 3);

    // 再次点选当前模板卡，同样循环到下一变体。
    final Finder activeCard = find.byKey(
      const ValueKey<String>('journal-template-editorial-spread'),
    );
    await tester.scrollUntilVisible(
      activeCard,
      160,
      scrollable: find.descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(activeCard);
    await tester.pumpAndSettle();
    await tester.tap(activeCard);
    await tester.pump();
    expect(controller.currentState!.styleVariant, (before + 2) % 3);
    expect(controller.currentState!.canUndo, isTrue);

    await tester.pump(const Duration(milliseconds: 200));
    await controller.flushDraft();
  });
  testWidgets('暗色模式换版抽屉可渲染且无溢出', (WidgetTester tester) async {
    final MemoryJournalStore store = MemoryJournalStore();
    final ProviderContainer container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    final JournalStudioController controller = container.read(
      journalStudioControllerProvider.notifier,
    );
    controller.adoptExternalSnapshot(testJournalEditor());
    await setJournalSurface(tester, size: const Size(320, 700));
    await tester.pumpWidget(
      journalTestApp(
        container,
        const JournalStudioPage(),
        brightness: Brightness.dark,
      ),
    );
    await tester.pump();

    await tester.tap(find.text('换版').first);
    await tester.pumpAndSettle();
    expect(find.text('随机整理'), findsOneWidget);
    expect(find.text('同版换风'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 200));
    await controller.flushDraft();
  });
}
