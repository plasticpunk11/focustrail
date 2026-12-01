import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_tab.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';

import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/services/archive_analytics.dart';
import '../controller/archive_controller.dart';
import 'archive_palette.dart';
import 'widgets/archive_empty_state.dart';
import 'widgets/archive_header.dart';
import 'widgets/archive_heatmap_card.dart';
import 'widgets/archive_hourly_card.dart';
import 'widgets/archive_overview_card.dart';
import 'widgets/archive_range_filter.dart';
import 'widgets/archive_records_sheet.dart';
import 'widgets/archive_tag_card.dart';
import 'widgets/archive_trend_card.dart';

class ArchiveView extends ConsumerWidget {
  const ArchiveView({super.key});

  static const ArchiveAnalytics _analytics = ArchiveAnalytics();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AsyncValue<List<FocusSession>> sessionsState = ref.watch(
      sessionsProvider,
    );
    final AsyncValue<List<FocusTag>> tagsState = ref.watch(
      focusTagsProvider,
    );
    final AnalyticsFilter filter = ref.watch(analyticsFilterProvider);
    final ArchiveAnalyticsData data = ref.watch(analyticsDataProvider);
    final List<FocusTag> tags = tagsState.valueOrNull ?? const <FocusTag>[];
    final Trek? activeTrek = ref.watch(activeTrekProvider);

    if (sessionsState.isLoading && !sessionsState.hasValue) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const SafeArea(
          bottom: false,
          child: Center(child: AppSpinner(size: 24)),
        ),
      );
    }
    if (sessionsState.hasError) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: SafeArea(
          bottom: false,
          child: AppPage(
            errorMessage: '专注记录加载失败',
            onRetry: () => ref.invalidate(sessionsProvider),
            child: const SizedBox.shrink(),
          ),
        ),
      );
    }

    final List<FocusSession> allSessions =
        sessionsState.valueOrNull ?? const <FocusSession>[];
    final AnalyticsFilterController controller = ref.read(
      analyticsFilterProvider.notifier,
    );

    void openDeparture() {
      if (activeTrek != null) {
        ref
            .read(overlayControllerProvider.notifier)
            .open(DepartureConfigOverlay(routeId: activeTrek.routeId));
      } else {
        context.go(AppTab.explore.path);
      }
    }

    void openPeriodRecords() {
      unawaited(
        ArchiveRecordsSheet.show(
          context,
          title: '${data.window.periodName}专注记录',
          subtitle:
              '${data.window.rangeLabel} · '
              '${formatDurationMinutes(data.summary.totalMinutes)} · '
              '${data.summary.count} 次',
          sessions: data.periodSessions,
          tags: tags,
        ),
      );
    }

    void openDayRecords(ArchiveHeatmapCell cell) {
      final List<FocusSession> daySessions = _analytics.sessionsOnDate(
        sessions: allSessions,
        dateKey: cell.dateKey,
        tagFilter: filter.tagFilter,
      );
      final ArchiveSummary summary = _analytics.buildSummary(
        scoped: daySessions,
        previous: const <FocusSession>[],
      );
      unawaited(
        ArchiveRecordsSheet.show(
          context,
          title: '${cell.label}专注记录',
          subtitle:
              '${formatDurationMinutes(summary.totalMinutes)} · '
              '${summary.count} 次专注',
          sessions: daySessions,
          tags: tags,
        ),
      );
    }

    final Widget emptyState;
    if (!data.hasAnySessions) {
      emptyState = ArchiveEmptyState(
        title: '从一段专注开始',
        description: '完成专注后，这里会显示时长趋势、坚持日历和专注时段。',
        actionLabel: '开始专注',
        onAction: openDeparture,
      );
    } else if (!data.hasSessionsInRange) {
      emptyState = ArchiveEmptyState(
        title: '这个时间段还没有专注记录',
        description: '换一个时间范围，或从一段专注开始。',
        actionLabel: '开始专注',
        onAction: openDeparture,
      );
    } else {
      emptyState = ArchiveEmptyState(
        title: '当前筛选暂无记录',
        description: '清除标签筛选，查看当前范围的全部记录。',
        actionLabel: '清除筛选',
        onAction: controller.clearTagFilter,
      );
    }

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: AppPage(
          scrollKey: const PageStorageKey<String>('archive-scroll'),
          padding: const EdgeInsets.fromLTRB(
            ArchivePalette.pagePadding,
            ArchivePalette.pagePadding,
            ArchivePalette.pagePadding,
            ArchivePalette.bottomPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ArchiveHeader(window: data.window),
              const SizedBox(height: 20),
              ArchiveRangeFilter(
                range: filter.range,
                tagFilter: filter.tagFilter,
                tags: tags,
                onRangeChanged: controller.selectRange,
                onTagSelected: controller.selectTag,
              ),
              const SizedBox(height: ArchivePalette.cardGap),
              if (data.periodSessions.isEmpty)
                emptyState
              else ...<Widget>[
                ArchiveOverviewCard(
                  summary: data.summary,
                  window: data.window,
                  onOpenRecords: openPeriodRecords,
                ),
                const SizedBox(height: ArchivePalette.cardGap),
                ArchiveTrendCard(
                  items: data.trendItems,
                  maxMinutes: data.maxTrendMinutes,
                  rangeLabel: data.window.rangeLabel,
                  selectedBarKey: filter.selectedBarKey,
                  onSelectBar: controller.toggleBar,
                ),
                const SizedBox(height: ArchivePalette.cardGap),
                ArchiveHeatmapCard(
                  heatmap: data.heatmap,
                  onTapCell: openDayRecords,
                ),
                const SizedBox(height: ArchivePalette.cardGap),
                ArchiveTagCard(
                  items: data.tagItems,
                  selectedTag: filter.tagFilter,
                  onSelectTag: (String tagId) {
                    if (tagId == filter.tagFilter) {
                      controller.clearTagFilter();
                    } else {
                      controller.selectTag(tagId);
                    }
                  },
                ),
                const SizedBox(height: ArchivePalette.cardGap),
                ArchiveHourlyCard(
                  hourly: data.hourly,
                  maxMinutes: data.maxHourMinutes,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}