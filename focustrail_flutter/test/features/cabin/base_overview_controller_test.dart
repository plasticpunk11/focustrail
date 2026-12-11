import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/derived_providers.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/achievement.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/encounter.dart';
import 'package:focustrail_flutter/domain/models/journal_entry.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/trip_photo.dart';
import 'package:focustrail_flutter/features/cabin/controller/base_overview_controller.dart';

import '../../helpers/catalog_fixture.dart';

void main() {
  late TrailCatalog catalog;
  late Route route;

  setUpAll(() {
    catalog = loadCatalogFromDisk();
    route = catalog.routes.first;
  });

  ProviderContainer buildContainer({
    List<JournalEntry> journals = const <JournalEntry>[],
    List<TripPhoto> photos = const <TripPhoto>[],
    List<UnlockedEncounter> encounters = const <UnlockedEncounter>[],
    Set<String> souvenirs = const <String>{},
    Object? journalError,
    List<AchievementProgress> achievements = const <AchievementProgress>[],
  }) {
    return ProviderContainer(
      overrides: <Override>[
        catalogProvider.overrideWith((ref) async => catalog),
        journalEntriesProvider.overrideWith(
          (ref) => journalError == null
              ? Stream<List<JournalEntry>>.value(journals)
              : Stream<List<JournalEntry>>.error(journalError),
        ),
        tripPhotosProvider.overrideWith(
          (ref) => Stream<List<TripPhoto>>.value(photos),
        ),
        unlockedEncountersProvider.overrideWith(
          (ref) => Stream<List<UnlockedEncounter>>.value(encounters),
        ),
        souvenirIdsProvider.overrideWith(
          (ref) => Stream<Set<String>>.value(souvenirs),
        ),
        achievementProgressProvider.overrideWithValue(achievements),
      ],
    );
  }

  test('合并最近内容并按时间倒序，保留路线名和照片地址', () async {
    final TrailEncounter encounter = catalog.encounters.first;
    final ProviderContainer container = buildContainer(
      journals: <JournalEntry>[
        _journal(
          id: 'journal-old',
          routeId: route.id,
          createdAt: '2026-11-01T08:00:00',
        ),
        _journal(
          id: 'journal-new',
          routeId: route.id,
          createdAt: '2026-11-03T08:00:00',
        ),
        _journal(
          id: 'journal-middle',
          routeId: route.id,
          createdAt: '2026-11-02T08:00:00',
        ),
      ],
      photos: <TripPhoto>[
        _photo(
          id: 'photo-new',
          routeId: route.id,
          takenAt: '2026-11-04T08:00:00',
        ),
      ],
      encounters: <UnlockedEncounter>[
        _encounter(
          encounterId: encounter.id,
          routeId: encounter.routeId,
          obtainedAt: '2026-11-05T08:00:00',
        ),
      ],
      souvenirs: <String>{route.souvenir.id},
      achievements: <AchievementProgress>[
        const AchievementProgress(
          id: 'a1',
          current: 1,
          target: 1,
          unlocked: true,
        ),
        const AchievementProgress(
          id: 'a2',
          current: 0,
          target: 3,
          unlocked: false,
        ),
      ],
    );
    addTearDown(container.dispose);

    final BaseOverview overview = await _readSettled(container);

    expect(overview.journalCount, 3);
    expect(overview.photoCount, 1);
    expect(overview.souvenirCount, 1);
    expect(overview.encounterCount, 1);
    expect(overview.achievementCount, 1);
    expect(overview.achievementTotal, catalog.achievements.length);
    expect(overview.recent.map((BaseRecentItem item) => item.id), <String>[
      encounter.id,
      'photo-new',
      'journal-new',
      'journal-middle',
    ]);
    final BaseRecentItem photo = overview.recent.firstWhere(
      (BaseRecentItem item) => item.id == 'photo-new',
    );
    expect(photo.imageUrl, 'assets/images/photo.jpg');
    expect(photo.routeName, route.name);
    expect(overview.recent.first.routeName, isNotEmpty);
    expect(overview.isEmpty, isFalse);
    expect(overview.hasError, isFalse);
  });

  test('无效时间排在有效时间之后，缺失目录的奇遇不伪造内容', () async {
    final ProviderContainer container = buildContainer(
      journals: <JournalEntry>[
        _journal(
          id: 'journal-invalid',
          routeId: route.id,
          createdAt: 'not-a-date',
        ),
        _journal(
          id: 'journal-valid',
          routeId: route.id,
          createdAt: '2026-11-03T08:00:00',
        ),
      ],
      encounters: <UnlockedEncounter>[
        _encounter(
          encounterId: 'missing-encounter',
          routeId: route.id,
          obtainedAt: '2026-11-06T08:00:00',
        ),
      ],
    );
    addTearDown(container.dispose);

    final BaseOverview overview = await _readSettled(container);

    expect(overview.recent, hasLength(2));
    expect(overview.recent.first.id, 'journal-valid');
    expect(overview.recent.first.occurredAt, isNotNull);
    expect(overview.recent.last.id, 'journal-invalid');
    expect(overview.recent.last.occurredAt, isNull);
  });

  test('所有收藏为空时是空基地，成就不触发首次旅程动作', () async {
    final ProviderContainer container = buildContainer(
      achievements: <AchievementProgress>[
        const AchievementProgress(
          id: 'a1',
          current: 1,
          target: 1,
          unlocked: true,
        ),
      ],
    );
    addTearDown(container.dispose);

    final BaseOverview overview = await _readSettled(container);

    expect(overview.isEmpty, isTrue);
    expect(overview.recent, isEmpty);
    expect(overview.achievementCount, 1);
    expect(overview.achievementTotal, catalog.achievements.length);
  });

  test('单个数据流失败时保留其他内容并暴露轻量警告', () async {
    final ProviderContainer container = buildContainer(
      journalError: StateError('journal stream failed'),
      photos: <TripPhoto>[
        _photo(
          id: 'photo-kept',
          routeId: route.id,
          takenAt: '2026-11-04T08:00:00',
        ),
      ],
      souvenirs: <String>{route.souvenir.id},
    );
    addTearDown(container.dispose);

    final BaseOverview overview = await _readSettled(container);

    expect(overview.hasError, isTrue);
    expect(overview.journalCount, 0);
    expect(overview.photoCount, 1);
    expect(overview.souvenirCount, 1);
    expect(overview.recent.single.id, 'photo-kept');
  });
}

