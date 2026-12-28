import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../domain/services/journal_achievement_defs.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/journal_achievements_controller.dart';
import '../../controller/journal_studio_state.dart';
import '../journal_feedback.dart';
import 'holo_sticker_card.dart';
import 'journal_achievement_l10n.dart';
import 'journal_passport_l10n.dart';
import 'passport_palette.dart';
import 'passport_paper.dart';

/// 打开单枚贴纸详情；领取与奖励回调仍由宿主页统一处理。
Future<void> showPassportStickerDetail(
  BuildContext context, {
  required String achievementId,
  ValueChanged<JournalRewardTarget>? onUseReward,
  VoidCallback? onGoToStudio,
  ValueChanged<String>? onJustClaimed,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: l10n.journalPassportCloseDetail,
    barrierColor: PassportPalette.scrim,
    transitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200),
    pageBuilder: (BuildContext context, _, _) => PassportStickerDetail(
      achievementId: achievementId,
      onUseReward: onUseReward,
      onGoToStudio: onGoToStudio,
      onJustClaimed: onJustClaimed,
    ),
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
          Widget child,
        ) {
          if (reduceMotion) return child;
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
              child: child,
            ),
          );
        },
  );
}

class PassportStickerDetail extends ConsumerStatefulWidget {
  const PassportStickerDetail({
    super.key,
    required this.achievementId,
    this.onUseReward,
    this.onGoToStudio,
    this.onJustClaimed,
  });

  final String achievementId;
  final ValueChanged<JournalRewardTarget>? onUseReward;
  final VoidCallback? onGoToStudio;
  final ValueChanged<String>? onJustClaimed;

  @override
  ConsumerState<PassportStickerDetail> createState() =>
      _PassportStickerDetailState();
}

class _PassportStickerDetailState extends ConsumerState<PassportStickerDetail> {
  Timer? _claimTimer;
  bool _justClaimed = false;

  @override
  void dispose() {
    _claimTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final JournalAchievementDefinition? definition =
        journalAchievementDefinitionById(widget.achievementId);
    if (definition == null) return const SizedBox.shrink();
    final List<JournalAchievementEvaluation> evaluations = ref.watch(
      journalAchievementEvaluationsProvider,
    );
    final JournalAchievementEvaluation? evaluation = evaluations
        .where((JournalAchievementEvaluation e) => e.id == definition.id)
        .firstOrNull;
    if (evaluation == null) return const SizedBox.shrink();

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 336,
              maxHeight: MediaQuery.sizeOf(context).height * 0.92,
            ),
            child: PassportPaper(
              style: PassportPaperStyle.creamDots,
              borderRadius: 20,
              child: Stack(
                children: <Widget>[
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    child: _Body(
                      definition: definition,
                      evaluation: evaluation,
                      justClaimed: _justClaimed,
                      onClaim: _claim,
                      onUseReward: _useReward,
                      onGoToStudio: _goToStudio,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: AppIconButton(
                      icon: const KubaiLineIcon(KubaiLineIcons.x),
                      label: l10n.journalPassportCloseDetail,
                      hitSize: 48,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _claim() async {
    final JournalAchievementDefinition? definition =
        journalAchievementDefinitionById(widget.achievementId);
    if (definition == null) return;
    final bool ok = await ref
        .read(journalAchievementActionsProvider)
        .claim(definition.id);
    if (!mounted || !ok) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _justClaimed = true);
    widget.onJustClaimed?.call(definition.id);
    _claimTimer?.cancel();
    _claimTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _justClaimed = false);
    });
    showJournalFeedback(
      context,
      message: l10n.journalPassportClaimSuccess(definition.title(l10n)),
    );
  }

  void _useReward() {
    final JournalAchievementDefinition? definition =
        journalAchievementDefinitionById(widget.achievementId);
    if (definition == null) return;
    final JournalRewardTarget? target = journalPassportRewardTarget(definition);
    if (target == null) return;
    Navigator.of(context).pop();
    widget.onUseReward?.call(target);
  }

  void _goToStudio() {
    Navigator.of(context).pop();
    widget.onGoToStudio?.call();
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.definition,
    required this.evaluation,
    required this.justClaimed,
    required this.onClaim,
    required this.onUseReward,
    required this.onGoToStudio,
  });

