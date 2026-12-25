import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/services/archive_analytics.dart';
import 'package:focustrail_flutter/features/archive/controller/archive_controller.dart';
import 'package:focustrail_flutter/features/archive/controller/archive_mock_controller.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('开发者浮层可一键填充模拟数据并一键清除恢复真实数据', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      archiveDevTools: true,
    );
    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-archive')));
    await tester.pumpAndSettle();

    final List<FocusSession> realSessions =
        harness.container.read(sessionsProvider).valueOrNull ??
        const <FocusSession>[];
    expect(realSessions, isNotEmpty);

    expect(
      find.byKey(const ValueKey<String>('archive-dev-mock-bar')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('archive-dev-mock-fill')),
      findsOneWidget,
    );
    expect(harness.container.read(archiveMockEnabledProvider), isFalse);

    await tester.tap(
      find.byKey(const ValueKey<String>('archive-dev-mock-fill')),
    );
    await tester.pumpAndSettle();

    expect(harness.container.read(archiveMockEnabledProvider), isTrue);
    expect(
      find.byKey(const ValueKey<String>('archive-dev-mock-clear')),
      findsOneWidget,
    );
    expect(find.textContaining('已填充'), findsOneWidget);

    final List<FocusSession> mockSessions = harness.container.read(
      archiveMockSessionsProvider,
    );
    expect(mockSessions.length, greaterThan(realSessions.length));
    // 只切换页面的读流，真实会话集合不受影响。
    expect(
      harness.container.read(sessionsProvider).valueOrNull?.length,
      realSessions.length,
    );
    final ArchiveAnalyticsData mockData = harness.container.read(
      analyticsDataProvider,
    );
    expect(mockData.hasAnySessions, isTrue);
    expect(mockData.tagItems, isNotEmpty);

    await tester.tap(find.byKey(const ValueKey<String>('archive-range-month')));
    await tester.pumpAndSettle();
    expect(
      harness.container.read(analyticsFilterProvider).range,
      StatsRange.month,
    );

    // 一键清除：无确认弹窗，直接关闭覆盖层并重置筛选。
    await tester.tap(
      find.byKey(const ValueKey<String>('archive-dev-mock-clear')),
    );
    await tester.pumpAndSettle();

    expect(harness.container.read(archiveMockEnabledProvider), isFalse);
    expect(harness.container.read(archiveMockSessionsProvider), isEmpty);
    expect(
      find.byKey(const ValueKey<String>('archive-dev-mock-fill')),
      findsOneWidget,
    );
    expect(find.textContaining('已填充'), findsNothing);
    expect(
      harness.container.read(analyticsFilterProvider).range,
      StatsRange.week,
    );
    expect(
      harness.container.read(archiveSessionsProvider).valueOrNull?.length,
      realSessions.length,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('非 debug 开发工具开关下不显示模拟数据入口', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-archive')));
    await tester.pumpAndSettle();

    expect(harness.container.read(archiveDevToolsEnabledProvider), isFalse);
    expect(
      find.byKey(const ValueKey<String>('archive-dev-mock-bar')),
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
      archiveDevTools: true,
    );
    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-archive')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    final Finder fill = find.byKey(
      const ValueKey<String>('archive-dev-mock-fill'),
    );
    await tester.ensureVisible(fill);
    await tester.pump();
    await tester.tap(fill);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    final Finder clear = find.byKey(
      const ValueKey<String>('archive-dev-mock-clear'),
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
