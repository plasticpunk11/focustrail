import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/services/journal_achievement_defs.dart';
import 'package:focustrail_flutter/domain/services/journal_stats_aggregator.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_achievements_controller.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_state.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/achievement_passport_view.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/journal_achievement_l10n.dart';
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

  testWidgets('护照卡片锁定/可领取/已收录三态与去使用回调', (WidgetTester tester) async {
    final store = MemoryJournalStore();
    final container = _container(store);
    late final List<JournalRewardTarget> usedTargets = <JournalRewardTarget>[];

    await setJournalSurface(tester, size: const Size(430, 900));
    await tester.pumpWidget(
      journalTestApp(
        container,
        AchievementPassportView(onUseReward: usedTargets.add),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext passportContext = tester.element(
      find.byType(AchievementPassportView),
    );
    final l10n = AppLocalizations.of(passportContext);
    final title = find.text(
      requireJournalAchievementDefinition(_firstJournal).title(l10n),
    );
    final scrollable = find.byType(Scrollable).first;

    await tester.scrollUntilVisible(title, 260, scrollable: scrollable);
    await tester.pump();

    // 没有任何已保存页面时，该成就锁定，不出现领取按钮。
    expect(title, findsOneWidget);
    expect(find.text(l10n.journalAchClaim), findsNothing);
    expect(find.text(l10n.journalAchClaimed), findsNothing);
    expect(find.text(l10n.journalAchGoUse), findsNothing);

    await store.savePage(testJournalEditor());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // 保存一页后仅 ach-first-journal 可领，按钮唯一。
    expect(find.text(l10n.journalAchClaim), findsOneWidget);
    expect(find.text(l10n.journalAchClaimed), findsNothing);
    await tester.tap(find.text(l10n.journalAchClaim));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(l10n.journalAchClaim), findsNothing);
    expect(find.text(l10n.journalAchClaimed), findsOneWidget);
    expect(find.text(l10n.journalAchGoUse), findsOneWidget);
    expect(container.read(journalClaimedCountProvider), 1);

    await tester.tap(find.text(l10n.journalAchGoUse));
    await tester.pump();
    expect(usedTargets, hasLength(1));
    expect(usedTargets.single.paper, isNull);
    expect(usedTargets.single.doodle, JournalDoodleKind.waxSeal);
    expect(tester.takeException(), isNull);

    // 若 ShadSonner 挂载了成功 Toast，等待其真实动画与展示期结束。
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
