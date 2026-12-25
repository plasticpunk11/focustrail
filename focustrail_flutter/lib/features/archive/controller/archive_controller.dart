import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/services/archive_analytics.dart';
import 'archive_mock_controller.dart';

@immutable
class AnalyticsFilter {
  const AnalyticsFilter({
    this.range = StatsRange.week,
    this.tagFilter = ArchiveAnalytics.allTags,
    this.selectedBarKey,
  });

  final StatsRange range;
  final String tagFilter;
  final String? selectedBarKey;

  AnalyticsFilter copyWith({
    StatsRange? range,
    String? tagFilter,
    String? selectedBarKey,
    bool clearSelectedBarKey = false,
  }) => AnalyticsFilter(
    range: range ?? this.range,
    tagFilter: tagFilter ?? this.tagFilter,
    selectedBarKey: clearSelectedBarKey
        ? null
        : (selectedBarKey ?? this.selectedBarKey),
  );

  @override
  bool operator ==(Object other) =>
      other is AnalyticsFilter &&
      other.range == range &&
      other.tagFilter == tagFilter &&
      other.selectedBarKey == selectedBarKey;

  @override
  int get hashCode => Object.hash(range, tagFilter, selectedBarKey);
}

class AnalyticsFilterController extends Notifier<AnalyticsFilter> {
  @override
  AnalyticsFilter build() => const AnalyticsFilter();

  void selectRange(StatsRange range) {
    state = state.copyWith(range: range, clearSelectedBarKey: true);
  }

  void selectTag(String tagId) {
    state = state.copyWith(tagFilter: tagId, clearSelectedBarKey: true);
  }

  void clearTagFilter() {
    state = state.copyWith(
      tagFilter: ArchiveAnalytics.allTags,
      clearSelectedBarKey: true,
    );
  }

  void toggleBar(String barKey) {
    state = state.selectedBarKey == barKey
        ? state.copyWith(clearSelectedBarKey: true)
        : state.copyWith(selectedBarKey: barKey);
  }

  void reset() {
    state = const AnalyticsFilter();
  }
}

final NotifierProvider<AnalyticsFilterController, AnalyticsFilter>
analyticsFilterProvider =
    NotifierProvider<AnalyticsFilterController, AnalyticsFilter>(
      AnalyticsFilterController.new,
    );

final Provider<ArchiveAnalyticsData> analyticsDataProvider =
    Provider<ArchiveAnalyticsData>((ref) {
      const ArchiveAnalytics engine = ArchiveAnalytics();
      final AnalyticsFilter filter = ref.watch(analyticsFilterProvider);
      final List<FocusSession> sessions =
          ref.watch(archiveSessionsProvider).valueOrNull ??
          const <FocusSession>[];
      final List<FocusTag> tags =
          ref.watch(archiveTagsProvider).valueOrNull ?? const <FocusTag>[];
      final DateTime now = ref.watch(clockProvider)();

      return engine.buildData(
        sessions: sessions,
        tags: tags,
        range: filter.range,
        tagFilter: filter.tagFilter,
        now: now,
      );
    });
