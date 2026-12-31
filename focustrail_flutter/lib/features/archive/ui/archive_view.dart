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
import '../../../domain/services/roam_route_resolver.dart';
import '../../../domain/support/format.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/dev/dev_mock_bar.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../controller/archive_controller.dart';
import '../controller/archive_mock_controller.dart';
import 'archive_l10n.dart';
import 'archive_palette.dart';
import 'widgets/archive_date_picker_sheet.dart';
import 'widgets/archive_empty_state.dart';
import 'widgets/archive_filter_banner.dart';
import 'widgets/archive_first_run.dart';
import 'widgets/archive_header.dart';
import 'widgets/archive_heatmap_card.dart';
import 'widgets/archive_hero.dart';
import 'widgets/archive_hourly_card.dart';
import 'widgets/archive_period_filter.dart';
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
        final RoamRouteRef? roam = RoamRouteResolver.parse(activeTrek.routeId);
        if (roam != null) {
          ref
              .read(overlayControllerProvider.notifier)
              .open(RoamDepartureConfigOverlay(placeId: roam.placeId));
        } else {
          ref
              .read(overlayControllerProvider.notifier)
              .open(DepartureConfigOverlay(routeId: activeTrek.routeId));
        }
      } else {
        context.go(AppTab.explore.path);
      }
    }

    void openPeriodRecords() {
      unawaited(
        ArchiveRecordsSheet.show(
          context,
          title: l10n.archivePeriodRecordsTitle(
            archivePeriodDisplayName(context, data.window),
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

    DateTime? latestMatchingDate() {
      final List<FocusSession> matching = allSessions
          .where(
            (FocusSession s) =>
                filter.tagFilter == ArchiveAnalytics.allTags ||
                _analytics.sessionTagId(s) == filter.tagFilter,
          )
          .toList(growable: false);
      if (matching.isEmpty) return null;
      matching.sort(
        (FocusSession a, FocusSession b) =>
            _analytics.sessionTime(b).compareTo(_analytics.sessionTime(a)),
      );
      final DateTime time = _analytics.sessionTime(matching.first);
      return DateTime(time.year, time.month, time.day);
    }

    void goToLatestRecords() {
      final DateTime? latest = latestMatchingDate();
      if (latest == null) return;
      controller.selectPeriod(ArchivePeriod.day);
      controller.selectDate(latest);
    }

    Future<void> openPicker() async {
      final DateTime today = data.window.today;
      final ArchivePickerResult? picked = await ArchiveDatePickerSheet.show(
        context,
        initialPeriod: filter.period,
        today: today,
        selected: filter.period == ArchivePeriod.custom
            ? filter.customRange?.end
            : (filter.anchorDate ?? today),
        initialRange: filter.customRange,
      );
      if (picked == null) return;
      switch (picked.period) {
        case ArchivePeriod.day:
        case ArchivePeriod.week:
        case ArchivePeriod.month:
          controller.selectPeriod(picked.period);
          controller.selectDate(picked.date!);
        case ArchivePeriod.custom:
          controller.setCustomRange(picked.range!);
      }
    }

    final String? selectedTagName = filter.tagFilter == ArchiveAnalytics.allTags
        ? null
        : (tags
              .where((FocusTag t) => t.id == filter.tagFilter)
              .map((FocusTag t) => archiveFocusTagName(l10n, t))
              .firstWhere(
                (String name) => name.isNotEmpty,
                orElse: () => filter.tagFilter,
              ));

    final Widget emptyState;
    if (!data.hasSessionsInRange) {
      final String title = filter.period == ArchivePeriod.custom
          ? l10n.archiveEmptyCustomTitle
          : l10n.archiveEmptyRangeTitle(
              archivePeriodDisplayName(context, data.window),
            );
      final DateTime? latest = latestMatchingDate();
      emptyState = ArchiveEmptyState(
        title: title,
        description: l10n.archiveEmptyRangeDescription,
        primaryLabel: latest == null
            ? l10n.archiveStartFocus
            : l10n.archiveViewLatestRecords,
        onPrimary: latest == null ? openDeparture : goToLatestRecords,
        secondaryLabel: latest == null ? null : l10n.archiveStartFocus,
        onSecondary: latest == null ? null : openDeparture,
        isFiltered: false,
      );
    } else {
      emptyState = ArchiveEmptyState(
        title: l10n.archiveEmptyFilteredTitle(selectedTagName ?? ''),
        description: l10n.archiveEmptyRangeDescription,
        primaryLabel: l10n.archiveClearTagFilter,
        onPrimary: controller.clearTagFilter,
        secondaryLabel: l10n.archiveStartFocus,
        onSecondary: openDeparture,
        isFiltered: true,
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
              ArchiveHeader(
                rangeLabel: data.hasAnySessions
                    ? archiveRangeLabel(context, data.window)
                    : '',
                onOpenPicker: openPicker,
              ),
              if (devToolsEnabled) ...<Widget>[
                const SizedBox(height: 12),
                DevMockBar(
                  keyPrefix: 'archive-dev-mock',
                  active: mockActive,
                  count: mockSessionCount,
                  onFill: ref.read(archiveMockEnabledProvider.notifier).fill,
                  onClear: () {
                    ref.read(archiveMockEnabledProvider.notifier).clear();
                    ref.read(analyticsFilterProvider.notifier).reset();
                  },
                ),
              ],
              if (!data.hasAnySessions) ...<Widget>[
                const SizedBox(height: 24),
                ArchiveFirstRun(onStart: openDeparture),
              ] else ...<Widget>[
                const SizedBox(height: 18),
                ArchivePeriodFilter(
                  period: filter.period,
                  onPeriodSelected: controller.selectPeriod,
                ),
                if (selectedTagName != null) ...<Widget>[
                  const SizedBox(height: 10),
                  ArchiveFilterBanner(
                    tagName: selectedTagName,
                    onClear: controller.clearTagFilter,
                  ),
                ],
                const SizedBox(height: ArchivePalette.cardGap),
                if (data.periodSessions.isEmpty) ...<Widget>[
                  emptyState,
                  const SizedBox(height: ArchivePalette.cardGap),
                  ArchiveHeatmapCard(
                    heatmap: data.heatmap,
                    window: data.window,
                    selectedHeatDayKey: filter.selectedHeatDayKey,
                    filteredTagName: selectedTagName,
                    onSelectCell: (ArchiveHeatmapCell cell) =>
                        controller.selectHeatDay(cell.dateKey),
                    onOpenDayRecords: openDayRecords,
                  ),
                ] else ...<Widget>[
                  ArchiveHero(data: data, onOpenRecords: openPeriodRecords),
                  const SizedBox(height: ArchivePalette.cardGap),
                  ArchiveTrendCard(
                    items: data.trendItems,
                    maxMinutes: data.maxTrendMinutes,
                    window: data.window,
                    selectedBarKey: filter.selectedBarKey,
                    onSelectBar: controller.toggleBar,
                  ),
                  const SizedBox(height: ArchivePalette.cardGap),
                  ArchiveTagCard(
                    items: data.tagItems,
                    selectedTag: filter.tagFilter,
                    filteredTagName: selectedTagName,
                    onSelectTag: (String tagId) {
                      if (tagId == filter.tagFilter) {
                        controller.clearTagFilter();
                      } else {
                        controller.selectTag(tagId);
                      }
                    },
                  ),
                  if (_showHourly(filter, data)) ...<Widget>[
                    const SizedBox(height: ArchivePalette.cardGap),
                    ArchiveHourlyCard(
                      hourly: data.hourly,
                      maxMinutes: data.maxHourMinutes,
                    ),
                  ],
                  const SizedBox(height: ArchivePalette.cardGap),
                  ArchiveHeatmapCard(
                    heatmap: data.heatmap,
                    window: data.window,
                    selectedHeatDayKey: filter.selectedHeatDayKey,
                    filteredTagName: selectedTagName,
                    onSelectCell: (ArchiveHeatmapCell cell) =>
                        controller.selectHeatDay(cell.dateKey),
                    onOpenDayRecords: openDayRecords,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

bool _showHourly(AnalyticsFilter filter, ArchiveAnalyticsData data) {
  if (filter.period == ArchivePeriod.day) return false;
  if (filter.period == ArchivePeriod.custom &&
      (filter.customRange?.dayCount ?? 0) < 3) {
    return false;
  }
  return true;
}
