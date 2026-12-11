import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';

void main() {
  testWidgets('首页合并今日卡：目标进度 + 今日日程入口 + 跳转日程', (WidgetTester tester) async {
    await pumpSeededApp(tester, size: const Size(390, 2600));

    expect(find.text('今日专注'), findsOneWidget);
    expect(find.textContaining('今日日程 ·'), findsOneWidget);
    expect(find.text('查看日程 ›'), findsOneWidget);

    await tester.tap(find.textContaining('今日日程 ·'));
    await tester.pumpAndSettle();

    expect(find.text('日程'), findsWidgets);
  });
}
