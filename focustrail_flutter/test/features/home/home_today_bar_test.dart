import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/home/ui/widgets/home_route_cards.dart';

import '../../helpers/app_harness.dart';

void main() {
  testWidgets('首页今日专注卡：进度 + 连续天数 + 查看日程入口', (WidgetTester tester) async {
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
    expect(
      find.descendant(of: bar, matching: find.textContaining('连续')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bar, matching: find.text('查看日程')),
      findsOneWidget,
    );

    // B7：首屏唯一主 CTA 为「继续旅程」（演示数据有进行中旅程）；
    // 旧版多层今日卡与旧「开始一段旅程」独立卡不再出现。
    final Finder cta = find.byKey(const Key('home-primary-cta'));
    expect(cta, findsOneWidget);
    expect(
      find.descendant(of: cta, matching: find.text('继续旅程')),
      findsOneWidget,
    );
    expect(find.text('开始一段旅程'), findsNothing);
    expect(find.textContaining('今日日程 ·'), findsNothing);
    expect(find.text('查看日程 ›'), findsNothing);

    await tester.tap(bar);
    await tester.pumpAndSettle();

    expect(find.text('日程'), findsWidgets);
  });

  testWidgets('首屏收减：今日卡 + 旅程卡后首张线路卡进入首屏', (WidgetTester tester) async {
    await pumpSeededApp(tester, size: const Size(390, 844));

    final Finder bar = find.byKey(const Key('home-today-bar'));
    final Finder firstRouteCard = find.byType(HomeSeasonCard).first;

    expect(bar, findsOneWidget);
    expect(firstRouteCard, findsOneWidget);
    // B5 今日卡含山径线与进度脚注，高度约 110–130dp。
    final double barHeight = tester.getSize(bar).height;
    expect(barHeight, greaterThanOrEqualTo(100));
    expect(barHeight, lessThanOrEqualTo(150));
    // 演示数据有进行中旅程：今日卡 → 当前旅程卡 → 主 CTA → 时令策展，
    // 首张线路卡仍完整落在浮动底栏（底 86dp）之上。
    final Finder cta = find.byKey(const Key('home-primary-cta'));
    expect(cta, findsOneWidget);
    final double cardTop = tester.getTopLeft(firstRouteCard).dy;
    final double cardBottom = tester.getBottomLeft(firstRouteCard).dy;
    expect(cardTop, lessThan(480));
    expect(cardTop, greaterThan(tester.getBottomLeft(bar).dy));
    expect(cardBottom, lessThanOrEqualTo(844 - 86));
  });
}
