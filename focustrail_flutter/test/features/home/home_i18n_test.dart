import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';

import '../../helpers/app_harness.dart';

/// 首页文案必须来自 ARB，而不是硬编码中文（W3 回归）。
///
/// 只在「en」下断言：这些键的英文值与中文值不同，只要 `home_view.dart`
/// 回退到写死的中文，就找不到英文文案。断言用键值而不是像素，跨平台稳定。
void main() {
  testWidgets('首页策展/入口文案跟随 locale（en 下为英文 ARB 值）', (WidgetTester tester) async {
    await pumpSeededApp(
      tester,
      locale: AppLocalePref.en,
      size: const Size(390, 1000),
    );
    await tester.pumpAndSettle();

    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

    // 分区标题：时令策展 / 编辑精选 / 按心境 / 世界路线。
    expect(find.text(en.homeSeasonal), findsOneWidget);
    expect(find.text(en.homeEditorsPicks), findsOneWidget);
    expect(find.text(en.homeByMood), findsOneWidget);
    expect(find.text(en.homeWorldRoutes), findsOneWidget);

    // 今日卡与入口卡。
    expect(find.text(en.homeTodayFocus), findsOneWidget);
    expect(find.text(en.homeViewSchedule), findsOneWidget);
    expect(find.text(en.homePartyTitle), findsOneWidget);
    expect(find.text(en.homeEditorsNote), findsOneWidget);
    // 成就三格（演示数据下必然渲染）。
    expect(find.text(en.homeTotalMileage), findsOneWidget);
    expect(find.text(en.homeFinishedJourneys), findsOneWidget);
    expect(find.text(en.homeExplorableRoutes), findsOneWidget);

    // 迁移前写死的中文原文不应再出现。
    expect(find.text('时令策展'), findsNothing);
    expect(find.text('今日专注'), findsNothing);
  });
}
