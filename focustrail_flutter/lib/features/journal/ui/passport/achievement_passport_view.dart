import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/text_styles.dart';
import '../../../../domain/services/journal_achievement_defs.dart';
import '../../../../domain/services/journal_stats_aggregator.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/journal_achievements_controller.dart';
import '../../controller/journal_studio_state.dart';
import 'holo_sticker_card.dart';
import 'journal_achievement_l10n.dart';
import 'journal_passport_l10n.dart';
import 'passport_palette.dart';
import 'passport_sticker_detail.dart';
import 'passport_wall.dart';

/// 旅记 → 成就：单页可滚动贴纸墙。
///
/// 结构对应源项目 `AchievementPassportView.tsx`：摘要头部 + 状态筛选 +
/// 按领域分组的 2 列贴纸网格 + 详情弹层；数据、领取校验与四语言沿用
/// FocusTrail 现有实现。
class AchievementPassportView extends ConsumerStatefulWidget {
  const AchievementPassportView({
    super.key,
    this.onUseReward,
    this.onGoToStudio,
  });

  /// 由 Hub 提供：打开创作台并定位到对应纸张/图贴。
  final ValueChanged<JournalRewardTarget>? onUseReward;

  /// 由 Hub 提供：进入创作台新建/继续手账。
  final VoidCallback? onGoToStudio;

  @override
  ConsumerState<AchievementPassportView> createState() =>
      _AchievementPassportViewState();
}

