import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../domain/models/journal_models.dart';
import '../../../../domain/services/journal_achievement_defs.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/journal_achievements_controller.dart';
import '../../controller/journal_studio_state.dart';
import '../journal_feedback.dart';
import 'holo_sticker_card.dart';
import 'journal_achievement_l10n.dart';

class AchievementPassportView extends ConsumerWidget {
  const AchievementPassportView({super.key, this.onUseReward});

  /// 由 Hub 提供：打开创作台并定位到对应纸张/图贴。
  final ValueChanged<JournalRewardTarget>? onUseReward;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final evaluations = ref.watch(journalAchievementEvaluationsProvider);
    final claimedCount = ref.watch(journalClaimedCountProvider);
    final rank = getTravelerRank(claimedCount);
    const domains = JournalAchievementDomain.values;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: <Widget>[
        _PassportHeader(
          rankTitle: journalTravelerRankTitle(l10n, rank.titleKey),
          code: rank.passportCode,
          claimed: claimedCount,
        ),
        const SizedBox(height: 16),
        for (final domain in domains) ...<Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Text(
              journalAchievementDomainLabel(l10n, domain),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          for (final definition in kJournalAchievementDefinitions.where(
            (d) => d.domain == domain,
          ))
            _AchievementCard(
              definition: definition,
              evaluation: evaluations.firstWhere((e) => e.id == definition.id),
              onUseReward: onUseReward,
            ),
        ],
      ],
    );
  }
}

class _PassportHeader extends StatelessWidget {
  const _PassportHeader({
    required this.rankTitle,
    required this.code,
    required this.claimed,
  });

  final String rankTitle;
  final String code;
  final int claimed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tokens.inkPrimary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            code,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 2,
              color: tokens.bgSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            rankTitle,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: tokens.bgSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$claimed / ${kJournalAchievementDefinitions.length}',
            style: TextStyle(fontSize: 12, color: tokens.bgSurface),
          ),
        ],
      ),
    );
  }
}

class _AchievementCard extends ConsumerWidget {
  const _AchievementCard({
    required this.definition,
    required this.evaluation,
    this.onUseReward,
  });

  final JournalAchievementDefinition definition;
  final JournalAchievementEvaluation evaluation;
  final ValueChanged<JournalRewardTarget>? onUseReward;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final bool locked = !evaluation.unlocked && !evaluation.claimed;
    return Opacity(
      opacity: locked ? 0.62 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.hairline),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            HoloStickerCard(
              assetPath: definition.stickerAssetPath,
              claimed: evaluation.claimed,
              claimable: evaluation.canClaim,
              semanticLabel: definition.title(l10n),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        definition.code,
                        style: TextStyle(
                          fontSize: 9,
                          letterSpacing: 1,
                          color: tokens.inkMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          definition.title(l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    definition.description(l10n),
                    style: TextStyle(fontSize: 11, color: tokens.inkSecondary),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      height: 4,
                      child: Stack(
                        children: <Widget>[
                          Positioned.fill(
                            child: ColoredBox(color: tokens.bgElevated),
                          ),
                          FractionallySizedBox(
                            widthFactor: evaluation.progress.clamp(0, 1),
                            child: ColoredBox(color: tokens.inkPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        l10n.journalAchProgress(
                          _number(evaluation.current),
                          evaluation.target,
                        ),
                        style: TextStyle(fontSize: 10, color: tokens.inkMuted),
                      ),
                      if (evaluation.canClaim)
                        AppButton(
                          label: l10n.journalAchClaim,
                          height: 48,
                          labelColor: tokens.ctaInk,
                          onPressed: () async {
                            final bool ok = await ref
                                .read(journalAchievementActionsProvider)
                                .claim(definition.id);
                            if (context.mounted && ok) {
                              showJournalFeedback(
                                context,
                                message: definition.title(l10n),
                              );
                            }
                          },
                        )
                      else if (evaluation.claimed) ...<Widget>[
                        Text(
                          l10n.journalAchClaimed,
                          style: TextStyle(
                            fontSize: 10,
                            color: tokens.inkSecondary,
                          ),
                        ),
                        if (_rewardTarget(definition) != null) ...<Widget>[
                          AppButton(
                            label: l10n.journalAchGoUse,
                            height: 48,
                            variant: AppButtonVariant.outline,
                            onPressed: () =>
                                onUseReward?.call(_rewardTarget(definition)!),
                          ),
                        ],
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _number(num value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
}

JournalRewardTarget? _rewardTarget(JournalAchievementDefinition definition) {
  final String? id = definition.rewardId;
  if (id == null) return null;
  if (definition.rewardType == JournalAchievementRewardType.paper) {
    final paper = JournalPaperStyle.values
        .where((JournalPaperStyle p) => p.wire == id)
        .firstOrNull;
    return paper == null ? null : JournalRewardTarget.paper(paper);
  }
  if (definition.rewardType == JournalAchievementRewardType.sticker) {
    const Map<String, JournalDoodleKind> stickerToDoodle =
        <String, JournalDoodleKind>{
          'st-daisy': JournalDoodleKind.daisy,
          'st-boarding-pass': JournalDoodleKind.boardingPass,
          'st-star-orbit': JournalDoodleKind.starOrbit,
          'st-post-pigeon': JournalDoodleKind.postPigeon,
          'st-wax-seal': JournalDoodleKind.waxSeal,
        };
    final doodle = stickerToDoodle[id];
    return doodle == null ? null : JournalRewardTarget.doodle(doodle);
  }
  return null;
}
