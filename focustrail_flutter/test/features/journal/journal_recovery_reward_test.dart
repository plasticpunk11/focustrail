import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/repositories/journal_repository.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_page.dart';
import 'package:focustrail_flutter/features/journal/ui/studio/journal_studio_page.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import '../../helpers/sqlite_native.dart';
import 'journal_test_harness.dart';

void main() {
  setUpAll(configureTestSqlite);

  testWidgets('离开未保存页可继续编辑或放弃，放弃后返回 Hub', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await tester.pump();
    final controller = container.read(journalStudioControllerProvider.notifier);
    controller.adoptExternalSnapshot(testJournalEditor());
    unawaited(JournalStudioPage.open(tester.element(find.byType(JournalPage))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    controller.selectPaper(
      controller.currentState!.paperStyle == JournalPaperStyle.kraftDots
          ? JournalPaperStyle.linenGrid
          : JournalPaperStyle.kraftDots,
    );
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('放弃未保存的修改？'), findsOneWidget);
    await tester.tap(find.text('继续编辑'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(JournalStudioPage), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('放弃修改'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(JournalPage), findsOneWidget);
    expect(find.byType(JournalStudioPage), findsNothing);
    expect(await store.getDraft(), isNotNull);
  });

  testWidgets('护照领取图贴→去使用→添加→保存，奖励完整闭环', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    await store.savePage(testJournalEditor());
    await store.claimAchievement('ach-first-journal');
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester, size: const Size(430, 900));
    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('成就').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final no22 = find.text('NO.22');
    for (int i = 0; i < 12 && no22.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -420));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
    }
    expect(no22, findsOneWidget);
    final goUse = find.text('去使用');
    expect(goUse, findsOneWidget);
    await tester.tap(goUse);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('选择旅途'), findsOneWidget);
    await tester.tap(find.byType(ListView).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(JournalStudioPage), findsOneWidget);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      container.read(journalStudioControllerProvider)!.rewardTarget,
      isNull,
    );
    expect(
      container
          .read(journalStudioControllerProvider)!
          .elements
          .whereType<JournalDoodleElement>()
          .where((e) => e.kind == JournalDoodleKind.waxSeal),
      hasLength(1),
      reason: 'build 兜底与 ref.listen 不得重复消费同一次奖励',
    );

    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final pages = await store.getPages();
    expect(pages.pages, hasLength(2));
    expect(
      pages.pages.any(
        (p) => p.elements.whereType<JournalDoodleElement>().any(
          (e) => e.kind == JournalDoodleKind.waxSeal,
        ),
      ),
      isTrue,
    );
  });

  test('真实 drift 坏页批次包含 ID，Hub 可据此显示提示', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = JournalRepository(db);
    await repository.savePage(testJournalEditor());
    await db
        .into(db.journalPages)
        .insert(
          JournalPagesCompanion.insert(
            id: 'broken-ui',
            tripId: 'broken',
            tripTitle: '坏页',
            location: '',
            dateLabel: '',
            templateId: 'route-guide',
            paperStyle: 'cream-dots',
            fontStyle: 'literary',
            elementsJson: '{bad',
            strokesJson: '[]',
            savedAtMs: 1,
            updatedAtMs: 2,
          ),
        );
    final batch = await repository.getPages();
    expect(batch.pages, hasLength(1));
    expect(batch.corruptedPageIds, <String>['broken-ui']);
  });
}