  final JournalAchievementDefinition definition;
  final JournalAchievementEvaluation evaluation;
  final bool justClaimed;
  final VoidCallback onClaim;
  final VoidCallback onUseReward;
  final VoidCallback onGoToStudio;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String unit = journalPassportUnitLabel(l10n, definition.unit);
    final ({String label, String desc})? reward = journalPassportRewardCopy(
      l10n,
      definition.rewardId,
    );
    final bool locked = !evaluation.unlocked && !evaluation.claimed;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: HoloStickerCard(
            assetPath: definition.stickerAssetPath,
            claimed: evaluation.claimed,
            claimable: evaluation.canClaim,
            size: 172,
            maxTilt: 19,
            justClaimed: justClaimed,
            semanticLabel: definition.title(l10n),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${definition.code} · ${journalAchievementDomainLabel(l10n, definition.domain)}'
          ' · ${journalPassportRhythmLabel(l10n, definition.rhythm)}',
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: PassportFonts.sans,
            fontFamilyFallback: AppFonts.sansCjkFallback,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
            color: const Color(0xFF7D796F),
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          definition.title(l10n),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: PassportFonts.literary,
            fontFamilyFallback: AppFonts.serifCjkFallback,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: PassportPalette.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          definition.description(l10n),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: PassportFonts.sans,
            fontFamilyFallback: AppFonts.sansCjkFallback,
            fontSize: 12.5,
            height: 1.45,
            color: PassportPalette.inkSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.journalPassportDetailProgress(
            journalPassportNumber(evaluation.current),
            evaluation.target,
            unit,
          ),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: PassportFonts.sans,
            fontFamilyFallback: AppFonts.sansCjkFallback,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF6C6A62),
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        if (evaluation.claimed && evaluation.claimedAt != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              l10n.journalPassportClaimedOn(
                journalPassportDate(evaluation.claimedAt!),
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: PassportFonts.sans,
                fontFamilyFallback: AppFonts.sansCjkFallback,
                fontSize: 10.5,
                color: const Color(0xFF807C71),
              ),
            ),
          ),
        if (locked) ...<Widget>[
          const SizedBox(height: 6),
          SizedBox(
            width: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 6,
                child: Stack(
                  children: <Widget>[
                    const Positioned.fill(
                      child: ColoredBox(color: Color(0xFFE8E2D4)),
                    ),
                    FractionallySizedBox(
                      widthFactor: evaluation.progress.clamp(0, 1),
                      child: const ColoredBox(color: Color(0xB3395A4F)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        if (reward != null) ...<Widget>[
          const SizedBox(height: 12),
          _RewardSpecimen(
            rewardId: definition.rewardId,
            rewardType: definition.rewardType,
            label: reward.label,
            desc: reward.desc,
            unlocked: evaluation.claimed,
          ),
        ],
        const SizedBox(height: 14),
        if (evaluation.canClaim)
          PassportDetailButton(
            label: l10n.journalPassportClaimReveal,
            icon: const KubaiLineIcon(KubaiLineIcons.stamp),
            primary: true,
            onPressed: onClaim,
          )
        else if (evaluation.claimed && definition.hasReward)
          PassportDetailButton(
            label: l10n.journalPassportUseReward,
            icon: const KubaiLineIcon(KubaiLineIcons.check),
            onPressed: onUseReward,
          )
        else if (locked)
          PassportDetailButton(
            label: l10n.journalPassportGoJournal,
            icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.lock),
            onPressed: onGoToStudio,
          ),
      ],
    );
  }
}

class _RewardSpecimen extends StatelessWidget {
  const _RewardSpecimen({
    required this.rewardId,
    required this.rewardType,
    required this.label,
    required this.desc,
    required this.unlocked,
  });

  final String? rewardId;
  final JournalAchievementRewardType? rewardType;
  final String label;
  final String desc;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isPaper = rewardType == JournalAchievementRewardType.paper;
    return Opacity(
      opacity: unlocked ? 1 : 0.65,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xE6FCFBF7),
          border: Border.all(
            color: const Color(0xFFD8D0BE),
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isPaper
                    ? _paperColor(rewardId)
                    : PassportPalette.paperSurface,
                border: Border.all(color: const Color(0xFFE2DDD0)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: isPaper
                  ? Text(
                      l10n.journalPassportRewardPaper,
                      style: TextStyle(
                        fontFamily: PassportFonts.sans,
                        fontFamilyFallback: AppFonts.sansCjkFallback,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: _paperTextColor(rewardId),
                      ),
                    )
                  : const PassportDoodle(
                      kind: PassportDoodleKind.spark,
                      color: PassportPalette.accent,
                      size: 26,
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.journalPassportRewardTitle(label),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: PassportFonts.sans,
                      fontFamilyFallback: AppFonts.sansCjkFallback,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PassportPalette.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: PassportFonts.sans,
                      fontFamilyFallback: AppFonts.sansCjkFallback,
                      fontSize: 10.5,
                      height: 1.35,
                      color: const Color(0xFF747168),
                    ),
                  ),
                  if (!isPaper)
                    Text(
                      l10n.journalPassportRewardSticker,
                      style: TextStyle(
                        fontFamily: PassportFonts.sans,
                        fontFamilyFallback: AppFonts.sansCjkFallback,
                        fontSize: 9,
                        color: const Color(0xFF9A9488),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _paperColor(String? id) => switch (id) {
    'parchment-map' => const Color(0xFFEFE2C6),
    'cyanotype-star' => const Color(0xFF1B3148),
    'sakura-letter' => const Color(0xFFFBF0EF),
    _ => const Color(0xFFEFE2C6),
  };

  Color _paperTextColor(String? id) => id == 'cyanotype-star'
      ? const Color(0xFFF2EFE8)
      : const Color(0xFF3D3B35);
}

class PassportDetailButton extends StatelessWidget {
  const PassportDetailButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
    this.busy = false,
  });

  final String label;
  final Widget icon;
  final VoidCallback? onPressed;
  final bool primary;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !busy;
    final Color foreground = primary
        ? const Color(0xFFFFFFFF)
        : PassportPalette.deepGreen;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onPressed : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: primary ? PassportPalette.accent : const Color(0xFFFFFFFF),
            border: Border.all(
              color: primary ? PassportPalette.accent : const Color(0xFFDDD6C6),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AppIcon(icon, size: 15, color: foreground),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: PassportFonts.sans,
                    fontFamilyFallback: AppFonts.sansCjkFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
