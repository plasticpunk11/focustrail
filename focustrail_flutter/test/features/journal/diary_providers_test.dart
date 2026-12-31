import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/diary.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/features/journal/controller/diary_providers.dart';

/// 完整目录（含 dayparts / 通用叙事），与运行时 `CatalogRepository` 同源。
TrailCatalog _loadFullCatalog() {
  final Object? routes = jsonDecode(
    File('assets/data/routes.json').readAsStringSync(),
  );
  final Object? focusTags = jsonDecode(
    File('assets/data/focus_tags.json').readAsStringSync(),
  );
  final Object? narratives = jsonDecode(
    File('assets/data/narrative_segments.json').readAsStringSync(),
  );
  final Object? landmarks = jsonDecode(
    File('assets/data/trail_landmarks.json').readAsStringSync(),
  );
  final Object? dayparts = jsonDecode(
    File('assets/data/dayparts.json').readAsStringSync(),
  );
  final Object? generic = jsonDecode(
    File('assets/data/narrative_generic.json').readAsStringSync(),
  );
  return TrailCatalog.fromJson(
    routesJson: (routes! as List<dynamic>).cast<Object?>(),
    encountersJson: focusTags! as Map<String, dynamic>,
    narrativesJson: narratives! as Map<String, dynamic>,
    landmarksJson: landmarks! as Map<String, dynamic>,
    daypartsJson: dayparts! as Map<String, dynamic>,
    genericJson: generic! as Map<String, dynamic>,
  );
}

RoamCatalog _loadRoamCatalog() {
  final List<Object?> raw =
      jsonDecode(File('assets/data/roam/places.json').readAsStringSync())
          as List<Object?>;
  final List<RoamPlace> places = raw
      .map(
        (Object? e) => RoamPlace.fromJson((e! as Map).cast<String, dynamic>()),
      )
      .toList(growable: false);
  return RoamCatalog(places: places, graphs: const <String, RoamGraph>{});
}

final TrailCatalog _catalog = _loadFullCatalog();
final RoamCatalog _roamCatalog = _loadRoamCatalog();

FocusSession _hike({
  required String id,
  String routeId = 'wugongshan-classic',
  required DateTime startedLocal,
  required DateTime endedLocal,
  double effectiveSeconds = 1800,
  double metersEarned = 4200,
  String? tagId,
}) => FocusSession(
  id: id,
  trekId: 'trek-$id',
  routeId: routeId,
  startedAt: startedLocal.toUtc().toIso8601String(),
  endedAt: endedLocal.toUtc().toIso8601String(),
  effectiveSeconds: effectiveSeconds,
  metersEarned: metersEarned,
  pauseSeconds: 0,
  distractSeconds: 0,
  distractCount: 0,
  convertRate: ConvertRate.rate100,
  tagId: tagId,
);

RoamSession _roam({
  String id = 'roam-1',
  String placeId = 'kyoto',
  required DateTime startedLocal,
  required DateTime endedLocal,
  double effectiveSeconds = 1800,
  double distanceM = 2600,
  int durationMinutes = 30,
  List<RoamEncounter> encounters = const <RoamEncounter>[],
  String? sessionId,
}) => RoamSession(
  id: id,
  routeId: 'roam:$placeId:seed-a',
  placeId: placeId,
  seed: 'seed-a',
  startedAt: startedLocal.toUtc().toIso8601String(),
  endedAt: endedLocal.toUtc().toIso8601String(),
  distanceM: distanceM,
  effectiveSeconds: effectiveSeconds,
  durationMinutes: durationMinutes,
  timerMode: 'countdown',
  encounters: encounters,
  sessionId: sessionId,
);

RoamEncounter _encounter({
  String poiId = 'poi-cafe',
  String name = '街角咖啡',
  RoamPoiCategory category = RoamPoiCategory.cafe,
  double atM = 600,
}) => RoamEncounter(
  poiId: poiId,
  name: name,
  category: category,
  atM: atM,
  atSeconds: atM / 5,
  triggeredAt: DateTime.utc(2026, 12, 20, 9),
);

