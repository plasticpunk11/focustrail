import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';
import 'archive_card.dart';

class ArchiveHeatmapCard extends StatelessWidget {
  const ArchiveHeatmapCard({
    super.key,
    required this.heatmap,
    required this.window,
    required this.selectedHeatDayKey,
    required this.filteredTagName,
    required this.onSelectCell,
    required this.onOpenDayRecords,
  });

  final ArchiveHeatmap heatmap;
  final ArchiveRangeWindow window;
  final String? selectedHeatDayKey;
  final String? filteredTagName;
  final ValueChanged<ArchiveHeatmapCell> onSelectCell;
  final ValueChanged<ArchiveHeatmapCell> onOpenDayRecords;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> weekdays = <String>[
      l10n.archiveWeekdayMondayFull,
      l10n.archiveWeekdayTuesdayFull,
      l10n.archiveWeekdayWednesdayFull,
      l10n.archiveWeekdayThursdayFull,
      l10n.archiveWeekdayFridayFull,
      l10n.archiveWeekdaySaturdayFull,
      l10n.archiveWeekdaySundayFull,
    ];
    final String baseSubtitle = window.isCurrent
        ? l10n.archiveHeatmapSubtitle
        : l10n.archiveHeatmapSubtitleUntil(
            archiveDateMedium(l10n, window.heatmapAnchorDate),
          );
    final String subtitle = filteredTagName == null
        ? baseSubtitle
        : '${l10n.archiveHeatmapFilteredPrefix(filteredTagName!)}$baseSubtitle';
    final ArchiveHeatmapCell? selectedCell = _findCell(
      heatmap,
      selectedHeatDayKey,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ArchiveSectionHead(
          title: l10n.archiveHeatmapSectionTitle,
          subtitle: l10n.archiveHeatmapSectionSubtitle,
        ),
        const SizedBox(height: 10),
        ArchiveCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ArchiveSectionHead(
                title: l10n.archiveHeatmapTitle,
                subtitle: subtitle,
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  const double gap = 4;
                  const double weekdayWidth = 20;
                  const double weekdayGap = 8;
                  final int weeks = heatmap.columns.length;
                  final double gridWidth =
                      constraints.maxWidth - weekdayWidth - weekdayGap;
                  final double cell = (gridWidth - gap * (weeks - 1)) / weeks;
                  final double gridHeight = cell * 7 + gap * 6;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SizedBox(
                        width: weekdayWidth,
                        height: gridHeight,
                        child: Column(
                          children: <Widget>[
                            for (
                              int index = 0;
                              index < 7;
                              index += 1
                            ) ...<Widget>[
                              SizedBox(
                                height: cell,
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      weekdays[index],
                                      style: AppTextStyles.sans(
                                        size: 10,
                                        color: tokens.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (index < 6) const SizedBox(height: gap),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: weekdayGap),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                for (
                                  int week = 0;
                                  week < weeks;
                                  week += 1
                                ) ...<Widget>[
                                  Expanded(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        heatmap.monthKeys[week].isEmpty
                                            ? ''
                                            : archiveMonthLabel(
                                                l10n,
                                                heatmap
                                                    .columns[week]
                                                    .first
                                                    .dateKey,
                                              ),
                                        maxLines: 1,
                                        style: AppTextStyles.sans(
                                          size: 10,
                                          color: tokens.textMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (week < weeks - 1)
                                    const SizedBox(width: gap),
                                ],
                              ],
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: gridHeight,
                              child: Row(
                                children: <Widget>[
                                  for (
                                    int week = 0;
                                    week < weeks;
                                    week += 1
                                  ) ...<Widget>[
                                    Expanded(
                                      child: Column(
                                        children: <Widget>[
                                          for (
                                            int day = 0;
                                            day < 7;
                                            day += 1
                                          ) ...<Widget>[
                                            SizedBox(
                                              height: cell,
                                              child: _HeatCell(
                                                cell:
                                                    heatmap.columns[week][day],
                                                selected:
                                                    heatmap
                                                        .columns[week][day]
                                                        .dateKey ==
                                                    selectedHeatDayKey,
                                                tokens: tokens,
                                                onTap: onSelectCell,
                                              ),
                                            ),
                                            if (day < 6)
                                              const SizedBox(height: gap),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (week < weeks - 1)
                                      const SizedBox(width: gap),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Text(
                    l10n.archiveLess,
                    style: AppTextStyles.sans(
                      size: 11,
                      color: tokens.textMuted,
                    ),
                  ),
                  const SizedBox(width: 4),
                  for (int level = 0; level <= 4; level += 1) ...<Widget>[
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _heatColor(level, tokens),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    if (level < 4) const SizedBox(width: 4),
                  ],
                  const SizedBox(width: 4),
                  Text(
                    l10n.archiveMore,
                    style: AppTextStyles.sans(
                      size: 11,
                      color: tokens.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(height: 1, color: tokens.hairline),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: selectedCell == null
                        ? Text(
                            l10n.archiveHeatmapDetailNoRecords,
                            style: AppTextStyles.sans(
                              size: 12,
                              color: tokens.inkSecondary,
                            ),
                          )
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              selectedCell.minutes == 0
                                  ? '${archiveDateLabel(context, selectedCell.dateKey)} · ${l10n.archiveHeatmapDetailNoRecords}'
                                  : l10n.archiveHeatmapDetail(
                                      archiveDateLabel(
                                        context,
                                        selectedCell.dateKey,
                                      ),
                                      selectedCell.minutes,
                                      selectedCell.sessionsCount,
                                    ),
                              maxLines: 1,
                              style: AppTextStyles.sans(
                                size: 12,
                                color: tokens.inkSecondary,
                              ),
                            ),
                          ),
                  ),
                  if (selectedCell != null) ...<Widget>[
                    const SizedBox(width: 8),
                    Semantics(
                      button: true,
                      label: l10n.archiveHeatmapViewDayRecords,
                      child: GestureDetector(
                        key: const ValueKey<String>(
                          'archive-heat-view-records',
                        ),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onOpenDayRecords(selectedCell),
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: tokens.bgElevated,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            l10n.archiveHeatmapViewDayRecords,
                            style: AppTextStyles.sans(
                              size: 12,
                              weight: FontWeight.w600,
                              color: tokens.inkPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static ArchiveHeatmapCell? _findCell(
    ArchiveHeatmap heatmap,
    String? dateKey,
  ) {
    if (dateKey == null) return null;
    for (final List<ArchiveHeatmapCell> column in heatmap.columns) {
      for (final ArchiveHeatmapCell cell in column) {
        if (cell.dateKey == dateKey) return cell;
      }
    }
    return null;
  }

  static Color _heatColor(int level, DesignTokens tokens) {
    switch (level) {
      case 1:
        return tokens.inkPrimary.withValues(alpha: 0.18);
      case 2:
        return tokens.inkPrimary.withValues(alpha: 0.38);
      case 3:
        return tokens.inkPrimary.withValues(alpha: 0.62);
      case 4:
        return tokens.inkPrimary;
      default:
        return tokens.bgElevated;
    }
  }
}

class _HeatCell extends StatelessWidget {
  const _HeatCell({
    required this.cell,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final ArchiveHeatmapCell cell;
  final bool selected;
  final DesignTokens tokens;
  final ValueChanged<ArchiveHeatmapCell> onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String dateLabel = archiveDateLabel(context, cell.dateKey);
    final String? topTagId = cell.topTagId;
    final String semantics = cell.isDisabled
        ? l10n.archiveHeatCellDisabledSemantics(dateLabel)
        : (topTagId == null || topTagId.isEmpty
              ? l10n.archiveHeatCellSemantics(dateLabel, cell.minutes)
              : l10n.archiveHeatCellTagSemantics(
                  dateLabel,
                  cell.minutes,
                  archiveTagName(l10n, topTagId, ''),
                ));
    return Semantics(
      button: !cell.isDisabled,
      enabled: !cell.isDisabled,
      selected: selected,
      label: semantics,
      child: GestureDetector(
        key: ValueKey<String>('archive-heat-${cell.dateKey}'),
        behavior: HitTestBehavior.opaque,
        onTap: cell.isDisabled ? null : () => onTap(cell),
        child: Opacity(
          opacity: cell.isDisabled ? 0.35 : 1,
          child: Container(
            decoration: BoxDecoration(
              color: ArchiveHeatmapCard._heatColor(cell.level, tokens),
              borderRadius: BorderRadius.circular(4),
              border: selected
                  ? Border.all(color: tokens.inkPrimary, width: 2)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
