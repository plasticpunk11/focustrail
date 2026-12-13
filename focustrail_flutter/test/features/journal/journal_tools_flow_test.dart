import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/studio/journal_studio_page.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import 'journal_test_harness.dart';

void main() {
  testWidgets('混排、照片替换、文本/层级/删除/画笔和撤销均作用于正确元素', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    final controller = container.read(journalStudioControllerProvider.notifier);
    final JournalEditorSnapshot base = testJournalEditor();
    final JournalPhotoElement photo = JournalPhotoElement(
      id: 'photo-tools',
      x: 40,
      y: 120,
      width: 180,
      rotation: 0,
      zIndex: 8,
      src: base.trip.photos.first.src,
      alt: base.trip.photos.first.alt,
      caption: base.trip.photos.first.caption,
      frameStyle: JournalPhotoFrameStyle.polaroid,
      tapeStyle: JournalTapeStyle.yellowDots,
      height: 140,
    );
    final JournalHeaderElement header = base.elements
        .whereType<JournalHeaderElement>()
        .first;
    controller.adoptExternalSnapshot(
      base.copyWith(
        elements: <JournalElement>[header, photo],
        strokes: const <JournalBrushStroke>[],
      ),
    );
    await setJournalSurface(tester, size: const Size(430, 1000));
    await tester.pumpWidget(
      journalTestApp(container, const JournalStudioPage()),
    );
    await tester.pump();

    // 四种混排预设位于「旅途」抽屉，均接入真实生成器。
    expect(find.text('旅途'), findsOneWidget);
    await tester.tap(find.text('旅途'));
    await tester.pumpAndSettle();
    for (final String mix in <String>[
      'mix-1p-3t',
      'mix-2p-map',
      'mix-3p-2t',
      'mix-4p-1t',
    ]) {
      final Finder mixFinder = find.byKey(ValueKey<String>('journal-mix-$mix'));
      await tester.scrollUntilVisible(
        mixFinder,
        120,
        scrollable: find.descendant(
          of: find.byType(ListView).last,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(mixFinder);
      await tester.pump();
      expect(controller.currentState!.elements, isNotEmpty);
    }
    expect(store.getCreativeStats, returnsNormally);

    // 恢复含照片的固定快照，验证路线图库替换。
    controller.adoptExternalSnapshot(
      base.copyWith(
        elements: <JournalElement>[header, photo],
        strokes: const <JournalBrushStroke>[],
      ),
    );
    controller.selectElement(photo.id);
    await tester.pump();
    await tester.tap(find.text('相框').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('journal-replace-photo')),
    );
    await tester.pumpAndSettle();
    expect(find.text('以下为路线资料图片，不是本次实拍'), findsOneWidget);
    await tester.tap(find.text(base.trip.photos.last.caption).last);
    await tester.pumpAndSettle();
    final JournalPhotoElement replaced = controller.currentState!.elements
        .whereType<JournalPhotoElement>()
        .single;
    expect(replaced.src, base.trip.photos.last.src);
    expect(replaced.alt, base.trip.photos.last.alt);
    expect(replaced.frameStyle, JournalPhotoFrameStyle.polaroid);

    // 文本编辑提交后进入同一快照历史。
    controller.selectElement(header.id);
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.pencil));
    await tester.pumpAndSettle();
    final editable = find.byType(EditableText).at(1);
    await tester.enterText(editable, '改后的标题');
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    final JournalHeaderElement editedHeader = controller.currentState!.elements
        .whereType<JournalHeaderElement>()
        .single;
    expect(editedHeader.title, '改后的标题');
    controller.undo();
    expect(
      controller.currentState!.elements
          .whereType<JournalHeaderElement>()
          .single
          .title,
      header.title,
    );
    controller.redo();

    // 旋转、层级、删除和撤销。
    controller.selectElement(header.id);
    final int oldZ = editedHeader.zIndex;
    await tester.tap(find.byIcon(LucideIcons.arrowUp));
    await tester.pump();
    expect(
      controller.currentState!.elements
          .firstWhere((e) => e.id == header.id)
          .zIndex,
      greaterThan(oldZ),
    );
    await tester.tap(find.byIcon(LucideIcons.rotateCw));
    await tester.pump();
    expect(
      controller.currentState!.elements
          .firstWhere((e) => e.id == header.id)
          .rotation,
      5,
    );
    await tester.tap(find.byIcon(LucideIcons.trash2).first);
    await tester.pump();
    expect(
      controller.currentState!.elements.any((e) => e.id == header.id),
      isFalse,
    );
    controller.undo();
    expect(
      controller.currentState!.elements.any((e) => e.id == header.id),
      isTrue,
    );

    // 添加图贴、画笔点/单笔撤销/清空。
    await tester.tap(find.text('图贴'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('爱心').last);
    await tester.pump();
    expect(
      controller.currentState!.elements.whereType<JournalDoodleElement>(),
      hasLength(1),
    );
    await tester.tap(find.text('画笔').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('普通笔'));
    await tester.pump();
    expect(controller.currentState!.brushMode, JournalBrushMode.highlighter);
    final Finder bold = find.text('粗');
    await tester.scrollUntilVisible(
      bold,
      100,
      scrollable: find.descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(bold);
    await tester.pump();
    expect(controller.currentState!.brushWidth, 10);
    controller.addStroke(
      const JournalBrushStroke(
        id: 'stroke-test',
        points: <JournalBrushPoint>[
          JournalBrushPoint(x: 20, y: 20),
          JournalBrushPoint(x: 80, y: 90),
        ],
        color: '#1F2924',
        width: 10,
        mode: JournalBrushMode.highlighter,
      ),
    );
    expect(controller.currentState!.strokes, hasLength(1));
    controller.undoLastStroke();
    expect(controller.currentState!.strokes, isEmpty);
    controller.redo();
    controller.clearStrokes();
    expect(controller.currentState!.strokes, isEmpty);
    await tester.pump(const Duration(milliseconds: 200));
    await controller.flushDraft();
  });
}
