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
    required this.onTapCell,
  });

  final ArchiveHeatmap heatmap;
  final ValueChanged<ArchiveHeatmapCell> onTapCell;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> weekdays = <String>[
      l10n.archiveWeekdayMondayShort,
      l10n.archiveWeekdayTuesdayShort,
      l10n.archiveWeekdayWednesdayShort,
      l10n.archiveWeekdayThursdayShort,
      l10n.archiveWeekdayFridayShort,
      l10n.archiveWeekdaySaturdayShort,
      l10n.archiveWeekdaySundayShort,
    ];
    return ArchiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ArchiveSectionHead(
            title: l10n.archiveHeatmapTitle,
            subtitle: l10n.archiveHeatmapSubtitle,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              const double gap = 4;
              const double weekdayWidth = 14;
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
                        for (int index = 0; index < 7; index += 1) ...<Widget>[
                          SizedBox(
                            height: cell,
                            child: Center(
                              child: Text(
                                weekdays[index],
                                style: AppTextStyles.sans(
                                  size: 10,
                                  color: tokens.inkMuted,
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
                                            heatmap.columns[week].first.dateKey,
                                          ),
                                    maxLines: 1,
                                    style: AppTextStyles.sans(
                                      size: 10,
                                      color: tokens.inkMuted,
                                    ),
                                  ),
                                ),
                              ),
                              if (week < weeks - 1) const SizedBox(width: gap),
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
                                            cell: heatmap.columns[week][day],
                                            tokens: tokens,
                                            onTap: onTapCell,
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
                style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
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
                style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
              ),
            ],
          ),
        ],
      ),
    );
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
    required this.tokens,
    required this.onTap,
  });

  final ArchiveHeatmapCell cell;
  final DesignTokens tokens;
  final ValueChanged<ArchiveHeatmapCell> onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String dateLabel = archiveDateLabel(context, cell.dateKey);
    final String? topTag = cell.topTagName;
    return Semantics(
      button: !cell.isFuture,
      enabled: !cell.isFuture,
      // 接入「当日最热标签」：此前 topTagName 全链路无消费方（A3-archive-01）。
      label: topTag == null || topTag.isEmpty
          ? l10n.archiveHeatCellSemantics(dateLabel, cell.minutes)
          : l10n.archiveHeatCellTagSemantics(dateLabel, cell.minutes, topTag),
      child: GestureDetector(
        key: ValueKey<String>('archive-heat-${cell.dateKey}'),
        behavior: HitTestBehavior.opaque,
        onTap: cell.isFuture ? null : () => onTap(cell),
        child: Opacity(
          opacity: cell.isFuture ? 0.4 : 1,
          child: Container(
            decoration: BoxDecoration(
              color: ArchiveHeatmapCard._heatColor(cell.level, tokens),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}
