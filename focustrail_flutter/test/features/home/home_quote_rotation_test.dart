import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/home/ui/widgets/home_quote_achieve.dart';

import '../../helpers/app_harness.dart';

void main() {
  testWidgets('首页手记每 3.6s 轮换，页面其余区域保持', (WidgetTester tester) async {
    await pumpSeededApp(tester, size: const Size(390, 1400));

    final HomeQuoteBlock first = tester.widget<HomeQuoteBlock>(
      find.byType(HomeQuoteBlock),
    );
    await tester.pump(const Duration(milliseconds: 3600));
    final HomeQuoteBlock second = tester.widget<HomeQuoteBlock>(
      find.byType(HomeQuoteBlock),
    );

    expect(second.index, isNot(first.index));
    expect(find.byKey(const Key('home-today-bar')), findsOneWidget);
  });
}