class _AchievementPassportViewState
    extends ConsumerState<AchievementPassportView> {
  PassportFilter _filter = PassportFilter.all;
  String? _recentClaimId;
  Timer? _recentTimer;

  @override
  void dispose() {
    _recentTimer?.cancel();
    super.dispose();
  }

  Future<void> _openDetail(String achievementId) async {
    await showPassportStickerDetail(
      context,
      achievementId: achievementId,
      onUseReward: widget.onUseReward,
      onGoToStudio: widget.onGoToStudio,
      onJustClaimed: _markJustClaimed,
    );
  }

  void _markJustClaimed(String achievementId) {
    if (!mounted) return;
    setState(() => _recentClaimId = achievementId);
    _recentTimer?.cancel();
    _recentTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _recentClaimId = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<PassportWallItem> items = buildPassportWallItems(
      ref.watch(journalAchievementEvaluationsProvider),
    );
    final JournalAchievementStats stats = ref.watch(
      journalAchievementStatsProvider,
    );
    final int claimedCount = items
        .where((PassportWallItem item) => item.isClaimed)
        .length;
    final int claimableCount = items
        .where((PassportWallItem item) => item.isClaimable)
        .length;
    final int lockedCount = items
        .where((PassportWallItem item) => item.isLocked)
        .length;
    final JournalTravelerRank rank = getTravelerRank(claimedCount);
    final List<PassportDomainGroup> groups = groupPassportWallItems(
      items,
      _filter,
    );
    final int total = items.length;
    final double progress = total == 0 ? 0 : claimedCount / total;

    return DefaultTextStyle.merge(
      style: TextStyle(
        fontFamily: PassportFonts.sans,
        fontFamilyFallback: AppFonts.sansCjkFallback,
      ),
      child: ColoredBox(
        key: const ValueKey<String>('journal-passport-canvas'),
        color: PassportPalette.canvas,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _WallHeader(
                l10n: l10n,
                rankTitle: journalTravelerRankTitle(l10n, rank.titleKey),
                claimedCount: claimedCount,
                total: total,
                statsLine: l10n.journalPassportStatsCompact(
                  _focusHours(stats),
                  journalPassportNumber(stats.walkedKm),
                  stats.savedPageCount,
                ),
                progress: progress.clamp(0.0, 1.0),
                filter: _filter,
                claimableCount: claimableCount,
                lockedCount: lockedCount,
                onFilter: (PassportFilter filter) =>
                    setState(() => _filter = filter),
              ),
              if (groups.isEmpty)
                _EmptyFilter(
                  l10n: l10n,
                  onShowAll: () => setState(() => _filter = PassportFilter.all),
                )
              else
                for (final PassportDomainGroup group in groups)
                  _DomainSection(
                    l10n: l10n,
                    group: group,
                    recentClaimId: _recentClaimId,
                    onOpen: _openDetail,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  String _focusHours(JournalAchievementStats stats) =>
      (stats.effectiveMinutesTotal / 60).toStringAsFixed(1);
}

class _WallHeader extends StatelessWidget {
  const _WallHeader({
    required this.l10n,
    required this.rankTitle,
    required this.claimedCount,
    required this.total,
    required this.statsLine,
    required this.progress,
    required this.filter,
    required this.claimableCount,
    required this.lockedCount,
    required this.onFilter,
  });

  final AppLocalizations l10n;
  final String rankTitle;
  final int claimedCount;
  final int total;
  final String statsLine;
  final double progress;
  final PassportFilter filter;
  final int claimableCount;
  final int lockedCount;
  final ValueChanged<PassportFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(bottom: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE6E2D9))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        rankTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: PassportFonts.literary,
                          fontFamilyFallback: AppFonts.serifCjkFallback,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: PassportPalette.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$claimedCount/$total',
                      style: TextStyle(
                        fontFamily: PassportFonts.sans,
                        fontFamilyFallback: AppFonts.sansCjkFallback,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PassportPalette.accent,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  statsLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: PassportFonts.sans,
                    fontFamilyFallback: AppFonts.sansCjkFallback,
                    fontSize: 11,
                    color: const Color(0xFF6B6D66),
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 4,
              child: Stack(
                children: <Widget>[
                  const Positioned.fill(
                    child: ColoredBox(color: Color(0xFFE6E2D9)),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: const ColoredBox(color: PassportPalette.deepGreen),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _FilterTabs(
            l10n: l10n,
            filter: filter,
            total: total,
            claimableCount: claimableCount,
            claimedCount: claimedCount,
            lockedCount: lockedCount,
            onFilter: onFilter,
          ),
        ],
      ),
    );
  }
}

class _FilterTabs extends StatelessWidget {
  const _FilterTabs({
    required this.l10n,
    required this.filter,
    required this.total,
    required this.claimableCount,
    required this.claimedCount,
    required this.lockedCount,
    required this.onFilter,
  });

  final AppLocalizations l10n;
  final PassportFilter filter;
  final int total;
  final int claimableCount;
  final int claimedCount;
  final int lockedCount;
  final ValueChanged<PassportFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final List<({PassportFilter id, String label, bool highlight})> tabs =
        <({PassportFilter id, String label, bool highlight})>[
          (
            id: PassportFilter.all,
            label: l10n.journalPassportFilterAll(total),
            highlight: false,
          ),
          (
            id: PassportFilter.claimable,
            label: l10n.journalPassportFilterClaimable(claimableCount),
            highlight: claimableCount > 0,
          ),
          (
            id: PassportFilter.claimed,
            label: l10n.journalPassportFilterClaimed(claimedCount),
            highlight: false,
          ),
          (
            id: PassportFilter.locked,
            label: l10n.journalPassportFilterLocked(lockedCount),
            highlight: false,
          ),
        ];
    return Semantics(
      label: l10n.journalPassportFilterAria,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: const Color(0xFFEDE9E0),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: <Widget>[
            for (final tab in tabs)
              Expanded(
                child: _FilterTab(
                  label: tab.label,
                  active: filter == tab.id,
                  highlight: tab.highlight,
                  onTap: () => onFilter(tab.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.active,
    required this.highlight,
    required this.onTap,
  });

  final String label;
  final bool active;
  final bool highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = active
        ? PassportPalette.ink
        : highlight
        ? PassportPalette.accent
        : const Color(0xFF666861);
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFFFFFFF) : const Color(0x00000000),
            borderRadius: BorderRadius.circular(6),
            boxShadow: active
                ? const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: PassportFonts.sans,
              fontFamilyFallback: AppFonts.sansCjkFallback,
              fontSize: 11,
              fontWeight: active || highlight
                  ? FontWeight.w600
                  : FontWeight.w500,
              color: color,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyFilter extends StatelessWidget {
  const _EmptyFilter({required this.l10n, required this.onShowAll});

  final AppLocalizations l10n;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: <Widget>[
          Text(
            l10n.journalPassportEmptyFilter,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: PassportFonts.sans,
              fontFamilyFallback: AppFonts.sansCjkFallback,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B6D66),
            ),
          ),
          const SizedBox(height: 10),
          Semantics(
            button: true,
            label: l10n.journalPassportShowAll,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onShowAll,
              child: Container(
                constraints: const BoxConstraints(minHeight: 36),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  border: Border.all(color: const Color(0xFFDDD8CE)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.journalPassportShowAll,
                  style: TextStyle(
                    fontFamily: PassportFonts.sans,
                    fontFamilyFallback: AppFonts.sansCjkFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: PassportPalette.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DomainSection extends StatelessWidget {
  const _DomainSection({
    required this.l10n,
    required this.group,
    required this.recentClaimId,
    required this.onOpen,
  });

  final AppLocalizations l10n;
  final PassportDomainGroup group;
  final String? recentClaimId;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.only(bottom: 4),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFE7E2D8))),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: Text(
                    journalAchievementDomainLabel(l10n, group.domain),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: PassportFonts.literary,
                      fontFamilyFallback: AppFonts.serifCjkFallback,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: PassportPalette.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${group.claimedCount}/${group.totalCount}',
                  style: TextStyle(
                    fontFamily: PassportFonts.sans,
                    fontFamilyFallback: AppFonts.sansCjkFallback,
                    fontSize: 11,
                    color: const Color(0xFF7A7C74),
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double cellWidth = (constraints.maxWidth - 12) / 2 - 0.5;
              return Wrap(
                spacing: 12,
                runSpacing: 16,
                children: <Widget>[
                  for (int i = 0; i < group.items.length; i += 1)
                    SizedBox(
                      width: cellWidth,
                      child: _StickerCell(
                        l10n: l10n,
                        item: group.items[i],
                        tiltDeg:
                            kPassportStickerTilts[i %
                                kPassportStickerTilts.length],
                        justClaimed:
                            recentClaimId == group.items[i].definition.id,
                        onTap: () => onOpen(group.items[i].definition.id),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StickerCell extends StatelessWidget {
  const _StickerCell({
    required this.l10n,
    required this.item,
    required this.tiltDeg,
    required this.justClaimed,
    required this.onTap,
  });

  final AppLocalizations l10n;
  final PassportWallItem item;
  final double tiltDeg;
  final bool justClaimed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final JournalAchievementDefinition definition = item.definition;
    final bool isClaimable = item.isClaimable;
    final bool isClaimed = item.isClaimed;
    final String title = definition.title(l10n);
    final ({String label, String desc})? reward = journalPassportRewardCopy(
      l10n,
      definition.rewardId,
    );
    final Color nameColor = isClaimed
        ? PassportPalette.ink
        : isClaimable
        ? PassportPalette.accent
        : const Color(0xFF6D6F68);
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          decoration: BoxDecoration(
            color: isClaimable
                ? const Color(0xFFFDF4F3)
                : const Color(0x00000000),
            borderRadius: BorderRadius.circular(12),
            border: isClaimable
                ? Border.all(color: const Color(0x40C83E37))
                : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ExcludeSemantics(
                    child: HoloStickerCard(
                      assetPath: definition.stickerAssetPath,
                      claimed: isClaimed,
                      claimable: isClaimable,
                      size: 114,
                      interactive: true,
                      maxTilt: 14,
                      showSparkles: isClaimable,
                      tiltDeg: tiltDeg,
                      justClaimed: justClaimed,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: PassportFonts.literary,
                      fontFamilyFallback: AppFonts.serifCjkFallback,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                      color: nameColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (isClaimable)
                    Text(
                      l10n.journalPassportTapToReveal,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: PassportFonts.sans,
                        fontFamilyFallback: AppFonts.sansCjkFallback,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: PassportPalette.accent,
                      ),
                    )
                  else if (isClaimed)
                    Text(
                      l10n.journalPassportCollected,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: PassportFonts.sans,
                        fontFamilyFallback: AppFonts.sansCjkFallback,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: PassportPalette.deepGreen,
                      ),
                    )
                  else
                    _LockedProgress(evaluation: item.evaluation),
                ],
              ),
              if (definition.hasReward && reward != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Semantics(
                    tooltip: reward.label,
                    child: const AppIcon(
                      KubaiDuotoneIcon(KubaiDuotoneIcons.gift),
                      size: 14,
                      color: Color(0xB39E5B24),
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

class _LockedProgress extends StatelessWidget {
  const _LockedProgress({required this.evaluation});

  final JournalAchievementEvaluation evaluation;

  @override
  Widget build(BuildContext context) {
    final String current = journalPassportNumber(evaluation.current);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          '$current/${evaluation.target}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: PassportFonts.sans,
            fontFamilyFallback: AppFonts.sansCjkFallback,
            fontSize: 10,
            height: 1.0,
            color: const Color(0xFF8A8880),
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            width: 56,
            height: 4,
            child: Stack(
              children: <Widget>[
                const Positioned.fill(
                  child: ColoredBox(color: Color(0xFFE5E0D5)),
                ),
                FractionallySizedBox(
                  widthFactor: evaluation.progress.clamp(0.0, 1.0),
                  child: const ColoredBox(color: Color(0xA6395A4F)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
