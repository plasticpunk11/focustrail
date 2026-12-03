import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';

void main() {
  testWidgets('首页合并今日卡：目标进度 + 今日课表入口 + 跳转课表', (WidgetTester tester) async {
    await pumpSeededApp(tester, size: const Size(390, 2600));

    expect(find.text('今日专注'), findsOneWidget);
    expect(find.textContaining('今日课表 ·'), findsOneWidget);
    expect(find.text('编辑课表 ›'), findsOneWidget);

    await tester.tap(find.textContaining('今日课表 ·'));
    await tester.pumpAndSettle();

    expect(find.text('专注课表'), findsOneWidget);
  });
}