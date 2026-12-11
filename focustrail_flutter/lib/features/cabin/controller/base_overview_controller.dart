import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/derived_providers.dart';
import '../../../data/providers.dart';
import '../../../domain/models/achievement.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/encounter.dart';
import '../../../domain/models/journal_entry.dart';
import '../../../domain/models/trip_photo.dart';

enum BaseRecentKind { journal, photo, encounter }

/// 基地“最近拾光”的统一视图模型。
///
/// 不包含纪念品：现有纪念品表只有拥有 ID，没有获得时间，不能伪造最新排序。
@immutable
class BaseRecentItem {
  const BaseRecentItem({
    required this.kind,
    required this.id,
    required this.routeId,
    required this.title,
    required this.routeName,
    required this.subtitle,
    required this.occurredAt,
    this.imageUrl,
  });

  final BaseRecentKind kind;
  final String id;
  final String routeId;
  final String title;
  final String routeName;
  final String subtitle;
  final DateTime? occurredAt;
  final String? imageUrl;
}

@immutable
class BaseOverview {
  const BaseOverview({
    required this.journalCount,
    required this.photoCount,
    required this.souvenirCount,
    required this.encounterCount,
    required this.achievementCount,
    required this.achievementTotal,
    required this.recent,
    required this.isLoading,
    required this.hasError,
  });

  const BaseOverview.empty()
    : journalCount = 0,
      photoCount = 0,
      souvenirCount = 0,
      encounterCount = 0,
      achievementCount = 0,
      achievementTotal = 0,
      recent = const <BaseRecentItem>[],
      isLoading = false,
      hasError = false;

  final int journalCount;
  final int photoCount;
  final int souvenirCount;
  final int encounterCount;
  final int achievementCount;
  final int achievementTotal;
  final List<BaseRecentItem> recent;
  final bool isLoading;
  final bool hasError;

  bool get isEmpty =>
      journalCount + photoCount + souvenirCount + encounterCount == 0;
}

/// 基地首屏聚合数据。
///
/// 任一数据流失败都不阻塞其他内容；数量沿用现有 Provider，不另建写入逻辑。
final Provider<BaseOverview> baseOverviewProvider = Provider<BaseOverview>((
  Ref ref,
) {
  final AsyncValue<List<JournalEntry>> journalsAsync = ref.watch(
    journalEntriesProvider,
  );
  final AsyncValue<List<TripPhoto>> photosAsync = ref.watch(tripPhotosProvider);
  final AsyncValue<List<UnlockedEncounter>> encountersAsync = ref.watch(
    unlockedEncountersProvider,
  );
  final AsyncValue<Set<String>> souvenirsAsync = ref.watch(souvenirIdsProvider);
  final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
  final List<AchievementProgress> achievementProgress = ref.watch(
    achievementProgressProvider,
  );

  final List<JournalEntry> journals =
      journalsAsync.valueOrNull ?? const <JournalEntry>[];
  final List<TripPhoto> photos = photosAsync.valueOrNull ?? const <TripPhoto>[];
  final List<UnlockedEncounter> unlockedEncounters =
      encountersAsync.valueOrNull ?? const <UnlockedEncounter>[];
  final Set<String> souvenirs = souvenirsAsync.valueOrNull ?? const <String>{};

  final bool isLoading =
      (journalsAsync.isLoading && journalsAsync.valueOrNull == null) ||
      (photosAsync.isLoading && photosAsync.valueOrNull == null) ||
      (encountersAsync.isLoading && encountersAsync.valueOrNull == null) ||
      (souvenirsAsync.isLoading && souvenirsAsync.valueOrNull == null);
  final bool hasError =
      journalsAsync.hasError ||
      photosAsync.hasError ||
      encountersAsync.hasError ||
      souvenirsAsync.hasError;

  String routeName(String routeId) => catalog?.routeById(routeId)?.name ?? '';

  final List<BaseRecentItem> recent = <BaseRecentItem>[];

  final List<JournalEntry> sortedJournals = <JournalEntry>[...journals]
    ..sort(
      (JournalEntry a, JournalEntry b) => _compareDatesDesc(
        DateTime.tryParse(a.createdAt),
        DateTime.tryParse(b.createdAt),
      ),
    );
  for (final JournalEntry entry in sortedJournals.take(2)) {
    recent.add(
      BaseRecentItem(
        kind: BaseRecentKind.journal,
        id: entry.id,
        routeId: entry.routeId,
        title: entry.title,
        routeName: routeName(entry.routeId),
        subtitle: entry.content,
        occurredAt: DateTime.tryParse(entry.createdAt),
      ),
    );
  }

  final List<TripPhoto> sortedPhotos = <TripPhoto>[...photos]
    ..sort(
      (TripPhoto a, TripPhoto b) => _compareDatesDesc(
        DateTime.tryParse(a.takenAt),
        DateTime.tryParse(b.takenAt),
      ),
    );
  for (final TripPhoto photo in sortedPhotos.take(2)) {
    recent.add(
      BaseRecentItem(
        kind: BaseRecentKind.photo,
        id: photo.id,
        routeId: photo.routeId,
        // 无配文时留空串，兜底标题由展示层按当前语言补（见 cabinBaseRecentPhotoFallback）。
        title: photo.caption,
        routeName: routeName(photo.routeId),
        subtitle: photo.locationLabel,
        occurredAt: DateTime.tryParse(photo.takenAt),
        imageUrl: photo.imageUrl,
      ),
    );
  }

  final Map<String, TrailEncounter> encounterCatalog = <String, TrailEncounter>{
    for (final TrailEncounter item
        in catalog?.encounters ?? const <TrailEncounter>[])
      item.id: item,
  };
  final List<UnlockedEncounter> sortedEncounters =
      <UnlockedEncounter>[...unlockedEncounters]..sort(
        (UnlockedEncounter a, UnlockedEncounter b) => _compareDatesDesc(
          DateTime.tryParse(a.obtainedAt),
          DateTime.tryParse(b.obtainedAt),
        ),
      );
  for (final UnlockedEncounter unlocked in sortedEncounters.take(2)) {
    final TrailEncounter? definition = encounterCatalog[unlocked.encounterId];
    if (definition == null) continue;
    recent.add(
      BaseRecentItem(
        kind: BaseRecentKind.encounter,
        id: unlocked.encounterId,
        routeId: unlocked.routeId,
        title: definition.title,
        routeName: routeName(unlocked.routeId),
        subtitle: definition.subtitle,
        occurredAt: DateTime.tryParse(unlocked.obtainedAt),
      ),
    );
  }

  recent.sort(
    (BaseRecentItem a, BaseRecentItem b) =>
        _compareDatesDesc(a.occurredAt, b.occurredAt),
  );

  return BaseOverview(
    journalCount: journals.length,
    photoCount: photos.length,
    souvenirCount: souvenirs.length,
    encounterCount: unlockedEncounters.length,
    achievementCount: achievementProgress
        .where((AchievementProgress item) => item.unlocked)
        .length,
    achievementTotal:
        catalog?.achievements.length ?? achievementProgress.length,
    recent: List<BaseRecentItem>.unmodifiable(recent.take(6)),
    isLoading: isLoading,
    hasError: hasError,
  );
});

/// 有效时间倒序；缺失 / 无效时间始终排在最后，不参与“最新”冒充。
int _compareDatesDesc(DateTime? a, DateTime? b) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return b.compareTo(a);
}
