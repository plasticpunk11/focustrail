import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/home/ui/widgets/home_route_cards.dart';

import '../../helpers/app_harness.dart';

void main() {
  testWidgets('首页今日专注一行条：进度 + 连续天数 + 点击进日程', (WidgetTester tester) async {
    await pumpSeededApp(tester, size: const Size(390, 1400));

    final Finder bar = find.byKey(const Key('home-today-bar'));
    expect(bar, findsOneWidget);
    expect(
      find.descendant(of: bar, matching: find.text('今日专注')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bar, matching: find.textContaining('/ 60 分')),
      findsOneWidget,
    );
    expect(find.descendant(of: bar, matching: find.text('日程')), findsOneWidget);

    // 首屏收减后不再有独立「开始旅程」卡与旧版多层今日卡。
    expect(find.text('开始一段旅程'), findsNothing);
    expect(find.textContaining('今日日程 ·'), findsNothing);
    expect(find.text('查看日程 ›'), findsNothing);

    await tester.tap(bar);
    await tester.pumpAndSettle();

    expect(find.text('日程'), findsWidgets);
  });

  testWidgets('首屏收减：一行条约 44 高，首张线路卡完整进入首屏', (WidgetTester tester) async {
    await pumpSeededApp(tester, size: const Size(390, 844));

    final Finder bar = find.byKey(const Key('home-today-bar'));
    final Finder firstRouteCard = find.byType(HomeSeasonCard).first;

    expect(bar, findsOneWidget);
    expect(firstRouteCard, findsOneWidget);
    // 一行条约 44dp 高（旧版今日卡约 160dp）。
    expect(tester.getSize(bar).height, closeTo(44, 1));
    // 演示数据有进行中旅程：当前旅程条排在时令策展之前，但首张线路卡
    // 仍完整落在浮动底栏（底 86dp）之上。
    final double cardTop = tester.getTopLeft(firstRouteCard).dy;
    final double cardBottom = tester.getBottomLeft(firstRouteCard).dy;
    expect(cardTop, lessThan(320));
    expect(cardTop, greaterThan(tester.getBottomLeft(bar).dy));
    expect(cardBottom, lessThanOrEqualTo(844 - 86));
  });
}
