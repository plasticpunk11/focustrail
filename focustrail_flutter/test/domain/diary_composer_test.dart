import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/diary.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/diary_composer.dart';
import 'package:focustrail_flutter/domain/services/diary_postcard_composer.dart';
import 'package:focustrail_flutter/domain/services/roam_journal_copy.dart';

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

/// 与运行时 `roamJournalCopy(l10n)` 同结构的领域文案接口（中文基线）。
RoamJournalCopy _roamCopy() => const RoamJournalCopy(
  titleTemplate: '{place} · 漫无目的地走了一会儿',
  openingTemplate: '没有目的地，也没有要赶的路。{timeOfDay}从{place}出发。',
  closingTemplates: <String>['回到起点时，{place}已经安静下来。'],
  noEncounterLine: '这次没有特别记下什么，只是慢慢走了一段。',
  encounterTemplates: <RoamPoiCategory, List<String>>{
    RoamPoiCategory.cafe: <String>['路过「{name}」，咖啡香从门缝里飘出来。'],
    RoamPoiCategory.bookshop: <String>['路过「{name}」，在门口翻了几页书。'],
    RoamPoiCategory.sight: <String>['路过「{name}」，站了一会儿。'],
  },
  timeOfDayLabels: <RoamTimeOfDay, String>{
    RoamTimeOfDay.morning: '清晨',
    RoamTimeOfDay.afternoon: '午后',
    RoamTimeOfDay.evening: '傍晚',
    RoamTimeOfDay.night: '夜里',
  },
  weatherDefault: '微风',
  highlightsTitle: '沿途路过',
  routeDistanceLabel: _distance,
  totalDistanceLabel: _totalDistance,
  ticketTitleTemplate: '{region} · 漫游',
  categoryLabels: <RoamPoiCategory, String>{
    RoamPoiCategory.cafe: '咖啡',
    RoamPoiCategory.bookshop: '书店',
    RoamPoiCategory.sight: '风景',
  },
);

String _distance(String km) => '已漫游 $km 公里';
String _totalDistance(String km, int count) => '已漫游 $km 公里 · 路过 $count 处';

