@Tags(<String>['golden'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/data/repositories/plan_item_repository.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/features/archive/ui/archive_view.dart';
import 'package:focustrail_flutter/features/explore/ui/explore_view.dart';
import 'package:focustrail_flutter/features/schedule/ui/schedule_view.dart';

import '../helpers/app_harness.dart';

/// P6-7：en/ja 抽样 golden（zh 全量保留在原 3 个 golden 测试里）。
///
/// 只选不依赖中文 text finder 的页面（用 type / key 定位），确保切语言后
/// 截图稳定。字体经手加载子集，固定视口与帧推进，避免像素漂移。
const Map<String, AppLocalePref> _locales = <String, AppLocalePref>{
  'en': AppLocalePref.en,
  'ja': AppLocalePref.ja,
};

Future<void> _loadAppFonts() async {
  Future<void> load(String family, String asset) async {
    final FontLoader loader = FontLoader(family);
    loader.addFont(rootBundle.load(asset));
    await loader.load();
  }

  await load('PlusJakartaSans', 'assets/fonts/PlusJakartaSans-Variable.ttf');
  await load('NotoSansSC', 'assets/fonts/NotoSansSC-Subset.ttf');
  await load('NotoSansTC', 'assets/fonts/NotoSansTC-Subset.ttf');
  await load('NotoSansJP', 'assets/fonts/NotoSansJP-Subset.ttf');
  // P1-1：NotoSerifSC 只用全量版（子集码位被其完全包含）。
  await load('NotoSerifSC', 'assets/journal/fonts/NotoSerifSC.ttf');
  await load('PlayfairDisplay', 'assets/fonts/PlayfairDisplay-Variable.ttf');
  await load('JetBrainsMono', 'assets/fonts/JetBrainsMono-Variable.ttf');
}

void main() {
  setUpAll(_loadAppFonts);

  for (final MapEntry<String, AppLocalePref> locale in _locales.entries) {
    testWidgets('${locale.key} 日程页视觉基线', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final AppHarness harness = await pumpSeededApp(
        tester,
        size: const Size(390, 1000),
        now: DateTime(2026, 12, 8, 10, 30),
        locale: locale.value,
      );
      await PlanItemRepository(harness.db).upsertAll(<PlanItem>[
        const PlanItem(
          id: 'l10n-a',
          title: null,
          tagId: 'tag-work',
          startDate: '2026-12-08',
          startMinute: 9 * 60,
          durationMinutes: 60,
          createdAt: '2026-12-01T00:00:00Z',
        ),
      ]);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('nav-tab-schedule')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(ScheduleView),
        matchesGoldenFile('goldens/schedule_day_view_${locale.key}.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 10));
    }, timeout: const Timeout(Duration(seconds: 120)));

    testWidgets('${locale.key} 存档页视觉基线', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpSeededApp(
        tester,
        size: const Size(390, 1000),
        now: DateTime(2026, 12, 8, 10, 30),
        locale: locale.value,
      );
      await tester.tap(find.byKey(const ValueKey<String>('nav-tab-archive')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(ArchiveView),
        matchesGoldenFile('goldens/archive_view_${locale.key}.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 10));
    }, timeout: const Timeout(Duration(seconds: 120)));

    testWidgets('${locale.key} 探索页视觉基线', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpSeededApp(
        tester,
        size: const Size(390, 1000),
        now: DateTime(2026, 12, 8, 10, 30),
        locale: locale.value,
      );
      await tester.tap(find.byKey(const ValueKey<String>('nav-tab-explore')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(ExploreView),
        matchesGoldenFile('goldens/explore_view_${locale.key}.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 10));
    }, timeout: const Timeout(Duration(seconds: 120)));
  }
}
