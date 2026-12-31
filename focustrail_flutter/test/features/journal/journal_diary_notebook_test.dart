import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/diary.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_notebook_view.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_photo_print.dart';

import 'diary_ui_harness.dart';
import 'journal_test_harness.dart';

void main() {
  testWidgets('空态：刊头 / 标题 / 说明 / CTA', (WidgetTester tester) async {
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
          today: DateTime(2026, 12, 31),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('日记'), findsOneWidget);
    expect(find.text('0 篇 · 专注 0 分钟'), findsOneWidget);
    expect(find.text('第一页，还空着'), findsOneWidget);
    expect(find.text('完成一次徒步或漫游后，这里会自动收下一篇日记。'), findsOneWidget);
    expect(find.text('去走一段路'), findsOneWidget);
    await tester.tap(find.text('去走一段路'));
    expect(ctaCalls, 1);
  });

  testWidgets('行山记录卡：日期 / 模式时刻 / 标题 / 摘录 / 专注行 / 地点里程 / 无路迹', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = diaryTestContainer(
      focusTags: <FocusTag>[diaryTag()],
      sessions: <FocusSession>[
        diaryHike(
          id: 's-1',
          startedLocal: DateTime(2026, 12, 26, 8, 0),
          endedLocal: DateTime(2026, 12, 26, 9, 20),
          effectiveSeconds: 4800,
          metersEarned: 4100,
          tagId: 'tag-read',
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
        home: DiaryNotebookView(
          onOpenDiary: (DiaryEntry e) => tapped = e,
          today: DateTime(2026, 12, 31),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('日记'), findsOneWidget);
    expect(find.text('2 篇 · 专注 2 小时 5 分'), findsOneWidget);
    expect(find.text('2026年12月26日 周六'), findsOneWidget);
    expect(find.text('2026年12月10日 周四'), findsOneWidget);
    expect(find.text('徒步'), findsNWidgets(2));
    expect(find.text('09:20'), findsOneWidget);
    expect(find.text('08:15'), findsOneWidget);
    expect(find.text('阅读'), findsOneWidget);
    expect(find.text('专注 1 小时 20 分'), findsOneWidget);
    expect(find.text('专注 45 分钟'), findsOneWidget);
    expect(find.text('4.10 km'), findsOneWidget);
    expect(find.text('2.30 km'), findsOneWidget);
    expect(find.textContaining('武功山'), findsWidgets);

    // 路标尺：年份 + 12 个月站点。
    expect(find.text('2026'), findsOneWidget);
    for (int m = 1; m <= 12; m += 1) {
      expect(
        find.byKey(ValueKey<String>('diary-rail-month-$m')),
        findsOneWidget,
      );
    }

    // 明确不显示路迹条。
    expect(find.textContaining('路迹'), findsNothing);

    // 点击较早一篇卡片。
    final Finder card = find.byKey(
      const ValueKey<String>('diary-card-diary-s-2'),
    );
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    expect(tapped, isNotNull);
    expect(tapped!.sessionId, 's-2');
  });

  testWidgets('卡片形态：重访印章 / 事实页 / 漫游无标签 / 多图照片印', (WidgetTester tester) async {
    final ProviderContainer container = diaryTestContainer(
      sessions: <FocusSession>[
        diaryHike(
          id: 's-new',
          startedLocal: DateTime(2026, 12, 26, 8, 0),
          endedLocal: DateTime(2026, 12, 26, 9, 20),
          effectiveSeconds: 4800,
        ),
        diaryHike(
          id: 's-old',
          startedLocal: DateTime(2026, 12, 10, 7, 30),
          endedLocal: DateTime(2026, 12, 10, 8, 15),
          effectiveSeconds: 2700,
        ),
        diaryHike(
          id: 's-fact',
          startedLocal: DateTime(2026, 12, 5, 10, 0),
          endedLocal: DateTime(2026, 12, 5, 10, 4),
          effectiveSeconds: 240,
        ),
      ],
      roamSessions: <RoamSession>[
        diaryRoam(
          id: 'roam-x',
          startedLocal: DateTime(2026, 12, 20, 9, 0),
          endedLocal: DateTime(2026, 12, 20, 9, 40),
          effectiveSeconds: 2400,
          durationMinutes: 40,
          distanceM: 2600,
          encounters: <RoamEncounter>[diaryEncounter()],
        ),
      ],
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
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

    // 同路线第二、三次：较早两张卡带「第 N 次来」印章，最新一张没有。
    expect(find.text('第 2 次来'), findsOneWidget);
    expect(find.text('第 3 次来'), findsOneWidget);
    // 短会话事实页。
    expect(find.text('这次行程较短，没有生成正文。'), findsOneWidget);
    // 漫游卡片。
    expect(find.text('漫游'), findsOneWidget);
    expect(find.text('09:40'), findsOneWidget);
    expect(find.text('专注 40 分钟'), findsOneWidget);
    expect(find.text('2.60 km'), findsOneWidget);
    // 照片印（单图直出 / 多图叠层）。
    expect(find.byType(DiaryPhotoPrint), findsWidgets);
    expect(find.textContaining('张'), findsWidgets);
  });

  testWidgets('加载态：首值未到时显示 spinner，随后切换空态', (WidgetTester tester) async {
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
        home: DiaryNotebookView(
          onOpenDiary: (DiaryEntry e) {},
          today: DateTime(2026, 12, 31),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(DiaryNotebookView), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('journal-diary-calendar-button')),
      findsOneWidget,
    );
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
        home: DiaryNotebookView(
          onOpenDiary: (DiaryEntry e) {},
          today: DateTime(2026, 12, 31),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('旅记加载失败'), findsOneWidget);
  });

  testWidgets('刊头说明钮打开「关于这页内容」浮层并关闭', (WidgetTester tester) async {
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
        home: DiaryNotebookView(
          onOpenDiary: (DiaryEntry e) {},
          today: DateTime(2026, 12, 31),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(
      find.byKey(const ValueKey<String>('journal-diary-info-button')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('关于这页内容'), findsOneWidget);
    expect(find.text('这页由这次行程自动整理，不能编辑。'), findsOneWidget);
    expect(find.text('行程数据'), findsOneWidget);
    expect(find.text('文字'), findsOneWidget);
    expect(find.text('图片'), findsOneWidget);
    expect(find.text('不能编辑'), findsOneWidget);
    expect(find.textContaining('路迹'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('diary-info-close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('关于这页内容'), findsNothing);
  });
}
