import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/overlay_host.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/services/journal_achievement_defs.dart';
import 'package:focustrail_flutter/domain/services/journal_stats_aggregator.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_achievements_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_page.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/achievement_passport_view.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/holo_sticker_card.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/journal_achievement_l10n.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/passport_sticker_detail.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';

import '../../data/journal_repository_test.dart' show testJournalEditor;
import '../../helpers/journal_memory_store.dart';
import 'journal_test_harness.dart';

const Key _badgeKey = ValueKey<String>('journal-claimable-badge');

const String _firstJournal = 'ach-first-journal';
const String _nightFocus = 'ach-night-focus';

void main() {
  test('ach-first-journal：未解锁拒绝，保存一页后可领取且重复调用幂等', () async {
    final store = MemoryJournalStore();
    final container = _container(store);
    final actions = container.read(journalAchievementActionsProvider);

    expect(_evaluation(container, _firstJournal).unlocked, isFalse);
    expect(_evaluation(container, _firstJournal).canClaim, isFalse);
    expect(await actions.claim(_firstJournal), isFalse);
    expect(await actions.claim('ach-not-defined'), isFalse);
    expect(await store.getClaimedAchievements(), isEmpty);
    expect(container.read(journalClaimedCountProvider), 0);
    expect(container.read(journalClaimableCountProvider), 0);

    await store.savePage(testJournalEditor());
    await _waitForProviderValue<JournalAchievementStats>(
      container,
      journalAchievementStatsProvider,
      (JournalAchievementStats stats) => stats.savedPageCount == 1,
    );

    final unlocked = _evaluation(container, _firstJournal);
    expect(unlocked.unlocked, isTrue);
    expect(unlocked.claimed, isFalse);
    expect(unlocked.canClaim, isTrue);
    expect(container.read(journalClaimableCountProvider), 1);

    expect(await actions.claim(_firstJournal), isTrue);
    await _waitForClaimed(container, _firstJournal);
    final DateTime firstClaimedAt = (await store
        .getClaimedAchievements())[_firstJournal]!;

    // 绕过 UI 连续调用：controller 二次校验与 store 唯一领取记录共同保证幂等。
    expect(await actions.claim(_firstJournal), isFalse);
    expect(await actions.claim(_firstJournal), isFalse);
    await Future<void>.delayed(Duration.zero);

    final claimed = _evaluation(container, _firstJournal);
    expect(claimed.unlocked, isTrue);
    expect(claimed.claimed, isTrue);
    expect(claimed.canClaim, isFalse);
    expect(claimed.claimedAt, firstClaimedAt);
    expect(container.read(journalClaimedCountProvider), 1);
    expect(container.read(journalClaimableCountProvider), 0);

    final storedClaims = await store.getClaimedAchievements();
    expect(storedClaims, hasLength(1));
    expect(storedClaims[_firstJournal], firstClaimedAt);
  });

  test('ach-night-focus：按本地结束时间解锁，领取一次后保持 claimed', () async {
    // 使用不带时区偏移的本地 ISO；聚合器内部还会 toLocal，不能写死 UTC 22:30。
    final DateTime startedAt = DateTime(2026, 12, 12, 22, 30);
    final DateTime endedAt = DateTime(2026, 12, 12, 23);
    expect(endedAt.toLocal().hour, 23);

    final store = MemoryJournalStore();
    final container = _container(
      store,
      sessions: <FocusSession>[
        FocusSession(
          id: 'night-session',
          trekId: 'trek-night',
          routeId: 'route-night',
          startedAt: startedAt.toIso8601String(),
          endedAt: endedAt.toIso8601String(),
          effectiveSeconds: 1800,
          metersEarned: 1000,
          pauseSeconds: 0,
          distractSeconds: 0,
          distractCount: 0,
          convertRate: ConvertRate.rate100,
        ),
      ],
    );
    await _waitForProviderValue<JournalAchievementStats>(
      container,
      journalAchievementStatsProvider,
      (JournalAchievementStats stats) => stats.hasNightSession,
    );

    final actions = container.read(journalAchievementActionsProvider);
    final unlocked = _evaluation(container, _nightFocus);
    expect(unlocked.unlocked, isTrue);
    expect(unlocked.canClaim, isTrue);

    expect(await actions.claim(_nightFocus), isTrue);
    await _waitForClaimed(container, _nightFocus);
    final DateTime claimedAt = (await store
        .getClaimedAchievements())[_nightFocus]!;

    expect(await actions.claim(_nightFocus), isFalse);
    final claimed = _evaluation(container, _nightFocus);
    expect(claimed.claimed, isTrue);
    expect(claimed.canClaim, isFalse);
    expect(claimed.claimedAt, claimedAt);
    expect((await store.getClaimedAchievements()).keys, <String>[_nightFocus]);
  });

  testWidgets('BottomNav 仅在有已解锁未领取成就时显示数量，领取后消失', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    final container = _container(store);
    await setJournalSurface(tester);
    await tester.pumpWidget(
      journalTestApp(
        container,
        Consumer(
          builder: (BuildContext context, WidgetRef ref, _) => BottomNav(
            currentIndex: 3,
            onSelect: (_) {},
            journalClaimableCount: ref.watch(journalClaimableCountProvider),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(_badgeKey), findsNothing);

    await store.savePage(testJournalEditor());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byKey(_badgeKey), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    expect(
      await container
          .read(journalAchievementActionsProvider)
          .claim(_firstJournal),
      isTrue,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byKey(_badgeKey), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('分段「成就」显示可领取角标，领取后消失', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    await store.savePage(testJournalEditor());
    final container = _container(store);
    await setJournalSurface(tester);
    await tester.pumpWidget(journalTestApp(container, const JournalPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    const Key badgeKey = ValueKey<String>('journal-section-claimable-badge');
    expect(find.byKey(badgeKey), findsOneWidget);

    expect(
      await container
          .read(journalAchievementActionsProvider)
          .claim(_firstJournal),
      isTrue,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byKey(badgeKey), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('贴纸墙拼贴 → 全屏轮播详情 → 左右滑动 → 领取', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    final container = _container(store);

    await setJournalSurface(tester, size: const Size(430, 900));
    await tester.pumpWidget(
      journalTestApp(
        container,
        const Stack(
          children: <Widget>[
            Positioned.fill(child: AchievementPassportView()),
            Positioned.fill(child: OverlayHost()),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext passportContext = tester.element(
      find.byType(AchievementPassportView),
    );
    final l10n = AppLocalizations.of(passportContext);

    // 初始无已保存页：24 枚全锁定，待揭 0。
    expect(find.text(l10n.journalPassportFilterAll(24)), findsOneWidget);
    expect(find.text(l10n.journalPassportFilterClaimable(0)), findsOneWidget);
    expect(find.text(l10n.journalPassportFilterClaimed(0)), findsOneWidget);
    expect(find.text(l10n.journalPassportFilterLocked(24)), findsOneWidget);
    expect(find.text(l10n.journalTravelerRankTrail01), findsOneWidget);

    // 拼贴排列：24 枚贴纸都在，前 3 枚按「左/右错落 + 居中」排列。
    expect(find.byType(HoloStickerCard), findsNWidgets(24));
    final Rect first = tester.getRect(
      find.byKey(const ValueKey<String>('passport-sticker-ach-first-step')),
    );
    final Rect second = tester.getRect(
      find.byKey(const ValueKey<String>('passport-sticker-ach-ten-hours')),
    );
    final Rect third = tester.getRect(
      find.byKey(const ValueKey<String>('passport-sticker-ach-zero-distract')),
    );
    expect(first.left, lessThan(second.left));
    expect(third.top, greaterThan(second.top));

    await store.savePage(testJournalEditor());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // 保存一页后 ach-first-journal 可领取：待揭计数 +1。
    expect(container.read(journalClaimableCountProvider), 1);
    expect(find.text(l10n.journalPassportFilterClaimable(1)), findsOneWidget);

    // 筛选到「待揭」只剩这一枚。
    await tester.tap(find.text(l10n.journalPassportFilterClaimable(1)));
    await tester.pump();
    expect(find.byType(HoloStickerCard), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('passport-sticker-ach-first-journal')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('passport-sticker-ach-first-journal')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // 全屏详情页（非弹层）：轮播 + 标题/说明 + 领取，不提供穿戴/分享/奖励入口。
    expect(find.byType(PassportStickerDetail), findsOneWidget);
    expect(find.byType(PageView), findsOneWidget);
    final String firstJournalTitle = requireJournalAchievementDefinition(
      _firstJournal,
    ).title(l10n);
    expect(find.text(firstJournalTitle), findsOneWidget);
    expect(find.text(l10n.journalPassportClaimReveal), findsOneWidget);
    expect(find.text(l10n.journalPassportUseReward), findsNothing);
    expect(find.text(l10n.journalPassportGoJournal), findsNothing);
    expect(find.text(l10n.journalPassportExportSticker), findsNothing);

    await tester.tap(find.text(l10n.journalPassportClaimReveal));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.text(l10n.journalPassportUseReward), findsNothing);
    expect(container.read(journalClaimedCountProvider), 1);
    expect(container.read(journalClaimableCountProvider), 0);

    // 左滑到下一枚成就，右滑回到上一枚。
    final String nextTitle = requireJournalAchievementDefinition(
      'ach-ten-journals',
    ).title(l10n);
    await tester.fling(find.byType(PageView), const Offset(-160, 0), 1000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text(nextTitle), findsOneWidget);
    expect(find.text(firstJournalTitle), findsNothing);

    await tester.fling(find.byType(PageView), const Offset(160, 0), 1000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text(firstJournalTitle), findsOneWidget);

    // 关闭详情回到拼贴墙；「待揭」筛选下已空。
    await tester.tap(
      find.byKey(const ValueKey<String>('passport-detail-back')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(PassportStickerDetail), findsNothing);
    expect(find.text(l10n.journalPassportEmptyFilter), findsOneWidget);
    await tester.tap(find.text(l10n.journalPassportShowAll));
    await tester.pump();
    expect(find.text(l10n.journalPassportFilterClaimed(1)), findsOneWidget);

    // 锁定成就详情：只展示，不提供任何操作按钮。
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('passport-sticker-ach-ten-journals')),
    );
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey<String>('passport-sticker-ach-ten-journals')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PassportStickerDetail), findsOneWidget);
    expect(find.text(l10n.journalPassportClaimReveal), findsNothing);
    expect(find.text(l10n.journalPassportUseReward), findsNothing);
    expect(find.text(l10n.journalPassportGoJournal), findsNothing);
    expect(find.byType(PassportDetailButton), findsNothing);
    await tester.tap(
      find.byKey(const ValueKey<String>('passport-detail-back')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(PassportStickerDetail), findsNothing);
    expect(tester.takeException(), isNull);

    // 清掉成功 Toast 的真实定时器。
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 500));
  });
}

ProviderContainer _container(
  MemoryJournalStore store, {
  List<FocusSession> sessions = const <FocusSession>[],
}) {
  final container = ProviderContainer(
    overrides: <Override>[
      ...journalProviderOverrides(store, sessions: sessions),
      treksProvider.overrideWith(
        (Ref ref) => Stream<List<Trek>>.value(const <Trek>[]),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

JournalAchievementEvaluation _evaluation(
  ProviderContainer container,
  String id,
) {
  return container
      .read(journalAchievementEvaluationsProvider)
      .firstWhere((JournalAchievementEvaluation e) => e.id == id);
}

Future<void> _waitForClaimed(ProviderContainer container, String id) {
  return _waitForProviderValue<AsyncValue<Map<String, DateTime>>>(
    container,
    journalClaimedAchievementsProvider,
    (AsyncValue<Map<String, DateTime>> value) =>
        value.valueOrNull?.containsKey(id) ?? false,
  );
}

Future<T> _waitForProviderValue<T>(
  ProviderContainer container,
  ProviderListenable<T> provider,
  bool Function(T value) matches,
) async {
  final completer = Completer<T>();
  late final ProviderSubscription<T> subscription;

  void check(T value) {
    if (!completer.isCompleted && matches(value)) completer.complete(value);
  }

  subscription = container.listen<T>(
    provider,
    (_, T next) => check(next),
    fireImmediately: true,
  );
  try {
    return await completer.future.timeout(const Duration(seconds: 5));
  } finally {
    subscription.close();
  }
}
