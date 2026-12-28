import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/diary.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_calendar_view.dart';

import 'diary_ui_harness.dart';
import 'journal_test_harness.dart';

void main() {
  testWidgets('空月：回本月按钮出现 / 空月说明 / 切月', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: <FocusSession>[
        diaryHike(
          id: 's-1',
          startedLocal: DateTime(2026, 12, 26, 8, 0),
          endedLocal: DateTime(2026, 12, 26, 9, 20),
          effectiveSeconds: 4800,
        ),
      ],
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: DiaryCalendarView(
          initialYear: 2026,
          initialMonth: 11,
          onOpenDiary: (DiaryEntry e) {},
          onShowAll: () {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('这个月'), findsOneWidget);
    expect(find.text('这个月还没有日记。'), findsOneWidget);
    // 非本月才出现「回本月」。
    expect(find.text('回本月'), findsOneWidget);

    // 点「回本月」回到 2026-12，显示最近一篇 + 全部 N 篇。
    await tester.tap(find.text('回本月'));
    await tester.pump();
    expect(find.text('最近一篇'), findsOneWidget);
    expect(find.text('全部 1 篇'), findsOneWidget);
  });

  testWidgets('单篇日点击直接打开；多篇日选中展开/收起，全部 N 篇回调', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: <FocusSession>[
        diaryHike(
          id: 's-1',
          startedLocal: DateTime(2026, 12, 26, 8, 0),
          endedLocal: DateTime(2026, 12, 26, 9, 20),
          effectiveSeconds: 4800,
        ),
        diaryHike(
          id: 's-2',
          startedLocal: DateTime(2026, 12, 26, 15, 0),
          endedLocal: DateTime(2026, 12, 26, 16, 0),
          effectiveSeconds: 3600,
        ),
        diaryHike(
          id: 's-3',
          startedLocal: DateTime(2026, 12, 10, 7, 30),
          endedLocal: DateTime(2026, 12, 10, 8, 15),
          effectiveSeconds: 2700,
        ),
      ],
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    final List<String> opened = <String>[];
    int showAllCalls = 0;
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: DiaryCalendarView(
          initialYear: 2026,
          initialMonth: 12,
          onOpenDiary: (DiaryEntry e) => opened.add(e.id),
          onShowAll: () => showAllCalls += 1,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('最近一篇'), findsOneWidget);
    expect(find.text('全部 3 篇'), findsOneWidget);

    // 点单篇日 10 号 → 直接打开。
    await tester.tap(find.text('10').first);
    expect(opened, <String>['diary-s-3']);

    // 点 26 号（两篇）→ 选中展开。
    await tester.tap(find.text('26').first);
    await tester.pump();
    expect(find.text('12 月 26 日 · 2 篇'), findsOneWidget);
    expect(find.text('收起'), findsOneWidget);
    expect(find.text('全部 3 篇'), findsNothing);

    // 再点 26 号取消选中。
    await tester.tap(find.text('26').first);
    await tester.pump();
    expect(find.text('最近一篇'), findsOneWidget);

    // 全部 3 篇 → 回调。
    await tester.tap(find.text('全部 3 篇'));
    expect(showAllCalls, 1);

    // 上个月切换：清空选中、显示 11 月空月。
    await tester.tap(
      find.byWidgetPredicate(
        (Widget w) => w is Semantics && w.properties.label == '上个月',
      ),
    );
    await tester.pump();
    expect(find.text('这个月还没有日记。'), findsOneWidget);
  });
}
