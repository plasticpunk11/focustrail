import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/text_styles.dart';
import '../../../../domain/services/journal_achievement_defs.dart';
import '../../../../domain/services/journal_stats_aggregator.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/overlay/overlay_controller.dart';
import '../../controller/journal_achievements_controller.dart';
import 'holo_sticker_card.dart';
import 'journal_achievement_l10n.dart';
import 'journal_passport_l10n.dart';
import 'passport_palette.dart';
import 'passport_wall.dart';

/// 旅记 → 成就：单页可滚动贴纸拼贴墙。
///
/// 结构对应图 1 的贴纸墙：摘要头部 + 状态筛选 + 2-1 错落拼贴贴纸；
/// 点击贴纸经 `AchievementDetailOverlay` 进入全屏详情页，不再使用弹层。
class AchievementPassportView extends ConsumerStatefulWidget {
  const AchievementPassportView({super.key});

  @override
  ConsumerState<AchievementPassportView> createState() =>
      _AchievementPassportViewState();
}

class _AchievementPassportViewState
    extends ConsumerState<AchievementPassportView> {
  PassportFilter _filter = PassportFilter.all;

  void _openDetail(String achievementId) {
    ref
        .read(overlayControllerProvider.notifier)
        .open(AchievementDetailOverlay(achievementId: achievementId));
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
    final List<PassportWallItem> visible = filterPassportWallItems(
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
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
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
              if (visible.isEmpty)
                _EmptyFilter(
                  l10n: l10n,
                  onShowAll: () => setState(() => _filter = PassportFilter.all),
                )
              else
                _StickerCollage(
                  l10n: l10n,
                  items: visible,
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

/// 2-1 错落贴纸拼贴：每 3 枚一组，左右两枚错落 + 中间一枚居中叠压。
class _StickerCollage extends StatelessWidget {
  const _StickerCollage({
    required this.l10n,
    required this.items,
    required this.onOpen,
  });

  final AppLocalizations l10n;
  final List<PassportWallItem> items;
  final ValueChanged<String> onOpen;

  static const List<double> _tilts = <double>[
    -5.5,
    4.2,
    -2.8,
    5.8,
    -4.4,
    3.2,
    -6.0,
    4.8,
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double side = (width * 0.37).clamp(100.0, 148.0);
        final double center = (side * 1.12).clamp(112.0, 164.0);
        final List<Widget> children = <Widget>[];
        final List<List<PassportWallItem>> blocks = groupPassportCollage(items);
        double cursor = 0;
        int tiltIndex = 0;

        Widget sticker(PassportWallItem item, double size, double tiltDeg) =>
            _CollageSticker(
              l10n: l10n,
              item: item,
              size: size,
              tiltDeg: tiltDeg,
              onTap: () => onOpen(item.definition.id),
            );

        for (final List<PassportWallItem> block in blocks) {
          if (block.length == 1) {
            children.add(
              Positioned(
                left: (width - center) / 2,
                top: cursor + side * 0.16,
                child: sticker(
                  block[0],
                  center,
                  _tilts[tiltIndex % _tilts.length],
                ),
              ),
            );
            tiltIndex += 1;
            cursor += side * 0.16 + center + 10;
            continue;
          }
          final double leftSize = side * (0.95 + (tiltIndex % 2) * 0.05);
          final double rightSize = side * (1.0 - (tiltIndex % 2) * 0.05);
          children.add(
            Positioned(
              left: width * 0.02,
              top: cursor,
              child: sticker(
                block[0],
                leftSize,
                _tilts[tiltIndex % _tilts.length],
              ),
            ),
          );
          tiltIndex += 1;
          children.add(
            Positioned(
              left: width - rightSize - width * 0.02,
              top: cursor + side * 0.12,
              child: sticker(
                block[1],
                rightSize,
                _tilts[tiltIndex % _tilts.length],
              ),
            ),
          );
          tiltIndex += 1;
          double blockBottom = cursor + side * 0.12 + rightSize;
          if (block.length >= 3) {
            children.add(
              Positioned(
                left: (width - center) / 2,
                top: cursor + side * 0.76,
                child: sticker(
                  block[2],
                  center,
                  _tilts[tiltIndex % _tilts.length],
                ),
              ),
            );
            tiltIndex += 1;
            blockBottom = cursor + side * 0.76 + center;
          }
          cursor = blockBottom + 14;
        }

        return SizedBox(
          height: math.max(cursor, 0),
          child: Stack(clipBehavior: Clip.none, children: children),
        );
      },
    );
  }
}

class _CollageSticker extends StatelessWidget {
  const _CollageSticker({
    required this.l10n,
    required this.item,
    required this.size,
    required this.tiltDeg,
    required this.onTap,
  });

  final AppLocalizations l10n;
  final PassportWallItem item;
  final double size;
  final double tiltDeg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final JournalAchievementDefinition definition = item.definition;
    final String title = definition.title(l10n);
    return HoloStickerCard(
      key: ValueKey<String>('passport-sticker-${definition.id}'),
      assetPath: definition.stickerAssetPath,
      claimed: item.isClaimed,
      claimable: item.isClaimable,
      size: size,
      interactive: true,
      maxTilt: 16,
      showSparkles: item.isClaimable,
      tiltDeg: tiltDeg,
      semanticLabel: title,
      onTap: onTap,
    );
  }
}
