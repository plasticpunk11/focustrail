import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/studio/journal_studio_page.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import '../../helpers/sqlite_native.dart';
import 'journal_test_harness.dart';

void main() {
  setUpAll(configureTestSqlite);

  testWidgets('编辑页保存后更新已有记录，草稿可恢复且撤销重做有效', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);

    final SavedJournalPage page = await store.savePage(testJournalEditor());
    final JournalStudioController controller = container.read(
      journalStudioControllerProvider.notifier,
    );
    controller.restorePage(page, seed: 7);

    final JournalEditorSnapshot original = controller.currentState!.editor;
    controller.selectTemplate(JournalTemplateId.filmDarkroom);
    expect(controller.currentState!.templateId, JournalTemplateId.filmDarkroom);
    controller.undo();
    expect(controller.currentState!.editor, original);
    controller.redo();
    expect(controller.currentState!.templateId, JournalTemplateId.filmDarkroom);

    final SavedJournalPage? saved = await controller.save();
    expect(saved, isNotNull);
    expect(saved!.id, page.id);
    expect((await store.getPages()).pages, hasLength(1));
    expect(await store.getDraft(), isNull);

    final JournalPaperStyle nextPaper =
        controller.currentState!.paperStyle == JournalPaperStyle.darkFilm
        ? JournalPaperStyle.linenGrid
        : JournalPaperStyle.darkFilm;
    controller.selectPaper(nextPaper);
    await controller.flushDraft();
    final JournalDraft? restored = await store.getDraft();
    expect(restored, isNotNull);
    expect(restored!.editor.paperStyle, nextPaper);
    expect(restored.editor.trip, original.trip);
  });

  testWidgets('创作台可渲染，无运行时布局异常', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    container
        .read(journalStudioControllerProvider.notifier)
        .adoptExternalSnapshot(testJournalEditor());

    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      journalTestApp(container, const JournalStudioPage()),
    );
    await tester.pump();

    expect(find.byType(JournalStudioPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
