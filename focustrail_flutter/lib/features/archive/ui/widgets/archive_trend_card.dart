import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';
import 'archive_card.dart';

class ArchiveTrendCard extends StatelessWidget {
  const ArchiveTrendCard({
    super.key,
    required this.items,
    required this.maxMinutes,
    required this.window,
    required this.selectedBarKey,
    required this.onSelectBar,
  });

  final List<ArchiveTrendItem> items;
  final int maxMinutes;
  final ArchiveRangeWindow window;
  final String? selectedBarKey;
  final ValueChanged<String> onSelectBar;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Duration motion = _motion(context);
    final ArchiveTrendItem? selected = _selected(items, selectedBarKey);
    final ArchiveTrendItem? peak = _peak(items);
    final String meta = _meta(l10n, selected, peak);
    final Set<int> axisIndices = _axisIndices(items.length);
    final bool dense = items.length > 12;
    final int? peakKey = peak?.minutes != null && peak!.minutes > 0
        ? items.indexOf(peak)
        : null;
    final double radius = dense ? 4 : 6;

    return ArchiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ArchiveSectionHead(
            title: l10n.archiveTrendTitle,
            subtitle: archiveRangeLabel(context, window),
            trailing: AppIcon(
              const KubaiDuotoneIcon(KubaiDuotoneIcons.chartBar),
              size: 17,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                meta,
                maxLines: 1,
                style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 168,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (int index = 0; index < items.length; index += 1)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: dense ? 1 : 3,
                            ),
                            child: _TrendBar(
                              item: items[index],
                              maxMinutes: maxMinutes,
                              highlighted:
                                  items[index].key == selectedBarKey ||
                                  index == peakKey,
                              selected: items[index].key == selectedBarKey,
                              showValue:
                                  items[index].key == selectedBarKey ||
                                  index == peakKey,
                              axisLabel: axisIndices.contains(index)
                                  ? archiveTrendAxisLabel(
                                      l10n,
                                      items[index],
                                      window.today,
                                    )
                                  : '',
                              today: window.today,
                              radius: radius,
                              tokens: tokens,
                              motion: motion,
                              onTap: () => onSelectBar(items[index].key),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(height: 1, color: tokens.hairline),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static ArchiveTrendItem? _selected(
    List<ArchiveTrendItem> items,
    String? key,
  ) {
    if (key == null) return null;
    for (final ArchiveTrendItem item in items) {
      if (item.key == key) return item;
    }
    return null;
  }

  static ArchiveTrendItem? _peak(List<ArchiveTrendItem> items) {
    ArchiveTrendItem? peak;
    for (final ArchiveTrendItem item in items) {
      if (item.minutes > (peak?.minutes ?? 0)) peak = item;
    }
    return peak != null && peak.minutes > 0 ? peak : null;
  }

  String _meta(
    AppLocalizations l10n,
    ArchiveTrendItem? selected,
    ArchiveTrendItem? peak,
  ) {
    if (selected != null) {
      return l10n.archiveTrendMetaSelected(
        archiveFullBucketLabel(l10n, selected, window.today),
        selected.minutes,
        selected.sessionsCount,
      );
    }
    if (peak == null) return l10n.archiveNoData;
    final String label = archiveFullBucketLabel(l10n, peak, window.today);
    if (window.isCurrent && window.period == ArchivePeriod.week) {
      return l10n.archiveTrendMetaPeakWeek(label, peak.minutes);
    }
    if (window.isCurrent && window.period == ArchivePeriod.month) {
      return l10n.archiveTrendMetaPeakMonth(label, peak.minutes);
    }
    return l10n.archiveTrendMetaPeak(label, peak.minutes);
  }

  /// 桶数 > 8 时最多 6 个刻度（首尾 + 等距取整），其余只画柱不标轴文。
  static Set<int> _axisIndices(int count) {
    if (count == 24) return const <int>{0, 6, 12, 18, 23};
    if (count <= 8) return <int>{for (int i = 0; i < count; i += 1) i};
    final Set<int> indices = <int>{0, count - 1};
    const int maxTicks = 6;
    for (int tick = 1; tick < maxTicks - 1; tick += 1) {
      indices.add((tick * (count - 1) / (maxTicks - 1)).round());
    }
    return indices;
  }

  static Duration _motion(BuildContext context) {
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    return media != null && media.disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);
  }
}

class _TrendBar extends StatelessWidget {
  const _TrendBar({
    required this.item,
    required this.maxMinutes,
    required this.highlighted,
    required this.selected,
    required this.showValue,
    required this.axisLabel,
    required this.today,
    required this.radius,
    required this.tokens,
    required this.motion,
    required this.onTap,
  });

  final ArchiveTrendItem item;
  final int maxMinutes;
  final bool highlighted;
  final bool selected;
  final bool showValue;
  final String axisLabel;
  final DateTime today;
  final double radius;
  final DesignTokens tokens;
  final Duration motion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double pct = item.minutes <= 0
        ? 0.02
        : (item.minutes / maxMinutes).clamp(0.08, 1.0);
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.archiveTrendMetaSelected(
        archiveFullBucketLabel(l10n, item, today),
        item.minutes,
        item.sessionsCount,
      ),
      child: GestureDetector(
        key: ValueKey<String>('archive-trend-${item.key}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: <Widget>[
            if (showValue && item.minutes > 0)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${item.minutes}',
                  maxLines: 1,
                  style: AppTextStyles.mono(
                    size: 10,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
              )
            else
              const SizedBox(height: 13),
            const SizedBox(height: 3),
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double height = math.max(
                    3,
                    constraints.maxHeight * pct,
                  );
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 24),
                      child: AnimatedContainer(
                        duration: motion,
                        height: height,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: highlighted
                              ? tokens.inkPrimary
                              : tokens.inkPrimary.withValues(
                                  alpha: item.isCurrent ? 0.45 : 0.28,
                                ),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(radius),
                            topRight: Radius.circular(radius),
                            bottomLeft: const Radius.circular(2),
                            bottomRight: const Radius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 14,
              child: axisLabel.isEmpty
                  ? const SizedBox.shrink()
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: Text(
                        axisLabel,
                        maxLines: 1,
                        style: AppTextStyles.sans(
                          size: 10,
                          height: 1,
                          color: selected
                              ? tokens.inkPrimary
                              : tokens.textMuted,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
