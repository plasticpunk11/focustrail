import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/route_access.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('商店：免费策略展示全部路线且无购买入口', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const StoreOverlay());
    await tester.pumpAndSettle();

    expect(find.text('山野商店'), findsOneWidget);
    expect(find.text('全部路线免费开放'), findsOneWidget);
    expect(find.textContaining('免费开放路线'), findsOneWidget);
    // 免费策略（ADR-0011）：不出现买断、试用、价格与恢复购买入口。
    expect(find.text('精品路线买断'), findsNothing);
    expect(find.text('恢复购买'), findsNothing);
    expect(find.textContaining('免费试用'), findsNothing);
    expect(find.textContaining('¥'), findsNothing);

    // 原本付费的路线也列在免费开放列表中，且可直接打开。
    expect(find.text('雨崩神瀑线'), findsWidgets);

    // 所有路线对未购买用户均解锁。
    for (final Route route in harness.catalog.routes) {
      expect(
        RouteAccess.isUnlocked(
          route: route,
          isPro: false,
          unlockedRouteIds: const <String>{},
        ),
        isTrue,
      );
    }
  });
}
