import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/core/widgets/app_icon_button.dart';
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

    // 今日专注一行条与顶栏结伴入口。
    expect(find.text(en.homeTodayFocus), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('home-today-bar')),
        matching: find.text(en.homeViewSchedule),
      ),
      findsOneWidget,
    );
    // B7 主 CTA 与距离单位也走 ARB。
    expect(find.text(en.homeContinueJourney), findsOneWidget);
    expect(find.text(en.homeDistanceUnit), findsOneWidget);
    final AppIconButton party = tester.widget<AppIconButton>(
      find.byKey(const Key('home-party-entry')),
    );
    expect(party.label, en.homePartySemantics);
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
