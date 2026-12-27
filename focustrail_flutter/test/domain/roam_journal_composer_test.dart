import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/journal_entry.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/models/journal_render_ref.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_journal.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/trip_photo.dart';
import 'package:focustrail_flutter/domain/services/journal_composer.dart';
import 'package:focustrail_flutter/domain/services/roam_journal_composer.dart';
import 'package:focustrail_flutter/domain/services/roam_journal_copy.dart';
import 'package:focustrail_flutter/domain/services/roam_journal_trip_factory.dart';

import '../helpers/catalog_fixture.dart';
import '../support/roam_fixtures.dart';

RoamJournalCopy _copy() => const RoamJournalCopy(
  titleTemplate: '{place} · 漫无目的地走了一会儿',
  openingTemplate: '没有目的地，也没有要赶的路。{timeOfDay}从{place}出发，沿着小巷慢慢走。',
  closingTemplates: <String>[
    '原来不赶路的时候，{place}会把细节还给你。',
    '走着走着，{timeOfDay}的风就慢了下来。',
    '下次还想在{weather}里这样走一段。',
  ],
  noEncounterLine: '这次没有特别记下什么，只是慢慢走了一段。',
  encounterTemplates: <RoamPoiCategory, List<String>>{
    RoamPoiCategory.cafe: <String>[
      '路过「{name}」，咖啡香从门缝里飘出来，忍不住停下喝了一杯。',
      '路过「{name}」，推门进去点了杯热咖啡，坐在窗边发了会儿呆。',
    ],
    RoamPoiCategory.bookshop: <String>[
      '路过「{name}」，在门口翻了几页书，记下了下次要来的书名。',
      '路过「{name}」，旧书页的味道让人放慢了脚步。',
    ],
    RoamPoiCategory.sight: <String>[
      '路过「{name}」，站了一会儿，把眼前的风景记在心里。',
      '路过「{name}」，风把衣角吹起来，忍不住多看了两眼。',
    ],
    RoamPoiCategory.heritage: <String>[
      '路过「{name}」，抬头看了看老建筑的窗檐。',
      '路过「{name}」，墙上的光影让人停了停。',
    ],
    RoamPoiCategory.park: <String>['路过「{name}」，树影落在小路上，走得很轻。'],
  },
  timeOfDayLabels: <RoamTimeOfDay, String>{
    RoamTimeOfDay.morning: '清晨',
    RoamTimeOfDay.afternoon: '午后',
    RoamTimeOfDay.evening: '傍晚',
    RoamTimeOfDay.night: '夜里',
  },
  weatherDefault: '微风',
  highlightsTitle: '沿途路过',
  routeDistanceLabel: _routeDistance,
  totalDistanceLabel: _totalDistance,
  ticketTitleTemplate: '{region} · 漫游',
  categoryLabels: <RoamPoiCategory, String>{
    RoamPoiCategory.cafe: '咖啡',
    RoamPoiCategory.bookshop: '书店',
    RoamPoiCategory.sight: '风景',
    RoamPoiCategory.heritage: '老建筑',
    RoamPoiCategory.park: '公园',
  },
);

String _routeDistance(String km) => '已漫游 $km 公里';
String _totalDistance(String km, int count) => '已漫游 $km 公里 · 路过 $count 处';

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
  atSeconds: atM / 100 * 60,
  triggeredAt: DateTime.utc(2026, 12, 27, 10),
);

RoamRoute _route({String seed = 'seed-a'}) => RoamRoute(
  id: 'roam:test:$seed',
  placeId: 'test',
  seed: seed,
  targetM: 1800,
  coordinates: const <LatLngPoint>[
    LatLngPoint(lat: 48.8566, lng: 2.3522, ele: 0),
    LatLngPoint(lat: 48.857, lng: 2.353, ele: 0),
  ],
  distanceM: 1200,
  edgeIds: const <String>['e0', 'e1'],
  nodeIds: const <String>['n0', 'n1', 'n2'],
  encounters: const <RoamEncounterSeed>[],
  graphVersion: kRoamGraphVersion,
  algorithmVersion: kRoamAlgorithmVersion,
);

