import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_calendar_view.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_notebook_view.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_page.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/achievement_passport_view.dart';
import 'package:focustrail_flutter/features/journal/ui/postcards/postcard_gallery_view.dart';

import '../../helpers/journal_memory_store.dart';
import 'diary_ui_harness.dart';
import 'journal_test_harness.dart';

double _dxOf(WidgetTester tester, Finder finder) {
  // 取最外层分区切换的 Transform（日记分区内部还有二级模式切换的 Transform）。
  final Transform transform = tester.widget<Transform>(
    find.ancestor(of: finder, matching: find.byType(Transform)).last,
  );
  return transform.transform.storage[12];
}

List<FocusSession> get _oneHike => <FocusSession>[
  diaryHike(
    id: 's-1',
    startedLocal: DateTime(2026, 12, 26, 8, 0),
    endedLocal: DateTime(2026, 12, 26, 9, 20),
    effectiveSeconds: 4800,
    metersEarned: 4100,
  ),
];

void main() {
  testWidgets('三分区：日记 / 成就 / 明信片 切换与计数徽标；日记二级时间流/日历', (
    WidgetTester tester,
  ) async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store, sessions: _oneHike),
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    // 标题 + 三段计数（1 篇日记 / 1 张明信片）+ 默认时间流。
    expect(find.text('旅记'), findsOneWidget);
    expect(find.text('日记 1'), findsOneWidget);
    expect(find.text('明信片 1'), findsOneWidget);
    expect(find.byType(DiaryNotebookView), findsOneWidget);
    expect(find.byType(DiaryCalendarView), findsNothing);

    // 二级模式切到日历，再切回时间流。
    await tester.tap(
      find.byKey(const ValueKey<String>('journal-mode-calendar')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(DiaryCalendarView), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('journal-mode-timeline')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(DiaryNotebookView), findsOneWidget);

    // 切成就：成就页出现，日记模式开关消失。
    await tester.tap(
      find.byKey(const ValueKey<String>('journal-section-achievements')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(AchievementPassportView), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('journal-mode-timeline')),
      findsNothing,
    );

    // 切明信片：画廊出现，选中态在明信片分段。
    await tester.tap(
      find.byKey(const ValueKey<String>('journal-section-postcards')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(PostcardGalleryView), findsOneWidget);

    // 回到日记：保留分区方向与模式状态（此处默认时间流）。
    await tester.tap(
      find.byKey(const ValueKey<String>('journal-section-diary')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(DiaryNotebookView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('分区切换：旧内容 100ms 退出、新内容 160ms 到位，位移相反', (
    WidgetTester tester,
  ) async {
    final store = MemoryJournalStore();
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store, sessions: _oneHike),
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(DiaryNotebookView), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('journal-section-achievements')),
    );
    await tester.pump();
    expect(find.byType(DiaryNotebookView), findsOneWidget);
    expect(find.byType(AchievementPassportView), findsOneWidget);
    expect(
      _dxOf(tester, find.byType(AchievementPassportView)),
      closeTo(12, 0.01),
    );

    await tester.pump(const Duration(milliseconds: 50));
    final double newDx = _dxOf(tester, find.byType(AchievementPassportView));
    final double oldDx = _dxOf(tester, find.byType(DiaryNotebookView));
    expect(newDx, inExclusiveRange(0, 12));
    expect(oldDx, inExclusiveRange(-4, 0));

    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
    expect(find.byType(DiaryNotebookView), findsNothing);
    expect(find.byType(AchievementPassportView), findsOneWidget);

    // 成就页含可领取贴纸的呼吸循环动画，不能 pumpAndSettle；
    // 等分段动效（160ms）结束后再断言位移归零。
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      _dxOf(tester, find.byType(AchievementPassportView)),
      closeTo(0, 0.01),
    );
    expect(tester.takeException(), isNull);
  });
}