FocusSession _hike({
  required String id,
  String routeId = 'wugongshan-classic',
  required DateTime startedLocal,
  required DateTime endedLocal,
  required double effectiveSeconds,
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

RoamEncounter _encounter({
  required String poiId,
  required String name,
  required RoamPoiCategory category,
  required double atM,
}) => RoamEncounter(
  poiId: poiId,
  name: name,
  category: category,
  atM: atM,
  atSeconds: atM / 5,
  triggeredAt: DateTime.utc(2026, 12, 20, 9),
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
  String? routeSnapshotJson,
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
  routeSnapshotJson: routeSnapshotJson,
);

void main() {
  final TrailCatalog catalog = _loadFullCatalog();
  final RoamCatalog roamCatalog = _loadRoamCatalog();
  final DiaryComposer composer = DiaryComposer(catalog: catalog);
  final DateTime start = DateTime(2026, 12, 20, 9, 0);

  group('DiaryComposer.composeHike', () {
    test('拾光数量按 1 + floor((effective-600)/480) 且最多 4 段', () {
      for (final double effective in <double>[
        600,
        1079,
        1080,
        1800,
        2400,
        9999,
      ]) {
        final DiaryEntry? entry = composer.composeHike(
          _hike(
            id: 's-$effective',
            routeId: 'yubeng-trek',
            startedLocal: start,
            endedLocal: start.add(const Duration(minutes: 40)),
            effectiveSeconds: effective,
          ),
        );
        expect(entry, isNotNull);
        final int expected = (1 + ((effective - 600) / 480).floor()).clamp(
          1,
          4,
        );
        expect(
          entry!.moments,
          hasLength(expected),
          reason: 'effective=$effective',
        );
        expect(entry.isFactOnly, isFalse);
      }
    });

    test('短会话（< 600s 且 >= 180s）生成事实页，不伪造正文', () {
      final DiaryEntry? entry = composer.composeHike(
        _hike(
          id: 'short',
          startedLocal: start,
          endedLocal: start.add(const Duration(minutes: 5)),
          effectiveSeconds: 300,
          metersEarned: 900,
        ),
      );
      expect(entry, isNotNull);
      expect(entry!.isFactOnly, isTrue);
      expect(entry.moments, isEmpty);
      expect(entry.title, '武功山经典穿越');
      expect(entry.coverImage, isNotEmpty);
      expect(entry.weather, isEmpty);
      expect(entry.durationMinutes, 5);
      expect(entry.distanceM, 900);
      expect(entry.excerpt, isEmpty);
    });

    test('有效专注不足 180 秒不生成日记', () {
      final DiaryEntry? entry = composer.composeHike(
        _hike(
          id: 'tiny',
          startedLocal: start,
          endedLocal: start.add(const Duration(minutes: 2)),
          effectiveSeconds: 179,
        ),
      );
      expect(entry, isNull);
    });

    test('拾光时刻、进度、段索引、天气与文案对齐引擎规则', () {
      // 1800s → 3 段：i=0/1/2 落在 0.25/0.55/0.85，段索引 1/2/3。
      final DiaryEntry entry = composer.composeHike(
        _hike(
          id: 'full',
          startedLocal: start,
          endedLocal: start.add(const Duration(minutes: 35)),
          effectiveSeconds: 1800,
        ),
      )!;
      expect(entry.moments, hasLength(3));
      expect(entry.moments[0].timeLabel, '09:07');
      expect(entry.moments[1].timeLabel, '09:16');
      expect(entry.moments[2].timeLabel, '09:25');
      expect(entry.moments.map((DiaryMoment m) => m.segmentIndex), <int>[
        1,
        2,
        3,
      ]);
      // 天气 = weatherPool[i % length]（i=0 取段 1 pool[0]；i=1 取段 2 pool[1]）。
      expect(entry.moments[0].weather, '山脊薄雾');
      expect(entry.moments[1].weather, '高坡劲风');
      // 地点来自叙事段 placeLabel。
      expect(entry.moments[0].placeLabel, '发云界十万亩草甸');
      // 标题来自叙事段词池且不重复；正文 = sensory + reflection。
      expect(entry.title, entry.moments.first.title);
      expect(
        entry.moments.map((DiaryMoment m) => m.title).toSet(),
        hasLength(entry.moments.length),
      );
      for (final DiaryMoment moment in entry.moments) {
        expect(moment.content, isNotEmpty);
        expect(moment.photoUrl, isNotEmpty);
        expect(moment.elevationM, greaterThan(0));
      }
      expect(entry.weather, entry.moments.first.weather);
      expect(entry.visitOrdinal, 1);
      expect(entry.maxElevationM, isNotNull);
      final Route route = catalog.requireRoute('wugongshan-classic');
      expect(entry.track, route.coordinates);
      expect(entry.trackTotalMeters, route.totalMeters);
    });

    test('配图去重：同图片段回退到 narratives 中首个未用过的可用图片', () {
      final DiaryEntry entry = composer.composeHike(
        _hike(
          id: 'dedupe',
          startedLocal: start,
          endedLocal: start.add(const Duration(minutes: 35)),
          effectiveSeconds: 1800,
        ),
      )!;
      // 段 1 与段 3 的 photoUrl 相同（photo_ridge_sunrise），第 3 段应回退到段 0 的图。
      final Route route = catalog.requireRoute('wugongshan-classic');
      final List<String> urls = entry.moments
          .map((DiaryMoment m) => m.photoUrl)
          .toList();
      expect(urls.toSet(), hasLength(3));
      expect(urls, everyElement(isNot(contains(route.coverImage))));
    });

    test('缺叙事段的路线走通用拾光模板', () {
      final Route generic = catalog.routes.firstWhere(
        (Route r) => catalog.narrativesFor(r.id).isEmpty,
      );
      expect(catalog.genericSegments, isNotEmpty);
      final DiaryEntry entry = composer.composeHike(
        _hike(
          id: 'generic',
          routeId: generic.id,
          startedLocal: start,
          endedLocal: start.add(const Duration(minutes: 20)),
          effectiveSeconds: 1200,
        ),
      )!;
      expect(entry.isFactOnly, isFalse);
      expect(entry.moments, isNotEmpty);
      expect(entry.moments.first.photoUrl, generic.coverImage);
    });

    test('未知路线降级为事实页，使用 routeId 作标题，不崩溃', () {
      final DiaryEntry? entry = composer.composeHike(
        _hike(
          id: 'ghost',
          routeId: 'no-such-route',
          startedLocal: start,
          endedLocal: start.add(const Duration(minutes: 30)),
          effectiveSeconds: 1800,
          metersEarned: 3000,
        ),
      );
      expect(entry, isNotNull);
      expect(entry!.isFactOnly, isTrue);
      expect(entry.title, 'no-such-route');
      expect(entry.routeName, 'no-such-route');
      expect(entry.coverImage, isEmpty);
      expect(entry.moments, isEmpty);
      expect(entry.distanceM, 3000);
      expect(entry.durationMinutes, 30);
      expect(entry.track, isEmpty);
      expect(entry.trackTotalMeters, isNull);
    });

    test('跨午夜会话归属结束日（本地日历日）', () {
      final DiaryEntry? entry = composer.composeHike(
        _hike(
          id: 'midnight',
          startedLocal: DateTime(2026, 12, 20, 23, 30),
          endedLocal: DateTime(2026, 12, 21, 0, 20),
          effectiveSeconds: 2400,
        ),
      );
      expect(entry, isNotNull);
      expect(entry!.dateKey, '2026-12-21');
      expect(entry.startHm, '23:30');
      expect(entry.endHm, '00:20');
      // 拾光时刻跨午夜后仍取本地时刻。
      expect(entry.moments, isNotEmpty);
      expect(entry.moments.first.timeLabel, '23:40');
    });
  });

  group('DiaryComposer.composeRoam', () {
    test('漫游日记取快照 + 路过，正文句与路过按 poiId 对齐', () {
      final RoamSession session = _roam(
        startedLocal: DateTime(2026, 12, 20, 16, 20),
        endedLocal: DateTime(2026, 12, 20, 18, 5),
        encounters: <RoamEncounter>[
          _encounter(
            poiId: 'p1',
            name: '花见小路',
            category: RoamPoiCategory.sight,
            atM: 800,
          ),
          _encounter(
            poiId: 'p0',
            name: '鸭川咖啡',
            category: RoamPoiCategory.cafe,
            atM: 300,
          ),
        ],
      );
      final RoamPlace place = roamCatalog.placeById('kyoto')!;
      final DiaryEntry? entry = composer.composeRoam(
        session,
        copy: _roamCopy(),
        place: place,
      );
      expect(entry, isNotNull);
      expect(entry!.id, 'diary-${session.id}');
      expect(entry.kind, DiaryKind.roam);
      expect(entry.dateKey, '2026-12-20');
      expect(entry.title, contains('京都'));
      expect(entry.routeName, place.name);
      expect(entry.region, place.region);
      expect(entry.coverImage, place.coverAsset);
      expect(entry.opening, isNotEmpty);
      expect(entry.closing, isNotEmpty);
      expect(entry.isFactOnly, isFalse);
      expect(entry.moments, isEmpty);
      // 按里程正序重排。
      expect(entry.encounters.map((DiaryEncounter e) => e.poiId), <String>[
        'p0',
        'p1',
      ]);
      // 正文句来自 encounterLines（按里程顺序），不是兜底句。
      final String fallback = _roamCopy().noEncounterLine;
      for (final DiaryEncounter encounter in entry.encounters) {
        expect(encounter.line, isNot(fallback));
        expect(encounter.line, contains(encounter.name));
      }
      expect(entry.excerpt, entry.opening);
      expect(entry.visitOrdinal, isNull);
    });

    test('漫游路线快照坐标进入日记轨迹', () {
      final String snapshot = jsonEncode(<String, Object?>{
        'id': 'roam:kyoto:seed-a',
        'placeId': 'kyoto',
        'seed': 'seed-a',
        'targetM': 2600,
        'coordinates': <Map<String, Object?>>[
          <String, Object?>{'lat': 35.0, 'lng': 135.0, 'ele': 10},
          <String, Object?>{'lat': 35.001, 'lng': 135.001, 'ele': 12},
        ],
        'distanceM': 2600,
        'edgeIds': <String>[],
        'nodeIds': <String>[],
      });
      final RoamSession session = _roam(
        startedLocal: DateTime(2026, 12, 20, 16, 20),
        endedLocal: DateTime(2026, 12, 20, 18, 5),
        routeSnapshotJson: snapshot,
      );
      final DiaryEntry? entry = composer.composeRoam(
        session,
        copy: _roamCopy(),
        place: roamCatalog.placeById('kyoto'),
      );
      expect(entry, isNotNull);
      expect(entry!.track, hasLength(2));
      expect(entry.track.first.lat, 35.0);
      expect(entry.track.last.lng, 135.001);
    });

    test('路过超过 4 个不截断（正文只取 4 句，其余兜底）', () {
      final List<RoamEncounter> many = <RoamEncounter>[
        for (int i = 0; i < 7; i += 1)
          _encounter(
            poiId: 'poi-$i',
            name: '地点 $i',
            category: i.isEven ? RoamPoiCategory.cafe : RoamPoiCategory.sight,
            atM: 100.0 * (i + 1),
          ),
      ];
      final DiaryEntry entry = composer.composeRoam(
        _roam(
          startedLocal: start,
          endedLocal: start.add(const Duration(minutes: 30)),
          encounters: many,
        ),
        copy: _roamCopy(),
        place: roamCatalog.placeById('kyoto'),
      )!;
      expect(entry.encounters, hasLength(7));
      final String fallback = _roamCopy().noEncounterLine;
      final int withLine = entry.encounters
          .where((DiaryEncounter e) => e.line != fallback)
          .length;
      expect(withLine, 4);
      // 明信片张数也不截断。
      final List<DiaryPostcard> postcards = composeDiaryPostcards(<DiaryEntry>[
        entry,
      ]);
      expect(postcards, hasLength(7));
      expect(
        postcards.every(
          (DiaryPostcard p) => p.type == DiaryPostcardType.encounter,
        ),
        isTrue,
      );
    });

    test('同一 poiId 多次触发只保留首次，明信片不重复', () {
      final DiaryEntry entry = composer.composeRoam(
        _roam(
          startedLocal: start,
          endedLocal: start.add(const Duration(minutes: 30)),
          encounters: <RoamEncounter>[
            _encounter(
              poiId: 'p0',
              name: '咖啡店',
              category: RoamPoiCategory.cafe,
              atM: 300,
            ),
            _encounter(
              poiId: 'p0',
              name: '咖啡店',
              category: RoamPoiCategory.cafe,
              atM: 900,
            ),
          ],
        ),
        copy: _roamCopy(),
        place: roamCatalog.placeById('kyoto'),
      )!;
      expect(entry.encounters, hasLength(1));
      final List<DiaryPostcard> postcards = composeDiaryPostcards(<DiaryEntry>[
        entry,
      ]);
      expect(postcards, hasLength(1));
      expect(postcards.first.id, 'postcard-${entry.id}-enc-p0');
    });

    test('未知漫游地点降级为事实页不崩溃', () {
      final DiaryEntry entry = composer.composeRoam(
        _roam(
          id: 'roam-ghost',
          placeId: 'atlantis',
          startedLocal: start,
          endedLocal: start.add(const Duration(minutes: 25)),
          encounters: <RoamEncounter>[
            _encounter(
              poiId: 'p0',
              name: '某处',
              category: RoamPoiCategory.cafe,
              atM: 200,
            ),
          ],
        ),
        copy: _roamCopy(),
      )!;
      expect(entry.isFactOnly, isTrue);
      expect(entry.title, 'atlantis');
      expect(entry.routeName, 'atlantis');
      expect(entry.region, isEmpty);
      expect(entry.coverImage, isEmpty);
      expect(entry.opening, isNull);
      expect(entry.encounters, hasLength(1));
    });

    test('漫游有效专注不足阈值不生成', () {
      final DiaryEntry? entry = composer.composeRoam(
        _roam(
          startedLocal: start,
          endedLocal: start.add(const Duration(minutes: 2)),
          effectiveSeconds: 120,
          durationMinutes: 2,
        ),
        copy: _roamCopy(),
        place: roamCatalog.placeById('kyoto'),
      );
      expect(entry, isNull);
    });
  });

  group('buildDiaryBook', () {
    final DateTime day1 = DateTime(2026, 12, 18, 8, 0);
    final DateTime day2 = DateTime(2026, 12, 20, 9, 0);

    test('同一路线两次完成 → 两篇日记，第 N 次来按 endedAt 递增', () {
      final DiaryBook book = buildDiaryBook(
        sessions: <FocusSession>[
          _hike(
            id: 'late',
            startedLocal: day2,
            endedLocal: day2.add(const Duration(minutes: 30)),
            effectiveSeconds: 1800,
          ),
          _hike(
            id: 'early',
            startedLocal: day1,
            endedLocal: day1.add(const Duration(minutes: 30)),
            effectiveSeconds: 1800,
          ),
        ],
        roamSessions: const <RoamSession>[],
        catalog: catalog,
        roamCopy: _roamCopy(),
      );
      expect(book.entries, hasLength(2));
      // endedAt 倒序。
      expect(book.entries.first.sessionId, 'late');
      expect(book.entries.first.visitOrdinal, 2);
      expect(book.entries.last.visitOrdinal, 1);
      expect(
        book.byDate.keys,
        containsAll(<String>['2026-12-18', '2026-12-20']),
      );
    });

    test('排除漫游的 FocusSession（routeId 前缀或 id 命中 roamSession.sessionId）', () {
      final RoamSession roam = _roam(
        id: 'roam-1',
        startedLocal: day2,
        endedLocal: day2.add(const Duration(minutes: 30)),
        encounters: <RoamEncounter>[
          _encounter(
            poiId: 'p0',
            name: '咖啡店',
            category: RoamPoiCategory.cafe,
            atM: 200,
          ),
        ],
        sessionId: 'sess-linked',
      );
      final DiaryBook book = buildDiaryBook(
        sessions: <FocusSession>[
          _hike(
            id: 'sess-linked',
            routeId: 'kyoto',
            startedLocal: day2,
            endedLocal: day2.add(const Duration(minutes: 30)),
            effectiveSeconds: 1800,
          ),
          _hike(
            id: 'sess-prefixed',
            routeId: 'roam:kyoto:seed-a',
            startedLocal: day2,
            endedLocal: day2.add(const Duration(minutes: 30)),
            effectiveSeconds: 1800,
          ),
        ],
        roamSessions: <RoamSession>[roam],
        catalog: catalog,
        roamCopy: _roamCopy(),
        roamCatalog: roamCatalog,
      );
      expect(book.entries, hasLength(1));
      expect(book.entries.single.kind, DiaryKind.roam);
      expect(book.entries.single.id, 'diary-roam-1');
      expect(book.postcards, hasLength(1));
      expect(book.postcards.single.type, DiaryPostcardType.encounter);
    });

    test('不足阈值的会话全部过滤，空数据返回空书', () {
      final DiaryBook empty = buildDiaryBook(
        sessions: const <FocusSession>[],
        roamSessions: const <RoamSession>[],
        catalog: catalog,
        roamCopy: _roamCopy(),
      );
      expect(empty.isEmpty, isTrue);
      expect(empty.entries, isEmpty);
      expect(empty.postcards, isEmpty);
      expect(empty.byDate, isEmpty);
      expect(empty.photoCount, 0);

      final DiaryBook filtered = buildDiaryBook(
        sessions: <FocusSession>[
          _hike(
            id: 'tiny',
            startedLocal: day1,
            endedLocal: day1.add(const Duration(minutes: 1)),
            effectiveSeconds: 60,
          ),
        ],
        roamSessions: const <RoamSession>[],
        catalog: catalog,
        roamCopy: _roamCopy(),
      );
      expect(filtered.isEmpty, isTrue);
    });

    test('统计输出：日记数 / 明信片数 / 路过数 / 图片数', () {
      final RoamSession roam = _roam(
        id: 'roam-1',
        startedLocal: day2,
        endedLocal: day2.add(const Duration(minutes: 30)),
        encounters: <RoamEncounter>[
          _encounter(
            poiId: 'p0',
            name: '咖啡店',
            category: RoamPoiCategory.cafe,
            atM: 200,
          ),
          _encounter(
            poiId: 'p1',
            name: '书店',
            category: RoamPoiCategory.bookshop,
            atM: 500,
          ),
        ],
      );
      final DiaryBook book = buildDiaryBook(
        sessions: <FocusSession>[
          _hike(
            id: 'hike-1',
            startedLocal: day1,
            endedLocal: day1.add(const Duration(minutes: 30)),
            effectiveSeconds: 1800,
          ),
        ],
        roamSessions: <RoamSession>[roam],
        catalog: catalog,
        roamCopy: _roamCopy(),
        roamCatalog: roamCatalog,
      );
      expect(book.diaryCount, 2);
      expect(book.postcardCount, 3);
      expect(book.tripPostcardCount, 1);
      expect(book.encounterPostcardCount, 2);
      expect(book.encounterCount, 2);
      expect(book.photoCount, greaterThanOrEqualTo(2));
    });

    test('漫游无路过时明信片兜底 1 张行程卡', () {
      final DiaryBook book = buildDiaryBook(
        sessions: const <FocusSession>[],
        roamSessions: <RoamSession>[
          _roam(
            id: 'roam-empty',
            startedLocal: day2,
            endedLocal: day2.add(const Duration(minutes: 30)),
          ),
        ],
        catalog: catalog,
        roamCopy: _roamCopy(),
        roamCatalog: roamCatalog,
      );
      expect(book.entries, hasLength(1));
      expect(book.postcards, hasLength(1));
      final DiaryPostcard card = book.postcards.single;
      expect(card.id, 'postcard-diary-roam-empty-trip');
      expect(card.type, DiaryPostcardType.trip);
      expect(card.diaryKind, DiaryKind.roam);
      expect(card.message, book.entries.single.opening);
    });

    test('漫游地点名称可由 UI 注入本地化文案', () {
      final DiaryBook book = buildDiaryBook(
        sessions: const <FocusSession>[],
        roamSessions: <RoamSession>[
          _roam(
            id: 'roam-1',
            startedLocal: day2,
            endedLocal: day2.add(const Duration(minutes: 30)),
          ),
        ],
        catalog: catalog,
        roamCopy: _roamCopy(),
        roamCatalog: roamCatalog,
        roamLabel: (RoamSession session) =>
            const DiaryPlaceLabel(name: 'Kyoto', region: 'Kansai'),
      );
      final DiaryEntry entry = book.entries.single;
      expect(entry.routeName, 'Kyoto');
      expect(entry.region, 'Kansai');
      expect(entry.title, contains('Kyoto'));
    });

    test('稳定排序：同 endedAt 按 id 升序', () {
      final DiaryBook book = buildDiaryBook(
        sessions: <FocusSession>[
          _hike(
            id: 'b',
            startedLocal: day1,
            endedLocal: day1.add(const Duration(minutes: 30)),
            effectiveSeconds: 1800,
          ),
          _hike(
            id: 'a',
            routeId: 'yubeng-trek',
            startedLocal: day1,
            endedLocal: day1.add(const Duration(minutes: 30)),
            effectiveSeconds: 1800,
          ),
        ],
        roamSessions: const <RoamSession>[],
        catalog: catalog,
        roamCopy: _roamCopy(),
      );
      expect(book.entries.map((DiaryEntry e) => e.sessionId).toList(), <String>[
        'a',
        'b',
      ]);
    });
  });

  group('专注标签 / 图片列表 / 月汇总', () {
    const DiaryFocusTag tag = DiaryFocusTag(
      id: 'tag-read',
      name: '阅读',
      colorKey: TagColorKey.cobalt,
    );
    final DateTime day1 = DateTime(2026, 12, 18, 8, 0);
    final DateTime day2 = DateTime(2026, 12, 20, 9, 0);

    test('buildDiaryBook：徒步按 tagId、漫游经 sessionId 关联、缺失为 null', () {
      final DiaryBook book = buildDiaryBook(
        sessions: <FocusSession>[
          _hike(
            id: 'hike-tag',
            startedLocal: day1,
            endedLocal: day1.add(const Duration(minutes: 30)),
            effectiveSeconds: 1800,
            tagId: 'tag-read',
          ),
          _hike(
            id: 'roam-linked-session',
            startedLocal: day2,
            endedLocal: day2.add(const Duration(minutes: 30)),
            effectiveSeconds: 1800,
            tagId: 'tag-read',
          ),
          _hike(
            id: 'hike-no-tag',
            routeId: 'yubeng-trek',
            startedLocal: day1,
            endedLocal: day1.add(const Duration(minutes: 30)),
            effectiveSeconds: 1800,
          ),
        ],
        roamSessions: <RoamSession>[
          _roam(
            id: 'roam-tag',
            startedLocal: day2,
            endedLocal: day2.add(const Duration(minutes: 30)),
            sessionId: 'roam-linked-session',
          ),
          _roam(
            id: 'roam-plain',
            startedLocal: day1,
            endedLocal: day1.add(const Duration(minutes: 30)),
          ),
        ],
        catalog: catalog,
        roamCopy: _roamCopy(),
        roamCatalog: roamCatalog,
        focusTagFor: (String? tagId) => tagId == 'tag-read' ? tag : null,
      );
      final Map<String, DiaryEntry> byId = <String, DiaryEntry>{
        for (final DiaryEntry entry in book.entries) entry.id: entry,
      };
      expect(byId['diary-hike-tag']!.focusTag, tag);
      expect(byId['diary-roam-tag']!.focusTag, tag);
      expect(byId['diary-hike-no-tag']!.focusTag, isNull);
      expect(byId['diary-roam-plain']!.focusTag, isNull);
    });

    test('composeHike / composeRoam 透传 focusTag', () {
      final DiaryEntry hike = composer.composeHike(
        _hike(
          id: 'h-tag',
          startedLocal: day1,
          endedLocal: day1.add(const Duration(minutes: 30)),
          effectiveSeconds: 1800,
          tagId: 'tag-read',
        ),
        focusTag: tag,
      )!;
      expect(hike.focusTag, tag);
      final DiaryEntry roam = composer.composeRoam(
        _roam(
          id: 'r-tag',
          startedLocal: day2,
          endedLocal: day2.add(const Duration(minutes: 30)),
        ),
        copy: _roamCopy(),
        place: roamCatalog.placeById('kyoto'),
        focusTag: tag,
      )!;
      expect(roam.focusTag, tag);
    });

    test('imageUrls：徒步取拾光配图去重，空则回退封面；漫游取封面；事实页回退封面', () {
      final DiaryEntry hike = composer.composeHike(
        _hike(
          id: 'hike-img',
          startedLocal: day1,
          endedLocal: day1.add(const Duration(minutes: 35)),
          effectiveSeconds: 1800,
        ),
      )!;
      final List<String> momentPhotos = hike.moments
          .map((DiaryMoment m) => m.photoUrl)
          .toList();
      expect(hike.imageUrls, momentPhotos);
      expect(hike.imageUrls.toSet(), hasLength(hike.imageUrls.length));

      final DiaryEntry fact = composer.composeHike(
        _hike(
          id: 'hike-fact',
          startedLocal: day1,
          endedLocal: day1.add(const Duration(minutes: 5)),
          effectiveSeconds: 300,
        ),
      )!;
      expect(fact.isFactOnly, isTrue);
      expect(fact.imageUrls, <String>[fact.coverImage]);

      final RoamPlace kyoto = roamCatalog.placeById('kyoto')!;
      final DiaryEntry roam = composer.composeRoam(
        _roam(
          id: 'roam-img',
          startedLocal: day2,
          endedLocal: day2.add(const Duration(minutes: 30)),
        ),
        copy: _roamCopy(),
        place: kyoto,
      )!;
      expect(
        roam.imageUrls,
        kyoto.coverAsset.isEmpty
            ? const <String>[]
            : <String>[kyoto.coverAsset],
      );

      final DiaryEntry ghost = composer.composeHike(
        _hike(
          id: 'ghost-img',
          routeId: 'no-such-route',
          startedLocal: day1,
          endedLocal: day1.add(const Duration(minutes: 30)),
          effectiveSeconds: 1800,
        ),
      )!;
      expect(ghost.imageUrls, isEmpty);
    });

    test('summarizeDiaryMonth：按年月汇总篇数 / 专注分钟 / 里程，空月为 0', () {
      final List<DiaryEntry> list = <DiaryEntry>[
        composer.composeHike(
          _hike(
            id: 'd1',
            startedLocal: DateTime(2026, 12, 18, 9),
            endedLocal: DateTime(2026, 12, 18, 9, 40),
            effectiveSeconds: 2400,
            metersEarned: 4000,
          ),
        )!,
        composer.composeHike(
          _hike(
            id: 'd2',
            startedLocal: DateTime(2026, 12, 20, 9),
            endedLocal: DateTime(2026, 12, 20, 9, 30),
            effectiveSeconds: 1800,
            metersEarned: 2600,
          ),
        )!,
        composer.composeHike(
          _hike(
            id: 'd3',
            routeId: 'yubeng-trek',
            startedLocal: DateTime(2026, 11, 30, 9),
            endedLocal: DateTime(2026, 11, 30, 9, 30),
            effectiveSeconds: 1800,
            metersEarned: 2000,
          ),
        )!,
      ];
      final DiaryMonthSummary dec = summarizeDiaryMonth(list, 2026, 12);
      expect(dec.entryCount, 2);
      expect(dec.focusMinutes, 70);
      expect(dec.distanceM, 6600);
      final DiaryMonthSummary nov = summarizeDiaryMonth(list, 2026, 11);
      expect(nov.entryCount, 1);
      expect(nov.focusMinutes, 30);
      final DiaryMonthSummary empty = summarizeDiaryMonth(list, 2026, 10);
      expect(empty.entryCount, 0);
      expect(empty.focusMinutes, 0);
      expect(empty.distanceM, 0);
      expect(
        const DiaryBook(
          entries: <DiaryEntry>[],
          byDate: <String, List<DiaryEntry>>{},
          postcards: <DiaryPostcard>[],
        ).totalFocusMinutes,
        0,
      );
    });

    test('DiaryCalendarCell.focusMinutes：当天多篇累加专注分钟', () {
      final DiaryBook book = buildDiaryBook(
        sessions: <FocusSession>[
          _hike(
            id: 'same-day-a',
            startedLocal: DateTime(2026, 12, 20, 8),
            endedLocal: DateTime(2026, 12, 20, 8, 30),
            effectiveSeconds: 1800,
          ),
          _hike(
            id: 'same-day-b',
            routeId: 'yubeng-trek',
            startedLocal: DateTime(2026, 12, 20, 15),
            endedLocal: DateTime(2026, 12, 20, 15, 20),
            effectiveSeconds: 1200,
          ),
        ],
        roamSessions: const <RoamSession>[],
        catalog: catalog,
        roamCopy: _roamCopy(),
      );
      final DiaryCalendarMonth month = buildDiaryCalendarMonth(
        year: 2026,
        month: 12,
        byDate: book.byDate,
      );
      final DiaryCalendarCell day20 = month.cells
          .whereType<DiaryCalendarCell>()
          .firstWhere((DiaryCalendarCell c) => c.day == 20);
      expect(day20.entries, hasLength(2));
      expect(day20.focusMinutes, 50);
    });
  });

  group('时间流 / 日历分组', () {
    final List<DiaryEntry> entries = <DiaryEntry>[
      composer.composeHike(
        _hike(
          id: 'd2',
          startedLocal: DateTime(2026, 12, 20, 15, 0),
          endedLocal: DateTime(2026, 12, 20, 15, 40),
          effectiveSeconds: 1800,
        ),
      )!,
      composer.composeHike(
        _hike(
          id: 'd1a',
          routeId: 'yubeng-trek',
          startedLocal: DateTime(2026, 12, 20, 9, 0),
          endedLocal: DateTime(2026, 12, 20, 9, 40),
          effectiveSeconds: 1800,
        ),
      )!,
      composer.composeHike(
        _hike(
          id: 'd1b',
          startedLocal: DateTime(2026, 12, 18, 9, 0),
          endedLocal: DateTime(2026, 12, 18, 9, 40),
          effectiveSeconds: 600,
        ),
      )!,
      composer.composeHike(
        _hike(
          id: 'nov',
          startedLocal: DateTime(2026, 11, 30, 9, 0),
          endedLocal: DateTime(2026, 11, 30, 9, 40),
          effectiveSeconds: 600,
        ),
      )!,
    ];

    test('按年月分组，月内保留日分组与顺序', () {
      final List<DiaryMonthGroup> months = groupDiariesByMonth(entries);
      expect(months, hasLength(2));
      expect(months[0].year, 2026);
      expect(months[0].month, 12);
      expect(months[0].entryCount, 3);
      expect(months[0].dates, hasLength(2));
      expect(months[0].dates[0].dateKey, '2026-12-20');
      expect(months[0].dates[0].entries, hasLength(2));
      expect(months[0].dates[1].dateKey, '2026-12-18');
      expect(months[1].month, 11);
    });

    test('月历：周一首列补位、天数与四态数据正确', () {
      final Map<String, List<DiaryEntry>> byDate = <String, List<DiaryEntry>>{};
      for (final DiaryEntry entry in entries) {
        byDate.putIfAbsent(entry.dateKey, () => <DiaryEntry>[]).add(entry);
      }
      // 2026-12-01 是周二 → 补 1 格；12 月 31 天；合计 32 格补齐为 35。
      final DiaryCalendarMonth month = buildDiaryCalendarMonth(
        year: 2026,
        month: 12,
        byDate: byDate,
      );
      expect(month.cells.first, isNull);
      expect(month.cells.length % 7, 0);
      expect(month.cells.whereType<DiaryCalendarCell>(), hasLength(31));
      expect(month.entryCount, 3);
      final DiaryCalendarCell day20 = month.cells
          .whereType<DiaryCalendarCell>()
          .firstWhere((DiaryCalendarCell c) => c.day == 20);
      expect(day20.dateKey, '2026-12-20');
      expect(day20.entries, hasLength(2));
      expect(month.isEmpty, isFalse);

      final DiaryCalendarMonth emptyMonth = buildDiaryCalendarMonth(
        year: 2026,
        month: 10,
        byDate: byDate,
      );
      expect(emptyMonth.isEmpty, isTrue);
      expect(emptyMonth.entryCount, 0);
    });
  });
}
