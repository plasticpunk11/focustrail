import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_tab.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/services/archive_analytics.dart';
import '../../../domain/support/format.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../controller/archive_controller.dart';
import '../controller/archive_mock_controller.dart';
import 'archive_l10n.dart';
import 'archive_palette.dart';
import 'widgets/archive_dev_mock_bar.dart';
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<FocusSession>> sessionsState = ref.watch(
      archiveSessionsProvider,
    );
    final AsyncValue<List<FocusTag>> tagsState = ref.watch(archiveTagsProvider);
    final AnalyticsFilter filter = ref.watch(analyticsFilterProvider);
    final ArchiveAnalyticsData data = ref.watch(analyticsDataProvider);
    final List<FocusTag> tags = tagsState.valueOrNull ?? const <FocusTag>[];
    final Trek? activeTrek = ref.watch(activeTrekProvider);
    final bool devToolsEnabled = ref.watch(archiveDevToolsEnabledProvider);
    final bool mockActive = ref.watch(archiveMockEnabledProvider);
    final int mockSessionCount = ref.watch(archiveMockSessionsProvider).length;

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
            errorMessage: l10n.archiveLoadFailed,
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
          title: l10n.archivePeriodRecordsTitle(
            archivePeriodName(l10n, data.window.range),
          ),
          subtitle: l10n.archivePeriodRecordsSubtitle(
            archiveRangeLabel(context, data.window),
            formatDurationMinutes(data.summary.totalMinutes),
            data.summary.count,
          ),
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
          title: l10n.archiveDayRecordsTitle(
            archiveDateLabel(context, cell.dateKey),
          ),
          subtitle: l10n.archiveDayRecordsSubtitle(
            formatDurationMinutes(summary.totalMinutes),
            summary.count,
          ),
          sessions: daySessions,
          tags: tags,
        ),
      );
    }

    final Widget emptyState;
    if (!data.hasAnySessions) {
      emptyState = ArchiveEmptyState(
        title: l10n.archiveEmptyStartTitle,
        description: l10n.archiveEmptyStartDescription,
        actionLabel: l10n.archiveStartFocus,
        onAction: openDeparture,
      );
    } else if (!data.hasSessionsInRange) {
      emptyState = ArchiveEmptyState(
        title: l10n.archiveEmptyRangeTitle,
        description: l10n.archiveEmptyRangeDescription,
        actionLabel: l10n.archiveStartFocus,
        onAction: openDeparture,
      );
    } else {
      emptyState = ArchiveEmptyState(
        title: l10n.archiveEmptyFilteredTitle,
        description: l10n.archiveEmptyFilteredDescription,
        actionLabel: l10n.archiveClearTagFilter,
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
              if (devToolsEnabled) ...<Widget>[
                const SizedBox(height: 12),
                ArchiveDevMockBar(
                  active: mockActive,
                  sessionCount: mockSessionCount,
                  onFill: ref.read(archiveMockEnabledProvider.notifier).fill,
                  onClear: () {
                    ref.read(archiveMockEnabledProvider.notifier).clear();
                    ref.read(analyticsFilterProvider.notifier).reset();
                  },
                ),
              ],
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
                  rangeLabel: archiveRangeLabel(context, data.window),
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
