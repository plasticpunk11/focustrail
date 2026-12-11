import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/overlay/overlay_controller.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('商店：单路线买断写入 unlocked_routes', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const StoreOverlay());
    await tester.pumpAndSettle();

    expect(find.text('山野商店'), findsOneWidget);
    expect(find.text('精品路线买断'), findsOneWidget);

    // 唯一 ¥12 的路线为「雨崩神瀑线 / yubeng-trek」。
    await tester.tap(find.text('¥12'));
    await tester.pumpAndSettle();

    final List<UnlockedRouteRow> rows = await harness.db
        .select(harness.db.unlockedRoutes)
        .get();
    expect(
      rows.any((UnlockedRouteRow row) => row.routeId == 'yubeng-trek'),
      isTrue,
    );
    expect(find.text('已解锁'), findsWidgets);

    // toast 3 秒后自动消失，避免测试结束时仍有挂起的 Timer。
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('商店：Pro Demo 置 isPro 并解锁全部路线', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const StoreOverlay());
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('免费试用 7 天'));
    await tester.pumpAndSettle();

    final AppStateRow state = await harness.db
        .select(harness.db.appState)
        .getSingle();
    expect(state.isPro, isTrue);

    final List<UnlockedRouteRow> rows = await harness.db
        .select(harness.db.unlockedRoutes)
        .get();
    // Pro 解锁全部路线：数量随目录扩容动态变化（现为 36 条），从目录推导。
    expect(rows.length, harness.catalog.routes.length);
    expect(find.text('已激活 Pro 全境通行证 ✓'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('商店：恢复购买返回已解锁数量', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const StoreOverlay());
    await tester.pumpAndSettle();

    await tester.tap(find.text('恢复购买'));
    await tester.pumpAndSettle();
    // seed 默认解锁全部免费路线（数量随目录扩容变化，现为 33 条）。
    final int freeCount = harness.catalog.routes
        .where((route) => route.priceType == RoutePriceType.free)
        .length;
    expect(find.textContaining('共 $freeCount 条已解锁路线'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}
