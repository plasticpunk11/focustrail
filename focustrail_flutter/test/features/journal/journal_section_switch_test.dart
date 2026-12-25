import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/journal/ui/flipbook/master_flipbook_view.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_page.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/achievement_passport_view.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import 'journal_test_harness.dart';

double _dxOf(WidgetTester tester, Finder finder) {
  final Transform transform = tester.widget<Transform>(
    find.ancestor(of: finder, matching: find.byType(Transform)).first,
  );
  return transform.transform.storage[12];
}

void main() {
  testWidgets('手记分段方向切换：旧内容 100ms 退出、新内容 160ms 到位，位移相反', (
    WidgetTester tester,
  ) async {
    final store = MemoryJournalStore();
    await store.savePage(testJournalEditor());
    final container = ProviderContainer(
      overrides: journalProviderOverrides(store),
    );
    addTearDown(container.dispose);
    await setJournalSurface(tester);
    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(MasterFlipbookView), findsOneWidget);

    await tester.tap(find.text('成就').last);
    await tester.pump();
    expect(find.byType(MasterFlipbookView), findsOneWidget);
    expect(find.byType(AchievementPassportView), findsOneWidget);
    expect(
      _dxOf(tester, find.byType(AchievementPassportView)),
      closeTo(12, 0.01),
    );

    await tester.pump(const Duration(milliseconds: 50));
    final double newDx = _dxOf(tester, find.byType(AchievementPassportView));
    final double oldDx = _dxOf(tester, find.byType(MasterFlipbookView));
    expect(newDx, inExclusiveRange(0, 12));
    expect(oldDx, inExclusiveRange(-4, 0));

    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
    expect(find.byType(MasterFlipbookView), findsNothing);
    expect(find.byType(AchievementPassportView), findsOneWidget);

    // 成就页含可领取贴纸的呼吸循环动画，不能 pumpAndSettle；
    // 等分段动效（160ms）结束后再断言位移归零。
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      _dxOf(tester, find.byType(AchievementPassportView)),
      closeTo(0, 0.01),
    );
    expect(tester.takeException(), isNull);
  });
}
