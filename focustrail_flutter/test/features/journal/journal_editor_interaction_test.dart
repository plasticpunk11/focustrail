import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/canvas/journal_canvas.dart';
import 'package:focustrail_flutter/features/journal/ui/studio/journal_canvas_stage.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import 'journal_test_harness.dart';

void main() {
  setUpAll(() {
    // 目录仅在路线切换用例中懒加载。
  });

  testWidgets('缩放舞台中旋转元素按真实区域命中，拖动增量实时跟手且可撤销', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    final JournalStudioController controller = container.read(
      journalStudioControllerProvider.notifier,
    );
    final JournalEditorSnapshot base = testJournalEditor();
    const JournalHeaderElement header = JournalHeaderElement(
      id: 'hit-header',
      x: 34,
      y: 46,
      width: 210,
      rotation: 30,
      zIndex: 4,
      dayNumber: '02',
      title: '旋转标题',
      subtitle: '路线副标题',
      variant: JournalHeaderVariant.editorial,
    );
    controller.adoptExternalSnapshot(
      base.copyWith(elements: <JournalElement>[header]),
    );

    await setJournalSurface(tester);
    await tester.pumpWidget(
      journalTestApp(
        container,
        Consumer(
          builder: (BuildContext context, WidgetRef ref, _) {
            final state = ref.watch(journalStudioControllerProvider);
            if (state == null) return const SizedBox.shrink();
            return JournalCanvasStage(state: state, controller: controller);
          },
        ),
      ),
    );
    await tester.pump();

    final RenderBox canvas = tester.renderObject<RenderBox>(
      find.byType(JournalCanvas),
    );
    Offset toGlobal(Offset logical) => canvas.localToGlobal(logical);

    // 点击旋转后右下方的真实文字区域；旧的固定半高命中框会漏掉它。
    final RenderBox headerBox = tester.renderObject<RenderBox>(
      find.byKey(const ValueKey<String>('journal-element-hit-header')),
    );
    final Offset localInside = Offset(
      headerBox.size.width - 18,
      headerBox.size.height - 12,
    );
    final Offset hit = headerBox.localToGlobal(localInside);
    await tester.tapAt(hit);
    await tester.pump();
    expect(controller.currentState!.selectedId, header.id);

    // 从元素中心开始拖动。连续两个 move 在同一帧 pump 前到达，也不能
    // 因旧 widget.state 而把第二次位移覆盖掉。
    final Offset start = headerBox.localToGlobal(
      headerBox.size.center(Offset.zero),
    );
    final double scale =
        (toGlobal(const Offset(100, 0)) - toGlobal(Offset.zero)).dx / 100;
    final TestGesture gesture = await tester.startGesture(start);
    await gesture.moveBy(const Offset(24, 12));
    await tester.pump();
    final double afterFirst = _element(controller, header.id).x;
    await gesture.moveBy(const Offset(10, 8));
    await gesture.moveBy(const Offset(6, 4));
    await tester.pump();
    final JournalElement moved = _element(controller, header.id);
    expect(moved.x, greaterThan(afterFirst));
    expect(moved.x, closeTo(header.x + 40 / scale, 2.5));
    expect(moved.y, closeTo(header.y + 24 / scale, 2.5));
    await gesture.up();
    await tester.pump();

    controller.undo();
    expect(_element(controller, header.id).x, header.x);
    expect(_element(controller, header.id).y, header.y);
    await tester.pump(const Duration(milliseconds: 200));
    await controller.flushDraft();
    await tester.pump();
  });

  testWidgets('外层横向 PageView 不与元素拖动抢手势', (
    WidgetTester tester,
  ) async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    final controller = container.read(
      journalStudioControllerProvider.notifier,
    );
    final base = testJournalEditor();
    const header = JournalHeaderElement(
      id: 'horizontal-hit',
      x: 34,
      y: 46,
      width: 210,
      rotation: 0,
      zIndex: 4,
      dayNumber: '02',
      title: '横向拖动',
      subtitle: '路线副标题',
      variant: JournalHeaderVariant.editorial,
    );
    controller.adoptExternalSnapshot(
      base.copyWith(elements: <JournalElement>[header]),
    );
    await setJournalSurface(tester);
    final pageController = PageController();
    addTearDown(pageController.dispose);
    await tester.pumpWidget(
      journalTestApp(
        container,
        PageView(
          controller: pageController,
          children: <Widget>[
            Consumer(
              builder: (BuildContext context, WidgetRef ref, _) {
                final state = ref.watch(journalStudioControllerProvider)!;
                return JournalCanvasStage(state: state, controller: controller);
              },
            ),
            const Center(child: Text('第二页')),
          ],
        ),
      ),
    );
    await tester.pump();

    final RenderBox headerBox = tester.renderObject<RenderBox>(
      find.byKey(const ValueKey<String>('journal-element-horizontal-hit')),
    );
    final Offset start = headerBox.localToGlobal(
      headerBox.size.center(Offset.zero),
    );
    final TestGesture gesture = await tester.startGesture(start);
    await gesture.moveBy(const Offset(80, 4));
    await tester.pump();
    await gesture.up();
    await tester.pump();

    expect(pageController.page, 0);
    expect(_element(controller, header.id).x, greaterThan(header.x));
    expect(find.text('第二页'), findsNothing);
    await controller.flushDraft();
    await tester.pump();
  });

  test('30 步历史上限、路线切换与草稿失败恢复可靠', () async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    final controller = container.read(journalStudioControllerProvider.notifier);
    controller.adoptExternalSnapshot(testJournalEditor());
    final JournalEditorSnapshot original = controller.currentState!.editor;

    controller.selectElement(original.elements.first.id);
    for (int i = 0; i < 35; i++) {
      controller.rotateSelected(5);
    }
    for (int i = 0; i < 30; i++) {
      expect(controller.currentState!.canUndo, isTrue);
      controller.undo();
    }
    expect(controller.currentState!.canUndo, isFalse);
    final JournalHeaderElement rotated =
        _element(controller, original.elements.first.id)
            as JournalHeaderElement;
    expect(rotated.rotation, 25);
    expect(
      controller.currentState!.elements,
      hasLength(original.elements.length),
    );
    controller.redo();
    expect(controller.currentState!.canRedo, isTrue);

    final route = journalTestCatalog().routes[1];
    final String? oldPageId = controller.currentState!.editingPageId;
    await controller.changeRoute(route);
    expect(controller.currentState!.trip.id, route.id);
    expect(controller.currentState!.editingPageId, isNull);
    expect(oldPageId, isNull);
    controller.undo();
    expect(controller.currentState!.trip.id, original.trip.id);

    store.failDrafts = true;
    controller.selectPaper(JournalPaperStyle.kraftDots);
    await controller.flushDraft();
    expect(controller.currentState!.error, 'draft-save-failed');
    expect(controller.currentState!.paperStyle, JournalPaperStyle.kraftDots);

    store.failDrafts = false;
    controller.selectPaper(JournalPaperStyle.linenGrid);
    await controller.flushDraft();
    final JournalDraft? draft = await store.getDraft();
    expect(draft, isNotNull);
    expect(draft!.editor.paperStyle, JournalPaperStyle.linenGrid);

    store.failSaves = true;
    expect(await controller.save(), isNull);
    expect(controller.currentState!.error, 'save-failed');
    store.failSaves = false;
    final SavedJournalPage? saved = await controller.save();
    expect(saved, isNotNull);
    expect((await store.getPages()).pages, hasLength(1));
  });
}

JournalElement _element(JournalStudioController controller, String id) =>
    controller.currentState!.elements.firstWhere((e) => e.id == id);