Future<BaseOverview> _readSettled(ProviderContainer container) async {
  await container.read(catalogProvider.future);
  for (final Future<Object?> future in <Future<Object?>>[
    container.read(journalEntriesProvider.future),
    container.read(tripPhotosProvider.future),
    container.read(unlockedEncountersProvider.future),
    container.read(souvenirIdsProvider.future),
  ]) {
    try {
      await future;
    } catch (_) {
      // 错误流由 baseOverviewProvider 转成 hasError，不中断其他数据流。
    }
  }
  await Future<void>.delayed(Duration.zero);
  return container.read(baseOverviewProvider);
}

JournalEntry _journal({
  required String id,
  required String routeId,
  required String createdAt,
}) {
  return JournalEntry(
    id: id,
    routeId: routeId,
    title: id,
    content: '内容 $id',
    mood: '平静',
    weather: '晴',
    createdAt: createdAt,
  );
}

TripPhoto _photo({
  required String id,
  required String routeId,
  required String takenAt,
}) {
  return TripPhoto(
    id: id,
    routeId: routeId,
    imageUrl: 'assets/images/photo.jpg',
    caption: '沿途照片',
    locationLabel: '山脊',
    takenAt: takenAt,
  );
}

UnlockedEncounter _encounter({
  required String encounterId,
  required String routeId,
  required String obtainedAt,
}) {
  return UnlockedEncounter(
    encounterId: encounterId,
    routeId: routeId,
    obtainedAt: obtainedAt,
    focusSecondsAtUnlock: 60,
  );
}
