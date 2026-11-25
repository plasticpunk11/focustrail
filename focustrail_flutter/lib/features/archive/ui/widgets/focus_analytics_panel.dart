import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/utils/format.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/focus_tag.dart';
import '../../../../domain/services/analytics_engine.dart';
import '../../controller/archive_controller.dart';

/// 专注洞察面板（4 张 Widget 图表，对齐 `FocusAnalyticsPanel.tsx`）。
class FocusAnalyticsPanel extends ConsumerWidget {
  const FocusAnalyticsPanel({super.key});

  static const List<(StatsRange, String)> _ranges = <(StatsRange, String)>[
    (StatsRange.day, '日'),
    (StatsRange.week, '周'),
    (StatsRange.month, '月'),
    (StatsRange.year, '年'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AnalyticsFilter filter = ref.watch(analyticsFilterProvider);
    final AnalyticsData data = ref.watch(analyticsDataProvider);
    final List<FocusTag> tags =
        ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    final int dailyGoal =
        ref.watch(settingsProvider).valueOrNull?.dailyGoalMinutes ?? 60;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildFilterBar(ref, tokens, filter, tags),
        const SizedBox(height: 24),
        _buildSummary(tokens, data),
        const SizedBox(height: 16),
        _buildTrend(ref, tokens, filter, data, dailyGoal),
        const SizedBox(height: 16),
        _buildHeatmap(ref, tokens, filter, data),
        const SizedBox(height: 16),
        _buildTagBreakdown(tokens, data),
        const SizedBox(height: 16),
        _buildHourly(tokens, data),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 筛选：范围分段 + 标签横滑
  // ---------------------------------------------------------------------------
  Widget _buildFilterBar(
    WidgetRef ref,
    DesignTokens tokens,
    AnalyticsFilter filter,
    List<FocusTag> tags,
  ) {
    final AnalyticsFilterController controller = ref.read(
      analyticsFilterProvider.notifier,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.hairline),
          ),
          child: Row(
            children: <Widget>[
              for (final (StatsRange range, String label) in _ranges)
                Expanded(
                  child: _SegmentButton(
                    label: label,
                    selected: filter.range == range,
                    tokens: tokens,
                    onTap: () => controller.selectRange(range),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: <Widget>[
              _TagChip(
                label: '全部标签',
                selected: filter.tagFilter == AnalyticsEngine.allTags,
                tokens: tokens,
                onTap: () => controller.selectTag(AnalyticsEngine.allTags),
              ),
              for (final FocusTag tag in tags)
                _TagChip(
                  label: tag.name,
                  selected: filter.tagFilter == tag.id,
                  tokens: tokens,
                  onTap: () => controller.selectTag(tag.id),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. KPI 四宫格
  // ---------------------------------------------------------------------------
  Widget _buildSummary(DesignTokens tokens, AnalyticsData data) {
    final AnalyticsSummary summary = data.summary;
    final List<(String, String)> items = <(String, String)>[
      ('周期累计专注', formatDurationCompact(summary.totalSec)),
      ('行进里程产出', '${(summary.totalMeters / 1000).toStringAsFixed(1)} km'),
      ('活跃日均专注', '${summary.avgDailyMin} min'),
      ('零分心纯净率', '${summary.purityPct}%'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          for (int row = 0; row < 2; row += 1) ...<Widget>[
            if (row > 0) Divider(height: 1, color: tokens.hairline),
            Row(
              children: <Widget>[
                for (int col = 0; col < 2; col += 1) ...<Widget>[
                  if (col > 0)
                    Container(width: 1, height: 64, color: tokens.hairline),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            items[row * 2 + col].$1,
                            style: AppTextStyles.sans(
                              size: 11,
                              color: tokens.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            items[row * 2 + col].$2,
                            style: AppTextStyles.mono(
                              size: 20,
                              weight: FontWeight.w600,
                              color: tokens.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. 趋势柱（含每日目标线）
  // ---------------------------------------------------------------------------
  Widget _buildTrend(
    WidgetRef ref,
    DesignTokens tokens,
    AnalyticsFilter filter,
    AnalyticsData data,
    int dailyGoal,
  ) {
    final AnalyticsFilterController controller = ref.read(
      analyticsFilterProvider.notifier,
    );
    final TrendBarItem? selected = _selectedBar(
      data.trendBars,
      filter.selectedBarKey,
    );

    return _Card(
      tokens: tokens,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '专注时长趋势',
                      style: AppTextStyles.sans(
                        size: 14,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      selected == null
                          ? '轻触柱条查看当日或当期明细'
                          : '${selected.label} · ${selected.minutes} 分钟 · '
                                '${(selected.meters / 1000).toStringAsFixed(2)} km',
                      style: AppTextStyles.sans(
                        size: 11,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (filter.range == StatsRange.day)
                Text(
                  '目标线 ${dailyGoal}m',
                  style: AppTextStyles.mono(size: 10, color: tokens.inkMuted),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 144,
            child: Stack(
              children: <Widget>[
                if (filter.range == StatsRange.day)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom:
                        (data.maxTrendMinutes <= 0
                            ? 0
                            : (dailyGoal / data.maxTrendMinutes).clamp(
                                0.0,
                                1.0,
                              )) *
                        128,
                    child: Container(
                      height: 1,
                      color: tokens.inkMuted.withValues(alpha: 0.45),
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    for (final TrendBarItem bar in data.trendBars)
                      Expanded(
                        child: _TrendBar(
                          bar: bar,
                          maxMinutes: data.maxTrendMinutes,
                          selected: filter.selectedBarKey == bar.key,
                          tokens: tokens,
                          onTap: () => controller.toggleBar(bar.key),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. 16 周热力图
  // ---------------------------------------------------------------------------
  Widget _buildHeatmap(
    WidgetRef ref,
    DesignTokens tokens,
    AnalyticsFilter filter,
    AnalyticsData data,
  ) {
    final AnalyticsFilterController controller = ref.read(
      analyticsFilterProvider.notifier,
    );
    final HeatmapCell? selected = data.selectedCell;

    return _Card(
      tokens: tokens,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '近 16 周专注热力图',
                      style: AppTextStyles.sans(
                        size: 14,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      selected == null
                          ? '每格代表一天专注强度，点击格子查看详情'
                          : '${selected.label} · ${selected.minutes} 分钟'
                                '${selected.topTagName == null ? '' : ' · 主标签 ${selected.topTagName}'}',
                      style: AppTextStyles.sans(
                        size: 11,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: <Widget>[
                  Text(
                    '浅',
                    style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
                  ),
                  for (int level = 0; level <= 4; level += 1)
                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: _heatColor(level, tokens),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  Text(
                    '深',
                    style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final List<HeatmapCell> column in data.heatmapColumns)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0.5),
                    child: Column(
                      children: <Widget>[
                        for (final HeatmapCell cell in column)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 0.5),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: GestureDetector(
                                onTap: () =>
                                    controller.toggleCell(cell.dateKey),
                                behavior: HitTestBehavior.opaque,
                                child: Tooltip(
                                  message: '${cell.label}: ${cell.minutes} 分钟',
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _heatColor(cell.level, tokens),
                                      borderRadius: BorderRadius.circular(3),
                                      border: selected?.dateKey == cell.dateKey
                                          ? Border.all(
                                              color: tokens.inkPrimary,
                                              width: 1.4,
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. 标签占比
  // ---------------------------------------------------------------------------
  Widget _buildTagBreakdown(DesignTokens tokens, AnalyticsData data) {
    final List<TagBreakdownItem> items = data.tagBreakdown;
    return _Card(
      tokens: tokens,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                '专注标签时间分布',
                style: AppTextStyles.sans(
                  size: 14,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '共 ${data.summary.count} 次专注',
                style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  '当前筛选周期内暂无该标签记录',
                  style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
                ),
              ),
            )
          else
            for (final TagBreakdownItem item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          item.name,
                          style: AppTextStyles.sans(
                            size: 12,
                            weight: FontWeight.w500,
                            color: tokens.inkPrimary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${item.minutes} 分钟 · ${item.pct}%',
                          style: AppTextStyles.mono(
                            size: 11,
                            color: tokens.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: (item.pct.clamp(4, 100)) / 100,
                        minHeight: 6,
                        backgroundColor: tokens.bgElevated,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          tokens.inkPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. 24 小时分布
  // ---------------------------------------------------------------------------
  Widget _buildHourly(DesignTokens tokens, AnalyticsData data) {
    return _Card(
      tokens: tokens,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '全天黄金专注时段',
                      style: AppTextStyles.sans(
                        size: 14,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '高效窗口：${data.hourly.peakWindowLabel}',
                      style: AppTextStyles.sans(
                        size: 11,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '00–23 时',
                style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final HourlyBucket bucket in data.hourly.buckets)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints c) {
                          final double pct = bucket.minutes > 0
                              ? (bucket.minutes / data.maxHourMinutes * 100)
                                    .clamp(10.0, 100.0)
                              : 4;
                          return Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              height: c.maxHeight * pct / 100,
                              decoration: BoxDecoration(
                                color: bucket.minutes > 0
                                    ? tokens.inkPrimary.withValues(alpha: 0.85)
                                    : tokens.bgElevated,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(2),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              for (final String label in <String>[
                '00:00',
                '06:00',
                '12:00',
                '18:00',
                '23:00',
              ])
                Expanded(
                  child: Text(
                    label,
                    textAlign: label == '00:00'
                        ? TextAlign.left
                        : (label == '23:00'
                              ? TextAlign.right
                              : TextAlign.center),
                    style: AppTextStyles.mono(size: 10, color: tokens.inkMuted),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _heatColor(int level, DesignTokens tokens) {
    switch (level) {
      case 1:
        return tokens.inkPrimary.withValues(alpha: 0.25);
      case 2:
        return tokens.inkPrimary.withValues(alpha: 0.45);
      case 3:
        return tokens.inkPrimary.withValues(alpha: 0.72);
      case 4:
        return tokens.inkPrimary;
      default:
        return tokens.bgElevated;
    }
  }
}

TrendBarItem? _selectedBar(List<TrendBarItem> bars, String? key) {
  if (key == null) return null;
  for (final TrendBarItem bar in bars) {
    if (bar.key == key) return bar;
  }
  return null;
}

class _Card extends StatelessWidget {
  const _Card({required this.tokens, required this.child});

  final DesignTokens tokens;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline),
      ),
      child: child,
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? tokens.ctaBg : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w500,
            color: selected ? tokens.ctaInk : tokens.inkMuted,
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? tokens.ctaBg : tokens.bgSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? Colors.transparent : tokens.hairline,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 12,
              weight: selected ? FontWeight.w500 : FontWeight.w400,
              color: selected ? tokens.ctaInk : tokens.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _TrendBar extends StatelessWidget {
  const _TrendBar({
    required this.bar,
    required this.maxMinutes,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final TrendBarItem bar;
  final int maxMinutes;
  final bool selected;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double heightPct = bar.minutes > 0
        ? (bar.minutes / maxMinutes * 100).clamp(6.0, 100.0)
        : 2;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: heightPct / 100,
                widthFactor: 1,
                child: Center(
                  child: Container(
                    width: 18,
                    decoration: BoxDecoration(
                      color: bar.minutes == 0
                          ? tokens.bgElevated
                          : (selected
                                ? tokens.inkPrimary
                                : tokens.inkPrimary.withValues(alpha: 0.8)),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                      border: selected
                          ? Border.all(
                              color: tokens.inkPrimary.withValues(alpha: 0.3),
                              width: 2,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 12,
            child: Text(
              bar.label,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: AppTextStyles.mono(
                size: 9,
                height: 1,
                color: tokens.inkMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
