import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/diary.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_log_card.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_notebook_view.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_waypoint_rail.dart';

import 'diary_ui_harness.dart';
import 'journal_test_harness.dart';

List<FocusSession> get _twoDecembers => <FocusSession>[
  diaryHike(
    id: 's-1',
    startedLocal: DateTime(2026, 12, 26, 8, 0),
    endedLocal: DateTime(2026, 12, 26, 9, 20),
    effectiveSeconds: 4800,
    metersEarned: 4100,
  ),
  diaryHike(
    id: 's-2',
    startedLocal: DateTime(2026, 12, 10, 7, 30),
    endedLocal: DateTime(2026, 12, 10, 8, 15),
    effectiveSeconds: 2700,
    metersEarned: 2300,
  ),
];

Future<void> _pumpNotebook(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(
    diaryTestShell(
      container: container,
      home: DiaryNotebookView(
        onOpenDiary: (DiaryEntry e) {},
        today: DateTime(2026, 12, 31),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _openCalendar(WidgetTester tester) async {
  await tester.tap(
    find.byKey(const ValueKey<String>('journal-diary-calendar-button')),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('月历弹窗：标题 / 说明 / 月汇总 / 切月跨年 / 今天 / 关闭', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: _twoDecembers,
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await _pumpNotebook(tester, container);
    await _openCalendar(tester);

    expect(
      find.byKey(const ValueKey<String>('diary-calendar-sheet')),
      findsOneWidget,
    );
    expect(find.text('选择日期'), findsOneWidget);
    expect(find.text('日期下的竖条是当天专注时长；选中后列表会滚动到当天'), findsOneWidget);
    expect(find.text('2026年12月'), findsNWidgets(2));
    expect(find.text('2 篇'), findsOneWidget);
    expect(find.text('专注 2 小时 5 分'), findsOneWidget);
    expect(find.text('6.40 km'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('diary-calendar-day-2026-12-26')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('diary-calendar-day-2026-12-31')),
      findsOneWidget,
    );

    // 上个月：空月汇总。
    await tester.tap(find.byKey(const ValueKey<String>('diary-calendar-prev')));
    await tester.pump();
    expect(find.text('2026年11月'), findsNWidgets(2));
    expect(find.text('0 篇'), findsOneWidget);
    expect(find.text('专注 0 分钟'), findsOneWidget);
    expect(find.text('0 m'), findsOneWidget);

    // 下个月 ×2 → 跨年到 2027 年 1 月。
    await tester.tap(find.byKey(const ValueKey<String>('diary-calendar-next')));
    await tester.pump();
    expect(find.text('2026年12月'), findsNWidgets(2));
    await tester.tap(find.byKey(const ValueKey<String>('diary-calendar-next')));
    await tester.pump();
    expect(find.text('2027年1月'), findsNWidgets(2));

    // 今天 → 回到 2026 年 12 月。
    await tester.tap(
      find.byKey(const ValueKey<String>('diary-calendar-today')),
    );
    await tester.pump();
    expect(find.text('2026年12月'), findsNWidgets(2));

    await tester.tap(
      find.byKey(const ValueKey<String>('diary-calendar-close')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.byKey(const ValueKey<String>('diary-calendar-sheet')),
      findsNothing,
    );
  });

  testWidgets('选中有日记日期：关闭弹窗、滚动定位并短暂高亮', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: _twoDecembers,
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await _pumpNotebook(tester, container);
    await _openCalendar(tester);

    await tester.tap(
      find.byKey(const ValueKey<String>('diary-calendar-day-2026-12-10')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.byKey(const ValueKey<String>('diary-calendar-sheet')),
      findsNothing,
    );
    DiaryLogCard card(String id) => tester.widget<DiaryLogCard>(
      find.byKey(ValueKey<String>('diary-card-$id')),
    );
    expect(card('diary-s-2').highlighted, isTrue);
    expect(card('diary-s-1').highlighted, isFalse);

    await tester.pump(const Duration(milliseconds: 1700));
    expect(card('diary-s-2').highlighted, isFalse);
  });

  testWidgets('选中无日记日期：显示可关闭提示条，查看全部清除并回到顶部', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: _twoDecembers,
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await _pumpNotebook(tester, container);
    await _openCalendar(tester);

    await tester.tap(
      find.byKey(const ValueKey<String>('diary-calendar-day-2026-12-15')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(
      find.byKey(const ValueKey<String>('diary-date-notice')),
      findsOneWidget,
    );
    expect(find.text('12 月 15 日没有日记'), findsOneWidget);
    expect(find.text('查看全部'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('diary-date-notice-clear')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byKey(const ValueKey<String>('diary-date-notice')),
      findsNothing,
    );
    expect(find.text('12 月 15 日没有日记'), findsNothing);
  });

  testWidgets('路标尺：无日记月份轻提示；滚到底联动到旧年份', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: <FocusSession>[
        diaryHike(
          id: 's-1',
          startedLocal: DateTime(2026, 12, 26, 8, 0),
          endedLocal: DateTime(2026, 12, 26, 9, 20),
          effectiveSeconds: 4800,
          metersEarned: 4100,
        ),
        diaryHike(
          id: 's-old',
          startedLocal: DateTime(2025, 12, 31, 8, 0),
          endedLocal: DateTime(2025, 12, 31, 9, 20),
          effectiveSeconds: 4800,
          metersEarned: 4100,
        ),
      ],
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester, size: const Size(390, 500));
    await _pumpNotebook(tester, container);

    DiaryWaypointRail rail() =>
        tester.widget<DiaryWaypointRail>(find.byType(DiaryWaypointRail));
    expect(rail().year, 2026);

    // 2026 年 11 月没有日记：轻提示。
    await tester.tap(find.byKey(const ValueKey<String>('diary-rail-month-11')));
    await tester.pump();
    expect(find.text('2026 年 11 月还没有日记'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1900));

    // 点有日记的月份不报错并滚动。
    await tester.tap(find.byKey(const ValueKey<String>('diary-rail-month-12')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // 滚到底：路标尺切到 2025 年。
    await tester.drag(
      find.byKey(const PageStorageKey<String>('journal-diary-timeline')),
      const Offset(0, -800),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(rail().year, 2025);
    expect(find.text('2025'), findsOneWidget);

    // 滚回顶部：路标尺回到 2026 年。
    await tester.drag(
      find.byKey(const PageStorageKey<String>('journal-diary-timeline')),
      const Offset(0, 800),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(rail().year, 2026);
  });
}
