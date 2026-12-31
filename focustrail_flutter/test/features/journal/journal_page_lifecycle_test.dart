import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/overlay_host.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_notebook_view.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_page.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import 'diary_ui_harness.dart';
import 'journal_test_harness.dart';

/// 旅记页生命周期：空态 → 会话完成自动派生 → 打开内页 → 返回分区；
/// 漫游结算请求 → 切日记分区并打开对应漫游日记（D8）。
void main() {
  testWidgets('空态→会话完成自动派生→打开内页→返回分区，索引一致', (WidgetTester tester) async {
    final StreamController<List<FocusSession>> sessions =
        StreamController<List<FocusSession>>.broadcast(onCancel: () {});
    addTearDown(sessions.close);
    final ProviderContainer container = diaryTestContainer(
      sessionsStream: sessions.stream,
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: const Stack(children: <Widget>[JournalPage(), OverlayHost()]),
      ),
    );
    sessions.add(const <FocusSession>[]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('第一页，还空着'), findsOneWidget);
    expect(find.text('日记 0'), findsOneWidget);
    expect(find.text('明信片 0'), findsOneWidget);

    // 完成两次徒步：自动派生两篇日记与两张行程明信片，无需写入手账页。
    sessions.add(<FocusSession>[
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
    ]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(DiaryNotebookView), findsOneWidget);
    expect(find.text('日记 2'), findsOneWidget);
    expect(find.text('明信片 2'), findsOneWidget);
    expect(find.text('2 篇 · 专注 2 小时 5 分'), findsOneWidget);

    // 点击较早一篇卡片进入内页覆盖层。
    final Finder card = find.byKey(
      const ValueKey<String>('diary-card-diary-s-2'),
    );
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      container.read(overlayControllerProvider).top,
      isA<DiaryDetailOverlay>().having(
        (DiaryDetailOverlay o) => o.diaryId,
        'diaryId',
        'diary-s-2',
      ),
    );
    expect(find.text('第 2 篇 / 共 2 篇'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);

    // 返回后栈清空，分区与时间流模式保留。
    await tester.tap(find.byKey(const ValueKey<String>('diary-topbar-back')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
    expect(find.byType(DiaryNotebookView), findsOneWidget);
    expect(find.text('日记 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('漫游结算请求消费后切到日记分区并打开对应漫游日记', (WidgetTester tester) async {
    final RoamSession roam = diaryRoam(
      id: 'roam-lifecycle',
      startedLocal: DateTime(2026, 12, 20, 9, 0),
      endedLocal: DateTime(2026, 12, 20, 9, 40),
      effectiveSeconds: 2400,
      durationMinutes: 40,
      distanceM: 2600,
    );
    final ProviderContainer container = diaryTestContainer(
      roamSessions: <RoamSession>[roam],
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(
      diaryTestShell(
        container: container,
        home: const Stack(children: <Widget>[JournalPage(), OverlayHost()]),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('日记 1'), findsOneWidget);

    // 从成就分区触发结算联动：自动切回日记并打开漫游日记详情。
    await tester.tap(
      find.byKey(const ValueKey<String>('journal-section-achievements')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    container.read(roamJournalRequestProvider.notifier).state = roam;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(roamJournalRequestProvider), isNull);
    expect(find.byType(DiaryNotebookView), findsOneWidget);
    expect(
      container.read(overlayControllerProvider).top,
      isA<DiaryDetailOverlay>().having(
        (DiaryDetailOverlay o) => o.diaryId,
        'diaryId',
        'diary-roam-lifecycle',
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
