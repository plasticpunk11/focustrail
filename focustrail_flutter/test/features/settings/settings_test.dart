import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/repositories/journal_repository.dart';
import 'package:focustrail_flutter/data/repositories/settings_repository.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/domain/services/journal_store.dart';
import 'package:focustrail_flutter/features/settings/ui/settings_view.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  Future<AppHarness> openSettings(WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 2200),
    );
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const SettingsOverlay());
    await tester.pumpAndSettle();
    return harness;
  }

  testWidgets('设置：分区与主要入口', (WidgetTester tester) async {
    await openSettings(tester);

    expect(find.text('专注'), findsOneWidget);
    expect(find.text('课表与提醒'), findsOneWidget);
    expect(find.text('外观与体验'), findsOneWidget);
    expect(find.text('数据与支持'), findsOneWidget);

    expect(find.text('主题'), findsOneWidget);
    expect(find.text('地图底图'), findsOneWidget);
    expect(find.text('OpenFreeMap Liberty 标准路网'), findsOneWidget);
    // 卫星 / 地形等栅格底图不提供。
    expect(find.text('卫星实景'), findsNothing);
    expect(find.text('等高线地形'), findsNothing);
    expect(find.text('基地微动画'), findsOneWidget);
    expect(find.text('换算档位'), findsNothing);
    expect(find.text('50m'), findsNothing);
    expect(find.text('100m'), findsNothing);
    expect(find.text('200m'), findsNothing);
    expect(find.text('每日专注目标'), findsOneWidget);
    expect(find.text('切出宽限期'), findsOneWidget);
    expect(find.text('专注时屏幕常亮'), findsOneWidget);
    expect(find.text('连接同步'), findsOneWidget);
    // 免费策略（ADR-0011）：隐藏恢复购买入口。
    expect(find.text('恢复购买'), findsNothing);
  });

  testWidgets('设置：主题切换持久化', (WidgetTester tester) async {
    final AppHarness harness = await openSettings(tester);

    await tester.tap(find.text('深色山夜'));
    await tester.pumpAndSettle();
    UserSettings saved = await SettingsRepository(harness.db).get();
    expect(saved.theme, AppThemeMode.dark);

    await tester.tap(find.text('浅色素纸'));
    await tester.pumpAndSettle();
    saved = await SettingsRepository(harness.db).get();
    expect(saved.theme, AppThemeMode.light);
    // 主题切换同步到 ShadTheme（P2 根集成管线），而非 flutter Theme。
    expect(
      ShadTheme.of(tester.element(find.text('设置'))).brightness,
      Brightness.light,
    );
  });

  testWidgets('设置：每日目标夹取 15~240 与宽限秒持久化', (WidgetTester tester) async {
    final AppHarness harness = await openSettings(tester);

    await tester.tap(find.byKey(const Key('settings-goal-increment')));
    await tester.pumpAndSettle();
    UserSettings saved = await SettingsRepository(harness.db).get();
    expect(saved.dailyGoalMinutes, 75);

    await tester.tap(find.byKey(const Key('settings-goal-decrement')));
    await tester.pumpAndSettle();
    saved = await SettingsRepository(harness.db).get();
    expect(saved.dailyGoalMinutes, 60);

    await tester.tap(find.text('60 秒'));
    await tester.pumpAndSettle();
    saved = await SettingsRepository(harness.db).get();
    expect(saved.graceSeconds, 60);
  });

  testWidgets('设置：清空全部数据 → 空态；重置 demo → 恢复 seed', (WidgetTester tester) async {
    final AppHarness harness = await openSettings(tester);
    final journal = JournalRepository(harness.db);
    await journal.savePage(testJournalEditor());
    await journal.claimAchievement('ach-first-journal');
    await journal.recordCreativeEvent(JournalCreativeEvent.export);

    final Finder clearEntry = find.text('清空全部数据');
    final Finder settingsScroll = find.descendant(
      of: find.byType(SettingsView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      clearEntry,
      200,
      scrollable: settingsScroll,
    );
    await tester.ensureVisible(clearEntry);
    await tester.pumpAndSettle();
    await tester.tap(clearEntry);
    await tester.pumpAndSettle();
    expect(find.text('确认清空全部旅程数据？'), findsOneWidget);
    await tester.tap(find.text('清空'));
    await tester.pumpAndSettle();

    expect((await harness.db.select(harness.db.treks).get()).length, 0);
    expect((await journal.getPages()).pages, isEmpty);
    expect(await journal.getDraft(), isNull);
    expect(await journal.getClaimedAchievements(), isEmpty);
    expect((await journal.getCreativeStats()).exportCount, 0);
    final AppStateRow state = await harness.db
        .select(harness.db.appState)
        .getSingle();
    expect(state.hasSeenOnboarding, isTrue, reason: '清空后仍保持已看过引导');

    // 重置 demo：恢复 4 条 trek。
    final Finder resetEntry = find.text('重置 Demo 数据');
    await tester.scrollUntilVisible(
      resetEntry,
      200,
      scrollable: settingsScroll,
    );
    await tester.ensureVisible(resetEntry);
    await tester.pumpAndSettle();
    await tester.tap(resetEntry);
    await tester.pumpAndSettle();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    expect((await harness.db.select(harness.db.treks).get()).length, 4);
  });
}
