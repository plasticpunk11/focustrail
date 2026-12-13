import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/journal_models.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/services/journal_achievement_defs.dart';
import '../../../domain/services/journal_stats_aggregator.dart';

final Provider<JournalAchievementStats> journalAchievementStatsProvider =
    Provider<JournalAchievementStats>((ref) {
      final sessions =
          ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
      final treks = ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
      final routes =
          ref.watch(catalogProvider).valueOrNull?.routes ?? const <Route>[];
      final pages =
          ref.watch(journalPagesProvider).valueOrNull?.pages ??
          const <SavedJournalPage>[];
      final creative =
          ref.watch(journalCreativeStatsProvider).valueOrNull ??
          const JournalCreativeStats();
      return const JournalStatsAggregator().aggregate(
        sessions: sessions,
        treks: treks,
        routes: routes,
        pages: pages,
        creativeStats: creative,
      );
    });

final Provider<List<JournalAchievementEvaluation>>
journalAchievementEvaluationsProvider =
    Provider<List<JournalAchievementEvaluation>>((ref) {
      final stats = ref.watch(journalAchievementStatsProvider);
      final claimed =
          ref.watch(journalClaimedAchievementsProvider).valueOrNull ??
          const <String, DateTime>{};
      return <JournalAchievementEvaluation>[
        for (final JournalAchievementDefinition definition
            in kJournalAchievementDefinitions)
          definition.evaluate(stats, claimedAt: claimed[definition.id]),
      ];
    });

final Provider<int> journalClaimableCountProvider = Provider<int>((ref) {
  return ref
      .watch(journalAchievementEvaluationsProvider)
      .where((JournalAchievementEvaluation e) => e.canClaim)
      .length;
});

final Provider<int> journalClaimedCountProvider = Provider<int>((ref) {
  return ref
      .watch(journalAchievementEvaluationsProvider)
      .where((JournalAchievementEvaluation e) => e.claimed)
      .length;
});

final Provider<JournalAchievementActions> journalAchievementActionsProvider =
    Provider<JournalAchievementActions>(JournalAchievementActions.new);

class JournalAchievementActions {
  const JournalAchievementActions(this._ref);

  final Ref _ref;

  /// 写库前再次校验解锁与领取状态，防止绕过 UI 直接调用。
  Future<bool> claim(String id) async {
    final stats = _ref.read(journalAchievementStatsProvider);
    final claimed =
        _ref.read(journalClaimedAchievementsProvider).valueOrNull ??
        const <String, DateTime>{};
    if (!canClaimJournalAchievement(
      id: id,
      stats: stats,
      claimedAt: claimed[id],
    )) {
      return false;
    }
    return _ref.read(journalStoreProvider).claimAchievement(id);
  }
}
