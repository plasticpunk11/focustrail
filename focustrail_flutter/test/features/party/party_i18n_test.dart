import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/journal_entry.dart';
import 'package:focustrail_flutter/domain/models/milestone.dart';
import 'package:focustrail_flutter/domain/models/settlement_result.dart';
import 'package:focustrail_flutter/domain/models/trip_photo.dart';
import 'package:focustrail_flutter/features/party/ui/party_settle_view.dart';
import 'package:focustrail_flutter/features/party/ui/party_waiting_view.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';
import 'package:focustrail_flutter/shared/party/local_party_source.dart';
import 'package:focustrail_flutter/shared/party/party_controller.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';

/// 结伴模块在 en 下不得残留中文（DoD 6 / 审计 §4.1、§4.2）。
///
/// 覆盖三处曾经藏中文的路径：机器人队友昵称、邀请码/等待厅、结算页与
/// 相册权限异常文案。断言用 ARB 键值 + 全页无 CJK，而不是逐像素对比。
final RegExp _cjk = RegExp(r'[\u4e00-\u9fff]');

/// 页面内可见文本；[ignore] 里的内容（如未被测试夹具翻译的路线名）跳过。
List<String> _visibleTexts(
  WidgetTester tester,
  Finder root, {
  List<String> ignore = const <String>[],
}) {
  final List<String> out = <String>[];
  for (final Text text in tester.widgetList<Text>(
    find.descendant(of: root, matching: find.byType(Text)),
  )) {
    String value = text.data ?? '';
    final InlineSpan? span = text.textSpan;
    if (span != null) value += span.toPlainText();
    if (value.isEmpty) continue;
    if (ignore.any(value.contains)) continue;
    out.add(value);
  }
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('en 等待厅：邀请码/成员墙/出发按钮全英文', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      locale: AppLocalePref.en,
      size: const Size(390, 1600),
    );
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const PartyCreateOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('party-create-submit')));
    await tester.pumpAndSettle();

    expect(find.text('WUGONG'), findsOneWidget);
    expect(find.text(en.partyWaitingReadyCount(3, 4)), findsOneWidget);
    // 机器人昵称走 ARB，而不是写死的中文 demo 名。
    expect(find.text(en.partyRobotAlan), findsOneWidget);
    expect(find.text(en.partyRobotXiaoye), findsOneWidget);
    expect(find.text(en.partyWaitingStart), findsOneWidget);
    expect(find.text(en.partyWaitingMembersSection), findsOneWidget);

    // 路线名来自内容层，测试夹具未加载 en 覆盖层，按内容缺口跳过（W7 记录）。
    final String routeName = harness.catalog.routes.first.name;
    for (final String text in _visibleTexts(
      tester,
      find.byType(PartyWaitingView),
      ignore: <String>[routeName],
    )) {
      expect(_cjk.hasMatch(text), isFalse, reason: 'en 等待厅出现中文：$text');
    }
    await drainUndoTimers(tester);
  });

  testWidgets('en 结算页：统计/状态/按钮全英文，机器人名不回落中文', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      locale: AppLocalePref.en,
      size: const Size(390, 1600),
    );
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
    final PartyController party = harness.container.read(
      partyControllerProvider.notifier,
    );
    party.createRoom(
      routeId: 'wugongshan-classic',
      routeDistanceMeters: 24600,
      hostNickname: 'Wayfarer',
      robots: defaultRobotTeammates(en),
      initialRobotCount: 2,
      now: harness.now,
    );

    const FocusSession session = FocusSession(
      id: 'party-i18n-session',
      trekId: 'party-i18n-trek',
      routeId: 'wugongshan-classic',
      startedAt: '2026-11-22T09:00:00',
      endedAt: '2026-11-22T09:30:00',
      effectiveSeconds: 1500,
      metersEarned: 300,
      pauseSeconds: 0,
      distractSeconds: 0,
      distractCount: 0,
      convertRate: ConvertRate.rate200,
    );
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(
          PartySettleOverlay(
            result: SettlementResult(
              session: session,
              route: harness.catalog.routes.first,
              prevWalkedMeters: 0,
              newWalkedMeters: 300,
              newlyHitMilestones: const <Milestone>[],
              newlyGeneratedJournals: const <JournalEntry>[],
              newlyCapturedPhotos: const <TripPhoto>[],
              justFinished: false,
              overflowMeters: 0,
            ),
          ),
        );
    await tester.pumpAndSettle();

    expect(find.byType(PartySettleView), findsOneWidget);
    expect(find.text(en.partySettleHeroLabel), findsOneWidget);
    expect(find.text(en.partySettleTotalDistance), findsOneWidget);
    expect(find.text(en.partySettleGeneratePoster), findsOneWidget);
    expect(find.text(en.partyRobotAlan), findsOneWidget);

    // 路线名与里程碑名来自内容层（夹具未加载 en 覆盖层），按内容缺口跳过。
    final String routeName = harness.catalog.routes.first.name;
    final List<String> contentNames = <String>[
      routeName,
      for (final Milestone milestone in harness.catalog.routes.first.milestones)
        milestone.name,
    ];
    for (final String text in _visibleTexts(
      tester,
      find.byType(PartySettleView),
      ignore: contentNames,
    )) {
      expect(_cjk.hasMatch(text), isFalse, reason: 'en 结算页出现中文：$text');
    }
    await drainUndoTimers(tester);
  });
}