ProviderContainer _container({
  List<FocusSession> sessions = const <FocusSession>[],
  List<RoamSession> roamSessions = const <RoamSession>[],
  Locale locale = const Locale('zh'),
  TrailCatalog? catalog,
  RoamCatalog? roamCatalog,
  Stream<List<FocusSession>>? sessionsStream,
  Future<TrailCatalog>? catalogFuture,
  List<FocusTag> focusTags = const <FocusTag>[],
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      catalogLocaleProvider.overrideWithValue(locale),
      catalogProvider.overrideWith(
        (Ref ref) async =>
            catalogFuture != null ? await catalogFuture : (catalog ?? _catalog),
      ),
      sessionsProvider.overrideWith(
        (Ref ref) =>
            sessionsStream ?? Stream<List<FocusSession>>.value(sessions),
      ),
      roamSessionsProvider.overrideWith(
        (Ref ref) => Stream<List<RoamSession>>.value(roamSessions),
      ),
      roamCatalogProvider.overrideWith(
        (Ref ref) async => roamCatalog ?? _roamCatalog,
      ),
      focusTagsProvider.overrideWith(
        (Ref ref) => Stream<List<FocusTag>>.value(focusTags),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<T> _waitFor<T>(
  ProviderContainer container,
  ProviderListenable<T> provider,
  bool Function(T value) matches,
) {
  final Completer<T> completer = Completer<T>();
  late final ProviderSubscription<T> sub;
  void check(T value) {
    if (!completer.isCompleted && matches(value)) completer.complete(value);
  }

  sub = container.listen<T>(
    provider,
    (T? previous, T next) => check(next),
    fireImmediately: true,
  );
  return completer.future.whenComplete(sub.close);
}

Future<void> _settle(ProviderContainer container) async {
  await _waitFor<AsyncValue<Object?>>(
    container,
    sessionsProvider,
    (AsyncValue<Object?> v) => !v.isLoading,
  );
  await _waitFor<AsyncValue<Object?>>(
    container,
    catalogProvider,
    (AsyncValue<Object?> v) => !v.isLoading,
  );
  await _waitFor<AsyncValue<Object?>>(
    container,
    roamSessionsProvider,
    (AsyncValue<Object?> v) => !v.isLoading,
  );
  await _waitFor<AsyncValue<Object?>>(
    container,
    roamCatalogProvider,
    (AsyncValue<Object?> v) => !v.isLoading,
  );
  await _waitFor<AsyncValue<Object?>>(
    container,
    focusTagsProvider,
    (AsyncValue<Object?> v) => !v.isLoading,
  );
}

void main() {
  group('diaryBookProvider', () {
    test('空数据：空书、无错误、非加载态', () async {
      final ProviderContainer container = _container();
      await _settle(container);

      final DiaryBook book = container.read(diaryBookProvider);
      expect(book.isEmpty, isTrue);
      expect(book.entries, isEmpty);
      expect(book.postcards, isEmpty);
      expect(container.read(diaryByDateProvider), isEmpty);
      expect(container.read(diaryPostcardsProvider), isEmpty);
      expect(container.read(diaryLoadingProvider), isFalse);
      expect(container.read(diaryErrorProvider), isNull);
    });

    test('排除漫游 FocusSession（routeId 前缀与 sessionId 关联两种命中）', () async {
      final DateTime day = DateTime(2026, 12, 20, 9);
      final ProviderContainer container = _container(
        sessions: <FocusSession>[
          _hike(
            id: 's-hike',
            startedLocal: day,
            endedLocal: day.add(const Duration(minutes: 30)),
          ),
          // routeId 前缀命中（roam:）
          _hike(
            id: 's-roam-prefix',
            routeId: 'roam:kyoto:seed-a',
            startedLocal: day,
            endedLocal: day.add(const Duration(minutes: 30)),
          ),
          // 无前缀但 id 被 roamSessions.sessionId 关联
          _hike(
            id: 's-roam-linked',
            startedLocal: day,
            endedLocal: day.add(const Duration(minutes: 30)),
          ),
          // 有效时长不足阈值 → 不生成
          _hike(
            id: 's-too-short',
            startedLocal: day,
            endedLocal: day.add(const Duration(minutes: 2)),
            effectiveSeconds: 120,
          ),
        ],
        roamSessions: <RoamSession>[
          _roam(
            id: 'roam-1',
            startedLocal: day,
            endedLocal: day.add(const Duration(minutes: 30)),
            encounters: <RoamEncounter>[_encounter()],
            sessionId: 's-roam-linked',
          ),
        ],
      );
      await _settle(container);

      final DiaryBook book = container.read(diaryBookProvider);
      expect(book.entries.map((DiaryEntry e) => e.id).toList(), <String>[
        'diary-roam-1',
        'diary-s-hike',
      ]);
      expect(
        book.entries.where((DiaryEntry e) => e.kind == DiaryKind.roam),
        hasLength(1),
      );
      expect(
        book.entries.where((DiaryEntry e) => e.kind == DiaryKind.hike),
        hasLength(1),
      );
      // 徒步 1 张行程卡 + 漫游 1 张路过卡
      expect(book.postcardCount, 2);
      expect(book.tripPostcardCount, 1);
      expect(book.encounterPostcardCount, 1);
      expect(container.read(diaryPostcardsProvider), hasLength(2));
    });

    test('跨午夜会话归结束日；byDate 按 dateKey 索引', () async {
      final ProviderContainer container = _container(
        sessions: <FocusSession>[
          _hike(
            id: 's-midnight',
            startedLocal: DateTime(2026, 12, 20, 23, 30),
            endedLocal: DateTime(2026, 12, 21, 0, 20),
            effectiveSeconds: 3000,
          ),
        ],
      );
      await _settle(container);

      final DiaryBook book = container.read(diaryBookProvider);
      expect(book.entries, hasLength(1));
      final DiaryEntry entry = book.entries.single;
      expect(entry.dateKey, '2026-12-21');
      expect(entry.startHm, '23:30');
      expect(entry.endHm, '00:20');
      expect(book.byDate.keys.toList(), <String>['2026-12-21']);
      expect(container.read(diaryByDateProvider)['2026-12-21'], hasLength(1));
      expect(container.read(diaryByDateProvider)['2026-12-20'], isNull);
    });

    test('漫游地点本地化：zh / en 切换后标题、地点名、地区随语言重建', () async {
      final DateTime day = DateTime(2026, 12, 20, 9);
      final RoamSession roam = _roam(
        id: 'roam-kyoto',
        startedLocal: day,
        endedLocal: day.add(const Duration(minutes: 30)),
        encounters: <RoamEncounter>[_encounter()],
      );

      final ProviderContainer zh = _container(
        roamSessions: <RoamSession>[roam],
      );
      await _settle(zh);
      final DiaryEntry zhEntry = zh.read(diaryBookProvider).entries.single;
      expect(zhEntry.routeName, '京都');
      expect(zhEntry.region, '祇园 · 东山');
      expect(zhEntry.title, contains('京都'));
      expect(zhEntry.opening, isNotNull);
      expect(zhEntry.opening, contains('京都'));

      final ProviderContainer en = _container(
        roamSessions: <RoamSession>[roam],
        locale: const Locale('en'),
      );
      await _settle(en);
      final DiaryEntry enEntry = en.read(diaryBookProvider).entries.single;
      expect(enEntry.routeName, 'Kyoto');
      expect(enEntry.region, 'Gion · Higashiyama');
      expect(enEntry.title, contains('Kyoto'));
      expect(enEntry.title, isNot(zhEntry.title));
      expect(enEntry.opening, isNotNull);
      expect(enEntry.opening, isNot(zhEntry.opening));
    });

    test('未知漫游地点降级为事实页（不崩溃，标题回退 placeId）', () async {
      final DateTime day = DateTime(2026, 12, 20, 9);
      final ProviderContainer container = _container(
        roamSessions: <RoamSession>[
          _roam(
            id: 'roam-unknown',
            placeId: 'atlantis',
            startedLocal: day,
            endedLocal: day.add(const Duration(minutes: 20)),
            effectiveSeconds: 1200,
            encounters: <RoamEncounter>[_encounter()],
          ),
        ],
      );
      await _settle(container);

      final DiaryBook book = container.read(diaryBookProvider);
      final DiaryEntry entry = book.entries.single;
      expect(entry.id, 'diary-roam-unknown');
      expect(entry.isFactOnly, isTrue);
      expect(entry.title, 'atlantis');
      expect(entry.routeName, 'atlantis');
      expect(entry.region, '');
      expect(entry.coverImage, '');
      expect(entry.opening, isNull);
      // 路过仍保留，并生成对应明信片
      expect(entry.encounters, hasLength(1));
      expect(book.postcardCount, 1);
      expect(book.postcards.single.type, DiaryPostcardType.encounter);
    });

    test('未知路线徒步降级为事实页（不崩溃，标题回退 routeId）', () async {
      final DateTime day = DateTime(2026, 12, 20, 9);
      final ProviderContainer container = _container(
        sessions: <FocusSession>[
          _hike(
            id: 's-unknown',
            routeId: 'no-such-route',
            startedLocal: day,
            endedLocal: day.add(const Duration(minutes: 25)),
            effectiveSeconds: 1500,
          ),
        ],
      );
      await _settle(container);

      final DiaryBook book = container.read(diaryBookProvider);
      final DiaryEntry entry = book.entries.single;
      expect(entry.id, 'diary-s-unknown');
      expect(entry.isFactOnly, isTrue);
      expect(entry.title, 'no-such-route');
      expect(entry.routeName, 'no-such-route');
      expect(entry.moments, isEmpty);
      expect(book.postcardCount, 1);
      expect(book.postcards.single.type, DiaryPostcardType.trip);
    });

    test('专注标签解析：徒步按 tagId、漫游经 sessionId 关联，缺失为 null', () async {
      final DateTime day = DateTime(2026, 12, 20, 9);
      const FocusTag tag = FocusTag(
        id: 'tag-read',
        name: '阅读',
        iconKey: FocusTagIcon.book,
        colorKey: TagColorKey.cobalt,
      );
      final ProviderContainer container = _container(
        focusTags: <FocusTag>[tag],
        sessions: <FocusSession>[
          _hike(
            id: 's-hike',
            startedLocal: day,
            endedLocal: day.add(const Duration(minutes: 30)),
            tagId: 'tag-read',
          ),
          _hike(
            id: 's-roam-session',
            routeId: 'roam:kyoto:seed-a',
            startedLocal: day,
            endedLocal: day.add(const Duration(minutes: 30)),
            tagId: 'tag-read',
          ),
        ],
        roamSessions: <RoamSession>[
          _roam(
            id: 'roam-linked',
            startedLocal: day,
            endedLocal: day.add(const Duration(minutes: 30)),
            sessionId: 's-roam-session',
          ),
        ],
      );
      await _settle(container);

      final DiaryBook book = container.read(diaryBookProvider);
      final Map<String, DiaryEntry> byId = <String, DiaryEntry>{
        for (final DiaryEntry entry in book.entries) entry.id: entry,
      };
      expect(byId['diary-s-hike']!.focusTag, isNotNull);
      expect(byId['diary-s-hike']!.focusTag!.id, 'tag-read');
      expect(byId['diary-s-hike']!.focusTag!.name, '阅读');
      expect(byId['diary-s-hike']!.focusTag!.colorKey, TagColorKey.cobalt);
      expect(
        byId['diary-roam-linked']!.focusTag,
        byId['diary-s-hike']!.focusTag,
      );
      expect(book.totalFocusMinutes, greaterThan(0));
    });

    test('目录未就绪时返回空书且加载态为真', () async {
      final Completer<TrailCatalog> pending = Completer<TrailCatalog>();
      final ProviderContainer container = _container(
        catalogFuture: pending.future,
        sessions: <FocusSession>[
          _hike(
            id: 's-1',
            startedLocal: DateTime(2026, 12, 20, 9),
            endedLocal: DateTime(2026, 12, 20, 9, 30),
          ),
        ],
      );
      await _waitFor<AsyncValue<Object?>>(
        container,
        sessionsProvider,
        (AsyncValue<Object?> v) => !v.isLoading,
      );
      expect(container.read(diaryLoadingProvider), isTrue);
      expect(container.read(diaryBookProvider).isEmpty, isTrue);
      expect(container.read(diaryErrorProvider), isNull);

      pending.complete(_catalog);
      await _settle(container);
      expect(container.read(diaryLoadingProvider), isFalse);
      expect(container.read(diaryBookProvider).entries, hasLength(1));
    });

    test('sessions 流失败时局部降级：漫游日记仍可用，错误可被感知', () async {
      final DateTime day = DateTime(2026, 12, 20, 9);
      final ProviderContainer container = _container(
        sessionsStream: Stream<List<FocusSession>>.error(StateError('boom')),
        roamSessions: <RoamSession>[
          _roam(
            id: 'roam-1',
            startedLocal: day,
            endedLocal: day.add(const Duration(minutes: 30)),
            encounters: <RoamEncounter>[_encounter()],
          ),
        ],
      );
      await _settle(container);

      expect(container.read(diaryErrorProvider), isA<StateError>());
      final DiaryBook book = container.read(diaryBookProvider);
      expect(book.entries.map((DiaryEntry e) => e.id).toList(), <String>[
        'diary-roam-1',
      ]);
      expect(book.postcardCount, 1);
    });
  });
}
