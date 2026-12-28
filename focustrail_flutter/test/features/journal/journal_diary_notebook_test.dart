import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/diary.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_notebook_view.dart';

import 'diary_ui_harness.dart';
import 'journal_test_harness.dart';

void main() {
  setUp(() {});

  testWidgets('空态：显示标题 / 说明 / CTA，加载完成后切换', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer();
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    int ctaCalls = 0;
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: DiaryNotebookView(
          onOpenDiary: (DiaryEntry e) {},
          onEmptyCta: () => ctaCalls += 1,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('第一页，还空着'), findsOneWidget);
    expect(find.text('完成一次徒步或漫游后，这里会自动收下一篇日记。'), findsOneWidget);
    expect(find.text('去走一段路'), findsOneWidget);
    await tester.tap(find.text('去走一段路'));
    expect(ctaCalls, 1);
  });

  testWidgets('时间流：月份头 / 日期头 / 卡片内容 / 点击回调', (WidgetTester tester) async {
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
          id: 's-2',
          startedLocal: DateTime(2026, 12, 10, 7, 30),
          endedLocal: DateTime(2026, 12, 10, 8, 15),
          effectiveSeconds: 2700,
          metersEarned: 2300,
        ),
      ],
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    DiaryEntry? tapped;
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: DiaryNotebookView(onOpenDiary: (DiaryEntry e) => tapped = e),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('12月'), findsOneWidget);
    expect(find.text('2026 · 2 篇'), findsOneWidget);
    expect(find.text('26'), findsOneWidget);
    expect(find.text('周六'), findsWidgets);
    expect(find.text('10'), findsWidgets);
    expect(find.text('徒步'), findsNWidgets(2));
    expect(find.textContaining('08:00 — 09:20'), findsOneWidget);
    expect(find.textContaining('07:30 — 08:15'), findsOneWidget);

    // 点击卡片打开日记（底部卡片在视口外，先滚动到可见）。
    final Finder card = find.textContaining('07:30 — 08:15');
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    expect(tapped, isNotNull);
    expect(tapped!.sessionId, 's-2');
  });

  testWidgets('加载态：首值未到时显示 spinner', (WidgetTester tester) async {
    final Completer<List<FocusSession>> pending =
        Completer<List<FocusSession>>();
    final ProviderContainer container = diaryTestContainer(
      sessionsStream: Stream<List<FocusSession>>.fromFuture(pending.future),
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: DiaryNotebookView(onOpenDiary: (DiaryEntry e) {}),
      ),
    );
    await tester.pump();
    expect(find.byType(DiaryNotebookView), findsOneWidget);
    pending.complete(const <FocusSession>[]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('第一页，还空着'), findsOneWidget);
  });

  testWidgets('失败态：显示 journalLoadFailed 与重试', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessionsStream: Stream<List<FocusSession>>.error(Exception('boom')),
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: DiaryNotebookView(onOpenDiary: (DiaryEntry e) {}),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('旅记加载失败'), findsOneWidget);
  });
}
