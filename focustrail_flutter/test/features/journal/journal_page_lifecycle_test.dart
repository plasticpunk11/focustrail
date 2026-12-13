import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/flipbook/master_flipbook_view.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_page.dart';
import 'package:focustrail_flutter/features/journal/ui/studio/journal_studio_page.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import 'journal_test_harness.dart';

void main() {
  testWidgets('空态→编辑保存→重开更新→翻页→删除末页，索引与提示一致', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('还没有已保存的手账页'), findsOneWidget);

    // 直接恢复固定快照，走真实创作台保存按钮与路由返回。
    final controller = container.read(journalStudioControllerProvider.notifier);
    controller.adoptExternalSnapshot(testJournalEditor());
    unawaited(JournalStudioPage.open(tester.element(find.byType(JournalPage))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MasterFlipbookView), findsOneWidget);
    expect((await store.getPages()).pages, hasLength(1));
    expect(find.text('已收录至总手账本'), findsOneWidget);

    // 提示层不拦截底部操作；若有透明遮挡，这里会点到 Overlay 而失败。
    // 同时覆盖编辑已有页并更新，不产生副本。
    await tester.tap(find.text('编辑此页'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(JournalStudioPage), findsOneWidget);
    controller.selectPaper(JournalPaperStyle.linenGrid);
    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    final pages = (await store.getPages()).pages;
    expect(pages, hasLength(1));
    expect(pages.single.paperStyle, JournalPaperStyle.linenGrid);

    // 增加第二页，验证页码、下一页/上一页与删除当前页。
    final second = await store.savePage(testJournalEditor(title: '第二页'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.trash2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('删除当前页').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect((await store.getPages()).pages, hasLength(1));
    expect(find.text('1 / 1'), findsOneWidget);
    expect((await store.getPages()).pages.single.id, isNot(second.id));

    // 删除最后一页后回到空态。
    await tester.tap(find.byIcon(LucideIcons.trash2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('删除当前页').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('还没有已保存的手账页'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('保存进行中的继续编辑不会被旧快照覆盖，保存后仍保留为未保存改动', () async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    final controller = container.read(journalStudioControllerProvider.notifier);
    controller.adoptExternalSnapshot(testJournalEditor());
    await controller.flushDraft();

    final gate = Completer<void>();
    store.saveGate = gate;
    final Future<SavedJournalPage?> saving = controller.save();
    await Future<void>.delayed(Duration.zero);
    expect(controller.currentState!.isSaving, isTrue);

    const newX = 123.0;
    final selected = controller.currentState!.elements.first;
    controller.moveElement(selected.id, newX, selected.y);
    gate.complete();
    final saved = await saving;
    expect(saved, isNotNull);
    final moved = controller.currentState!.elements.firstWhere(
      (e) => e.id == selected.id,
    );
    expect(moved.x, newX);
    expect(controller.currentState!.isDirty, isTrue);
    expect(controller.currentState!.isSaving, isFalse);
    expect(controller.currentState!.editingPageId, saved!.id);

    await controller.flushDraft();
    final draft = (await store.getDraft())!;
    expect(
      draft.editor.elements.firstWhere((e) => e.id == selected.id).x,
      newX,
    );
    expect(draft.isDirty, isTrue);

    store.saveGate = null;
    final reSaved = await controller.save();
    expect(reSaved!.id, saved.id);
    expect(reSaved.elements.firstWhere((e) => e.id == selected.id).x, newX);
    expect(controller.currentState!.isDirty, isFalse);
    expect(await store.getDraft(), isNull);
  });

  test('草稿写入期间保存成功，不会在清除草稿后回写旧草稿', () async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    final controller = container.read(journalStudioControllerProvider.notifier);
    controller.adoptExternalSnapshot(testJournalEditor());

    // 第一次手动 flush 进入内存仓库前即被拦截；随后 save 必须等待它结束，
    // 不能先 clearDraft 再让旧写入完成。
    final draftGate = Completer<void>();
    final entered = Completer<void>();
    store.draftGate = draftGate;
    store.draftEntered = entered;
    final drafting = controller.flushDraft();
    await entered.future;
    final saving = controller.save();
    await Future<void>.delayed(Duration.zero);
    draftGate.complete();
    await drafting;
    await saving;
    expect(await store.getDraft(), isNull);

    // 保存完成后若没有新编辑，延迟计时器不得再创建草稿。
    await Future<void>.delayed(const Duration(milliseconds: 250));
    expect(await store.getDraft(), isNull);
  });

  test('草稿包含编辑页 ID，重建 controller 后可恢复；保存失败可见', () async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    final SavedJournalPage page = await store.savePage(testJournalEditor());
    final controller = container.read(journalStudioControllerProvider.notifier);
    controller.restorePage(page);
    controller.selectFont(JournalFontStyle.literary);
    await testerAsyncPump();
    await controller.flushDraft();
    final JournalDraft draft = (await store.getDraft())!;
    expect(draft.editingPageId, page.id);
    expect(draft.editor.fontStyle, JournalFontStyle.literary);

    final restored = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(restored.dispose);
    final restoredController = restored.read(
      journalStudioControllerProvider.notifier,
    );
    restoredController.restoreDraft(draft);
    expect(restoredController.currentState!.editingPageId, page.id);
    expect(restoredController.currentState!.editor, draft.editor);

    store.failSaves = true;
    expect(await restoredController.save(), isNull);
    expect(restoredController.currentState!.error, 'save-failed');
    store.failSaves = false;
    final saved = await restoredController.save();
    expect(saved!.id, page.id);
    expect((await store.getPages()).pages, hasLength(1));
    expect(await store.getDraft(), isNull);
  });
}

Future<void> testerAsyncPump() => Future<void>.delayed(Duration.zero);
