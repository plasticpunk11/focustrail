import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/diary.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/features/journal/controller/diary_providers.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_mock_controller.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('旅记页开发者浮层可一键填充模拟数据并一键清除恢复真实数据', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      journalDevTools: true,
    );
    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-journal')));
    await tester.pumpAndSettle();

    final List<FocusSession> realSessions =
        harness.container.read(sessionsProvider).valueOrNull ??
        const <FocusSession>[];
    final DiaryBook realBook = harness.container.read(diaryBookProvider);
    expect(
      harness.container.read(diaryBookProvider).entries.length,
      realBook.entries.length,
    );

    expect(
      find.byKey(const ValueKey<String>('journal-dev-mock-bar')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('journal-dev-mock-fill')),
      findsOneWidget,
    );
    expect(harness.container.read(journalMockEnabledProvider), isFalse);

    await tester.tap(
      find.byKey(const ValueKey<String>('journal-dev-mock-fill')),
    );
    await tester.pumpAndSettle();

    expect(harness.container.read(journalMockEnabledProvider), isTrue);
    expect(
      find.byKey(const ValueKey<String>('journal-dev-mock-clear')),
      findsOneWidget,
    );
    expect(find.textContaining('已填充'), findsOneWidget);

    final List<FocusSession> mockSessions = harness.container.read(
      journalMockSessionsProvider,
    );
    expect(mockSessions.length, greaterThan(realSessions.length));
    // 与足迹页模拟数据同源：同一套会话生成器。
    expect(
      harness.container.read(journalMockSessionsProvider).length,
      mockSessions.length,
    );
    // 只切换旅记页的读流，真实会话集合不受影响。
    expect(
      harness.container.read(sessionsProvider).valueOrNull?.length,
      realSessions.length,
    );
    final DiaryBook mockBook = harness.container.read(diaryBookProvider);
    expect(mockBook.entries.length, mockSessions.length);
    expect(mockBook.postcards.length, mockSessions.length);
    expect(find.text('日记 ${mockSessions.length}'), findsOneWidget);

    // 一键清除：无确认弹窗，直接关闭覆盖层并恢复真实数据。
    await tester.tap(
      find.byKey(const ValueKey<String>('journal-dev-mock-clear')),
    );
    await tester.pumpAndSettle();

    expect(harness.container.read(journalMockEnabledProvider), isFalse);
    expect(harness.container.read(journalMockSessionsProvider), isEmpty);
    expect(
      find.byKey(const ValueKey<String>('journal-dev-mock-fill')),
      findsOneWidget,
    );
    expect(find.textContaining('已填充'), findsNothing);
    expect(
      harness.container.read(diaryBookProvider).entries.length,
      realBook.entries.length,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('非 debug 开发工具开关下不显示模拟数据入口', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-journal')));
    await tester.pumpAndSettle();

    expect(harness.container.read(journalDevToolsEnabledProvider), isFalse);
    expect(
      find.byKey(const ValueKey<String>('journal-dev-mock-bar')),
      findsNothing,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('开发者浮层在 2.0× 字号下填充/清除均无布局溢出', (WidgetTester tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpSeededApp(
      tester,
      size: const Size(390, 844),
      locale: AppLocalePref.zh,
      journalDevTools: true,
    );
    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-journal')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    final Finder fill = find.byKey(
      const ValueKey<String>('journal-dev-mock-fill'),
    );
    await tester.ensureVisible(fill);
    await tester.pump();
    await tester.tap(fill);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    final Finder clear = find.byKey(
      const ValueKey<String>('journal-dev-mock-clear'),
    );
    await tester.ensureVisible(clear);
    await tester.pump();
    await tester.tap(clear);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
