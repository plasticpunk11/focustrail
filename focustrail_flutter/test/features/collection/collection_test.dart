import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/overlay/overlay_controller.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  Future<void> open(
    WidgetTester tester,
    AppHarness harness,
    AppOverlay overlay,
  ) async {
    harness.container.read(overlayControllerProvider.notifier).open(overlay);
    await tester.pumpAndSettle();
  }

  testWidgets('纪念品册：2/10、已获得可查看故事、未获得引导路线', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    await open(tester, harness, const BookOverlay(kind: BookKind.souvenir));

    final int total = harness.catalog.routes.length;
    expect(find.text('纪念品收藏册 (2/$total)'), findsOneWidget);
    expect(find.text('未获得纪念品'), findsWidgets);
    expect(find.text('已获得'), findsNothing);

    // 点击已获得的纪念品（种子解锁「西山松果刻章」）→ 详情含故事与路线入口。
    final Finder ownedTile = find.text('西山松果刻章');
    await tester.scrollUntilVisible(
      ownedTile,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(ownedTile);
    await tester.pumpAndSettle();
    expect(find.textContaining('查看对应路线'), findsOneWidget);

    await tester.tap(find.text('← 返回全部纪念品'));
    await tester.pumpAndSettle();
    expect(find.text('纪念品收藏册 (2/$total)'), findsOneWidget);
  });

  testWidgets('成就册：6 条进度来自 AchievementEngine', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    await open(tester, harness, const BookOverlay(kind: BookKind.achievement));

    expect(find.text('成就图鉴'), findsOneWidget);
    expect(find.text('踏上山路'), findsOneWidget);
    expect(find.text('止水心境'), findsOneWidget);
    // seed 有 16 条会话 → 首次专注达成 1/1。
    expect(find.text('1/1 次专注'), findsOneWidget);
    // 已完成 2 条路线 → 初次抵达 1/1、山脊漫游者 2/3。
    expect(find.text('1/1 条路线'), findsOneWidget);
    expect(find.text('2/3 条路线'), findsOneWidget);
  });

  testWidgets('奇遇册：筛选与未解锁占位', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    await open(tester, harness, const BookOverlay(kind: BookKind.encounter));

    expect(
      find.text('奇遇明信片册 (5/${harness.catalog.encounters.length})'),
      findsOneWidget,
    );
    expect(find.text('未邂逅生灵'), findsWidgets);
    expect(find.text('未邂逅胜景'), findsWidgets);

    await tester.tap(find.text('已解锁'));
    await tester.pumpAndSettle();
    expect(find.text('未邂逅生灵'), findsNothing);
    expect(find.text('未邂逅胜景'), findsNothing);

    await tester.tap(find.text('野生物'));
    await tester.pumpAndSettle();
    expect(find.text('未邂逅生灵'), findsWidgets);
    expect(find.text('未邂逅胜景'), findsNothing);
  });
}