RoamSession _session({
  String seed = 'seed-a',
  String? startedAt,
  List<RoamEncounter> encounters = const <RoamEncounter>[],
  String? routeSnapshotJson,
}) => RoamSession(
  id: 'roam-sess-1',
  routeId: 'roam:test:$seed',
  placeId: 'test',
  seed: seed,
  graphVersion: kRoamGraphVersion,
  algorithmVersion: kRoamAlgorithmVersion,
  startedAt: startedAt ?? DateTime(2026, 12, 27, 9).toUtc().toIso8601String(),
  endedAt: '2026-12-27T02:15:00.000Z',
  distanceM: 1200,
  effectiveSeconds: 900,
  durationMinutes: 15,
  timerMode: 'countdown',
  encounters: encounters,
  routeSnapshotJson: routeSnapshotJson,
);

void main() {
  const RoamJournalComposer composer = RoamJournalComposer();
  final RoamJournalCopy copy = _copy();

  group('RoamJournalComposer', () {
    test('同 seed 可复现，槽位全部替换', () {
      final RoamSession session = _session(
        encounters: <RoamEncounter>[
          _encounter(
            poiId: 'p0',
            name: 'Café de Flore',
            category: RoamPoiCategory.cafe,
            atM: 200,
          ),
          _encounter(
            poiId: 'p1',
            name: 'Shakespeare and Company',
            category: RoamPoiCategory.bookshop,
            atM: 600,
          ),
        ],
        routeSnapshotJson: jsonEncode(_route().toJson()),
      );
      final RoamJournalDraft a = composer.compose(
        place: testRoamPlace(),
        session: session,
        copy: copy,
      );
      final RoamJournalDraft b = composer.compose(
        place: testRoamPlace(),
        session: session,
        copy: copy,
      );
      expect(a.title, b.title);
      expect(a.opening, b.opening);
      expect(a.encounterLines, b.encounterLines);
      expect(a.closing, b.closing);
      expect(a.title, contains('测试'));
      expect(a.opening, contains('清晨'));
      expect(a.opening, contains('测试'));
      expect(a.fullText, isNot(contains('{')));
      expect(a.encounterLines, hasLength(2));
      expect(a.encounterLines[0], contains('Café de Flore'));
      expect(a.encounterLines[1], contains('Shakespeare and Company'));
      expect(a.routeCoordinates, hasLength(2));
      expect(a.timeOfDay, RoamTimeOfDay.morning);
    });

    test('超过 4 个 encounter 时优先咖啡/面包/书店/风景/老建筑并按里程排序', () {
      final List<RoamEncounter> encounters = <RoamEncounter>[
        _encounter(
          poiId: 'p1',
          name: '小公园',
          category: RoamPoiCategory.park,
          atM: 100,
        ),
        _encounter(
          poiId: 'p2',
          name: '咖啡店',
          category: RoamPoiCategory.cafe,
          atM: 200,
        ),
        _encounter(
          poiId: 'p3',
          name: '甜品店',
          category: RoamPoiCategory.sweets,
          atM: 300,
        ),
        _encounter(
          poiId: 'p4',
          name: '书店',
          category: RoamPoiCategory.bookshop,
          atM: 400,
        ),
        _encounter(
          poiId: 'p5',
          name: '老建筑',
          category: RoamPoiCategory.heritage,
          atM: 500,
        ),
        _encounter(
          poiId: 'p6',
          name: '观景点',
          category: RoamPoiCategory.sight,
          atM: 600,
        ),
      ];
      final RoamJournalDraft draft = composer.compose(
        place: testRoamPlace(),
        session: _session(encounters: encounters),
        copy: copy,
      );
      expect(draft.encounters, hasLength(4));
      expect(
        draft.encounters.map((RoamEncounter e) => e.poiId).toList(),
        <String>['p2', 'p4', 'p5', 'p6'],
      );
      expect(
        draft.encounters.map((RoamEncounter e) => e.atM).toList(),
        <double>[200, 400, 500, 600],
      );
    });

    test('没有路过时使用兜底句，encounters 为空', () {
      final RoamJournalDraft draft = composer.compose(
        place: testRoamPlace(),
        session: _session(),
        copy: copy,
      );
      expect(draft.encounters, isEmpty);
      expect(draft.encounterLines, <String>[copy.noEncounterLine]);
      expect(draft.fullText, contains(copy.noEncounterLine));
    });

    test('时段按本地开始时刻推导', () {
      String localIso(int hour) =>
          DateTime(2026, 12, 27, hour).toUtc().toIso8601String();
      RoamTimeOfDay timeOf(String iso) => composer
          .compose(
            place: testRoamPlace(),
            session: _session(startedAt: iso),
            copy: copy,
          )
          .timeOfDay;
      expect(timeOf(localIso(8)), RoamTimeOfDay.morning);
      expect(timeOf(localIso(14)), RoamTimeOfDay.afternoon);
      expect(timeOf(localIso(19)), RoamTimeOfDay.evening);
      expect(timeOf(localIso(23)), RoamTimeOfDay.night);
    });

    test('composeFromSnapshot 与 compose 结果一致', () {
      final RoamSession session = _session(
        encounters: <RoamEncounter>[
          _encounter(
            poiId: 'p0',
            name: '咖啡店',
            category: RoamPoiCategory.cafe,
            atM: 200,
          ),
        ],
        routeSnapshotJson: jsonEncode(_route().toJson()),
      );
      final RoamJournalDraft direct = composer.compose(
        place: testRoamPlace(),
        session: session,
        copy: copy,
      );
      final RoamJournalSnapshot snapshot = RoamJournalSnapshot.fromSession(
        session,
        place: testRoamPlace(),
      );
      final RoamJournalDraft rebuilt = composer.composeFromSnapshot(
        snapshot: snapshot,
        copy: copy,
      );
      expect(rebuilt.title, direct.title);
      expect(rebuilt.opening, direct.opening);
      expect(rebuilt.encounterLines, direct.encounterLines);
      expect(rebuilt.closing, direct.closing);
      expect(rebuilt.routeCoordinates, direct.routeCoordinates);
    });

    test('损坏的 routeSnapshotJson 不影响手账生成', () {
      final RoamJournalDraft draft = composer.compose(
        place: testRoamPlace(),
        session: _session(routeSnapshotJson: '{not json'),
        copy: copy,
      );
      expect(draft.routeCoordinates, isEmpty);
      expect(draft.title, isNotEmpty);
    });
  });

  group('RoamJournalSnapshot / TripData', () {
    test('快照 JSON 往返', () {
      final RoamSession session = _session(
        encounters: <RoamEncounter>[
          _encounter(
            poiId: 'p0',
            name: '咖啡店',
            category: RoamPoiCategory.cafe,
            atM: 200,
          ),
        ],
      );
      final RoamJournalSnapshot snapshot = RoamJournalSnapshot.fromSession(
        session,
        place: testRoamPlace(),
      );
      final RoamJournalSnapshot roundTrip = RoamJournalSnapshot.fromJson(
        (jsonDecode(jsonEncode(snapshot.toJson())) as Map)
            .cast<String, dynamic>(),
      );
      expect(roundTrip, snapshot);
      expect(roundTrip.sessionId, 'roam-sess-1');
    });

    test('RoamSession.copyWith 可回写 journalPageId', () {
      final RoamSession session = _session();
      final RoamSession updated = session.copyWith(journalPageId: 'page-1');
      expect(updated.journalPageId, 'page-1');
      expect(updated.id, session.id);
      expect(updated.routeId, session.routeId);
      expect(updated.encounters, session.encounters);
    });

    test('buildRoamJournalTripData 映射路过/轨迹/快照并可 JSON 往返', () {
      final RoamSession session = _session(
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
            atM: 800,
          ),
        ],
        routeSnapshotJson: jsonEncode(_route().toJson()),
      );
      final RoamJournalDraft draft = composer.compose(
        place: testRoamPlace(),
        session: session,
        copy: copy,
      );
      final TripData trip = buildRoamJournalTripData(
        place: testRoamPlace(),
        session: session,
        draft: draft,
        copy: copy,
      );
      expect(trip.id, session.routeId);
      expect(trip.title, draft.title);
      expect(trip.location, '测试区');
      expect(trip.roam, isNotNull);
      expect(trip.roam!.placeId, 'test');
      expect(trip.routeStops, hasLength(2));
      expect(trip.routeStops.first.name, '咖啡店');
      expect(trip.routeStops.last.name, '书店');
      expect(trip.routeStops.first.x, lessThan(trip.routeStops.last.x));
      expect(trip.schedule, hasLength(2));
      expect(trip.schedule.first.sub, '咖啡');
      expect(trip.highlights.first, contains('路过 2 处'));
      expect(trip.editorialProse, draft.fullText);
      expect(trip.photos, hasLength(1));
      expect(trip.photos.first.src, testRoamPlace().coverAsset);

      final TripData roundTrip = TripData.fromJson(
        (jsonDecode(jsonEncode(trip.toJson())) as Map).cast<String, dynamic>(),
      );
      expect(roundTrip, trip);
    });
  });

  group('JournalRenderRef roam 分支', () {
    final catalog = loadCatalogFromDisk();
    final JournalComposer journalComposer = JournalComposer(catalog: catalog);

    JournalRenderRef roamRef() {
      final RoamSession session = _session(
        encounters: <RoamEncounter>[
          _encounter(
            poiId: 'p0',
            name: '咖啡店',
            category: RoamPoiCategory.cafe,
            atM: 200,
          ),
        ],
        routeSnapshotJson: jsonEncode(_route().toJson()),
      );
      return JournalRenderRef(
        kind: 'roam',
        routeId: session.routeId,
        seg: 0,
        moment: 0,
        contentVersion: catalog.contentVersion,
        roam: RoamJournalSnapshot.fromSession(session, place: testRoamPlace()),
      );
    }

    test('renderRef JSON 往返保留 roam 快照', () {
      final JournalRenderRef ref = roamRef();
      final JournalRenderRef? decoded = JournalRenderRef.decode(ref.encode());
      expect(decoded, isNotNull);
      expect(decoded!.kind, 'roam');
      expect(decoded.roam, ref.roam);
    });

    test('localizeEntry 用 RoamJournalComposer 按当前文案重建', () {
      final JournalRenderRef ref = roamRef();
      final JournalEntry entry = JournalEntry(
        id: 'journal-roam-1',
        routeId: ref.routeId,
        title: '旧标题',
        content: '旧正文',
        mood: 'calm',
        weather: '',
        createdAt: '2026-12-27T02:00:00.000Z',
        locationLabel: '旧位置',
        elevationM: 0,
        sessionId: 'sess-1',
        isAutoGenerated: true,
        renderRef: ref.encode(),
      );
      final JournalEntry localized = journalComposer.localizeEntry(
        entry,
        roamCopy: copy,
      );
      expect(localized.title, isNot('旧标题'));
      expect(localized.content, contains('咖啡店'));
      expect(localized.locationLabel, '测试 · 测试区');
    });

    test('localizePhoto 使用 roam 分支且不查 TrailCatalog', () {
      final JournalRenderRef ref = roamRef();
      final TripPhoto photo = TripPhoto(
        id: 'photo-roam-1',
        routeId: ref.routeId,
        imageUrl: 'cover.png',
        caption: '旧说明',
        locationLabel: '旧位置',
        elevationM: 0,
        takenAt: '2026-12-27T02:00:00.000Z',
        sessionId: 'sess-1',
        isAutoGenerated: true,
        renderRef: ref.encode(),
      );
      final TripPhoto localized = journalComposer.localizePhoto(
        photo,
        roamCopy: copy,
      );
      expect(localized.caption, contains('咖啡店'));
      expect(localized.locationLabel, '测试');
    });

    test('缺少 roamCopy 或快照时回退存储文本', () {
      final JournalRenderRef ref = roamRef();
      final JournalEntry entry = JournalEntry(
        id: 'journal-roam-1',
        routeId: ref.routeId,
        title: '旧标题',
        content: '旧正文',
        mood: 'calm',
        weather: '',
        createdAt: '2026-12-27T02:00:00.000Z',
        locationLabel: '旧位置',
        elevationM: 0,
        sessionId: 'sess-1',
        isAutoGenerated: true,
        renderRef: ref.encode(),
      );
      expect(journalComposer.localizeEntry(entry).content, '旧正文');

      final JournalRenderRef noSnapshot = JournalRenderRef(
        kind: 'roam',
        routeId: ref.routeId,
        seg: 0,
        moment: 0,
        contentVersion: catalog.contentVersion,
      );
      final JournalEntry entry2 = entry.copyWith(
        renderRef: noSnapshot.encode(),
      );
      expect(
        journalComposer.localizeEntry(entry2, roamCopy: copy).content,
        '旧正文',
      );
    });
  });
}
