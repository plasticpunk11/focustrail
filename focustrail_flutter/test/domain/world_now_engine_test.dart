import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/world_now.dart';
import 'package:focustrail_flutter/domain/models/world_postcard_record.dart';
import 'package:focustrail_flutter/domain/services/world_now_engine.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  final TrailCatalog catalog = loadFullCatalogFromDisk();
  final WorldNowEngine engine = WorldNowEngine(catalog: catalog);
  final WorldPlace alaska = catalog.worldNow.placeById('alaska')!;

  group('localTimeAt / DST', () {
    test('阿拉斯加冬季 UTC-9、夏季 UTC-8', () {
      final DateTime winter = engine.localTimeAt(
        alaska,
        DateTime.utc(2026, 1, 15, 18),
      );
      expect(winter.hour, 9);
      final DateTime summer = engine.localTimeAt(
        alaska,
        DateTime.utc(2026, 7, 15, 18),
      );
      expect(summer.hour, 10);
    });

    test('美国 DST 边界：2026-03-08 07:00 UTC 切换', () {
      final DateTime before = engine.localTimeAt(
        alaska,
        DateTime.utc(2026, 3, 8, 6, 59),
      );
      final DateTime after = engine.localTimeAt(
        alaska,
        DateTime.utc(2026, 3, 8, 7),
      );
      expect(before.hour, 21);
      expect(before.day, 7);
      expect(after.hour, 23);
      expect(after.day, 7);
    });

    test('欧洲 DST 边界：2026-03-29 01:00 UTC 切换', () {
      final WorldPlace norway = catalog.worldNow.placeById('norway-fjord')!;
      final DateTime before = engine.localTimeAt(
        norway,
        DateTime.utc(2026, 3, 29, 0, 59),
      );
      final DateTime after = engine.localTimeAt(
        norway,
        DateTime.utc(2026, 3, 29, 1),
      );
      expect(before.hour, 1);
      expect(after.hour, 3);
    });

    test('南半球 DST：新西兰 1 月处于夏令时', () {
      final WorldPlace nz = catalog.worldNow.placeById('new-zealand')!;
      final DateTime jan = engine.localTimeAt(nz, DateTime.utc(2026, 1, 15, 0));
      final DateTime jul = engine.localTimeAt(nz, DateTime.utc(2026, 7, 15, 0));
      expect(jan.hour, 13);
      expect(jul.hour, 12);
    });
  });

  group('eventFor / ambientLine', () {
    test('按月份选当季事件', () {
      expect(engine.eventFor(alaska, 1, 'day')?.id, 'alaska-cod-run');
      expect(engine.eventFor(alaska, 7, 'day')?.id, 'alaska-midnight-sun');
    });

    test('无事件返回 null', () {
      final TrailCatalog emptyEvents = TrailCatalog(
        routes: catalog.routes,
        focusTags: catalog.focusTags,
        narratives: catalog.narratives,
        landmarks: catalog.landmarks,
        regionPresets: catalog.regionPresets,
        routeShortPlaceLabels: catalog.routeShortPlaceLabels,
        dayparts: catalog.dayparts,
        genericSegments: catalog.genericSegments,
        worldNow: WorldNowCatalog(
          places: catalog.worldNow.places,
          almanac: const <WorldAlmanacEvent>[],
          templates: catalog.worldNow.templates,
          encouragements: catalog.worldNow.encouragements,
        ),
      );
      final WorldNowEngine emptyEngine = WorldNowEngine(catalog: emptyEvents);
      expect(emptyEngine.eventFor(alaska, 1, 'day'), isNull);
      expect(emptyEngine.ambientLine(DateTime.utc(2026, 1, 15, 18), 0), isNull);
      expect(
        emptyEngine.exploreMoments(DateTime.utc(2026, 1, 15, 18)),
        isEmpty,
      );
    });

    test('ambientLine 返回地点 / 当地时刻 / 事件 / 文案', () {
      final WorldMoment? moment = engine.ambientLine(
        DateTime.utc(2026, 1, 15, 18),
        0,
      );
      expect(moment, isNotNull);
      expect(moment!.place.id, 'alaska');
      expect(moment.localTime.hour, 9);
      expect(moment.event, isNotNull);
      expect(moment.text, contains('阿拉斯加'));
      expect(moment.text, contains('09:00'));
    });
  });

  group('exploreMoments / rotationIndex', () {
    test('只返回世界地点 3–5 条，不含路线沿途地点', () {
      final List<WorldMoment> moments = engine.exploreMoments(
        DateTime.utc(2026, 1, 15, 18),
      );
      expect(moments.length, inInclusiveRange(3, 5));
      for (final WorldMoment moment in moments) {
        expect(moment.place.isWorld, isTrue);
        expect(moment.place.isRoute, isFalse);
      }
    });

    test('rotationIndex 确定性且按 7 秒槽位变化', () {
      final DateTime t = DateTime.utc(2026, 1, 15, 18, 0, 0);
      expect(engine.rotationIndex(t, 5), engine.rotationIndex(t, 5));
      expect(
        engine.rotationIndex(t, 5),
        isNot(engine.rotationIndex(t.add(const Duration(seconds: 7)), 5)),
      );
      expect(engine.rotationIndex(t, 0), 0);
    });
  });

  group('postcard', () {
    final Route shortRoute = catalog.requireRoute('xiangshan-loop');
    final Route mediumRoute = catalog.requireRoute('kailash-kora');
    final Route longRoute = catalog.requireRoute('kula-kangri');

    test('按路线长度分级间隔', () {
      expect(engine.postcardIntervalFor(shortRoute), 1);
      expect(engine.postcardIntervalFor(mediumRoute), 2);
      expect(engine.postcardIntervalFor(longRoute), 3);
    });

    test('shouldGeneratePostcard 按完成次数取模', () {
      expect(
        engine.shouldGeneratePostcard(route: shortRoute, finishedCount: 1),
        isTrue,
      );
      expect(
        engine.shouldGeneratePostcard(route: mediumRoute, finishedCount: 1),
        isFalse,
      );
      expect(
        engine.shouldGeneratePostcard(route: mediumRoute, finishedCount: 2),
        isTrue,
      );
      expect(
        engine.shouldGeneratePostcard(route: longRoute, finishedCount: 3),
        isTrue,
      );
      expect(
        engine.shouldGeneratePostcard(route: longRoute, finishedCount: 0),
        isFalse,
      );
    });

    test('postcardFor 确定性、地球角度、优先路线沿途地点', () {
      final DateTime completedAt = DateTime.utc(2026, 1, 15, 18);
      final WorldPostcardData? first = engine.postcardFor(
        completedAt: completedAt,
        effectiveSeconds: 45 * 60,
        route: catalog.requireRoute('wugongshan-classic'),
        completionCount: 1,
      );
      final WorldPostcardData? second = engine.postcardFor(
        completedAt: completedAt,
        effectiveSeconds: 45 * 60,
        route: catalog.requireRoute('wugongshan-classic'),
        completionCount: 1,
      );
      expect(first, isNotNull);
      expect(first, second);
      expect(first!.earthDegrees, closeTo(11.25, 1e-9));
      expect(first.minutes, 45);
      expect(first.place.isRoute, isTrue);
      expect(first.place.routeIds, contains('wugongshan-classic'));
      expect(first.frontText, contains('45'));
      expect(first.frontText, contains('11.25'));
      expect(first.frontText, contains(first.place.shortLabel));
    });

    test('超过路线沿途地点数量后与世界地点轮换', () {
      final WorldPostcardData? data = engine.postcardFor(
        completedAt: DateTime.utc(2026, 1, 15, 18),
        effectiveSeconds: 30 * 60,
        route: catalog.requireRoute('wugongshan-classic'),
        completionCount: 99,
      );
      expect(data, isNotNull);
      expect(data!.place.isWorld, isTrue);
    });

    test('空目录返回 null', () {
      final TrailCatalog emptyWorld = TrailCatalog(
        routes: catalog.routes,
        focusTags: catalog.focusTags,
        narratives: catalog.narratives,
        landmarks: catalog.landmarks,
        regionPresets: catalog.regionPresets,
        routeShortPlaceLabels: catalog.routeShortPlaceLabels,
        dayparts: catalog.dayparts,
        genericSegments: catalog.genericSegments,
        worldNow: WorldNowCatalog.empty,
      );
      final WorldNowEngine emptyEngine = WorldNowEngine(catalog: emptyWorld);
      expect(
        emptyEngine.postcardFor(
          completedAt: DateTime.utc(2026, 1, 15, 18),
          effectiveSeconds: 600,
          route: shortRoute,
          completionCount: 1,
        ),
        isNull,
      );
    });
  });

  group('WorldNowCatalog validation', () {
    test('重复地点 id / 非法月份 / 缺模板 fail-fast', () {
      final Map<String, dynamic> raw = <String, dynamic>{
        'places': <dynamic>[
          <String, dynamic>{
            'id': 'p1',
            'name': 'P1',
            'shortLabel': 'P1',
            'countryCode': 'CN',
            'lat': 30,
            'lng': 120,
            'utcOffsetMinutes': 480,
            'region': '测试',
            'scope': 'world',
            'motifKey': 'mountain',
            'palette': <String, dynamic>{
              'dawn': <String, dynamic>{
                'skyTop': '#000000',
                'skyBottom': '#111111',
                'ink': '#FFFFFF',
                'accent': '#CCCCCC',
              },
              'day': <String, dynamic>{
                'skyTop': '#000000',
                'skyBottom': '#111111',
                'ink': '#FFFFFF',
                'accent': '#CCCCCC',
              },
              'dusk': <String, dynamic>{
                'skyTop': '#000000',
                'skyBottom': '#111111',
                'ink': '#FFFFFF',
                'accent': '#CCCCCC',
              },
              'night': <String, dynamic>{
                'skyTop': '#000000',
                'skyBottom': '#111111',
                'ink': '#FFFFFF',
                'accent': '#CCCCCC',
              },
            },
          },
          <String, dynamic>{
            'id': 'p1',
            'name': 'P1b',
            'shortLabel': 'P1b',
            'countryCode': 'CN',
            'lat': 30,
            'lng': 120,
            'utcOffsetMinutes': 480,
            'region': '测试',
            'scope': 'world',
            'motifKey': 'mountain',
            'palette': <String, dynamic>{
              'dawn': <String, dynamic>{
                'skyTop': '#000000',
                'skyBottom': '#111111',
                'ink': '#FFFFFF',
                'accent': '#CCCCCC',
              },
              'day': <String, dynamic>{
                'skyTop': '#000000',
                'skyBottom': '#111111',
                'ink': '#FFFFFF',
                'accent': '#CCCCCC',
              },
              'dusk': <String, dynamic>{
                'skyTop': '#000000',
                'skyBottom': '#111111',
                'ink': '#FFFFFF',
                'accent': '#CCCCCC',
              },
              'night': <String, dynamic>{
                'skyTop': '#000000',
                'skyBottom': '#111111',
                'ink': '#FFFFFF',
                'accent': '#CCCCCC',
              },
            },
          },
        ],
        'almanac': <dynamic>[
          <String, dynamic>{
            'id': 'e1',
            'placeId': 'p1',
            'months': <int>[13],
            'dayparts': <String>['day'],
            'title': 'T',
            'line': 'L',
            'kind': 'vista',
            'sourceNote': 'S',
          },
        ],
        'templates': <String, dynamic>{'ambient': '{place}'},
        'encouragements': <dynamic>[],
      };
      expect(
        () => WorldNowCatalog.fromJson(raw),
        throwsA(isA<WorldNowValidationException>()),
      );
    });
  });

  group('postcardFromRecord', () {
    test('从持久化记录还原明信片数据', () {
      final Route route = catalog.requireRoute('wugongshan-classic');
      final WorldPostcardData data = engine.postcardFor(
        completedAt: DateTime.utc(2026, 1, 15, 18),
        effectiveSeconds: 45 * 60,
        route: route,
        completionCount: 1,
      )!;
      final WorldPostcardRecord record = WorldPostcardRecord(
        id: 'p1',
        routeId: route.id,
        trekId: 't1',
        completionCount: 1,
        placeId: data.place.id,
        eventId: data.event?.id,
        effectiveSeconds: 45 * 60,
        frontText: data.frontText,
        createdAt: data.completedAt.toUtc().toIso8601String(),
      );
      final WorldPostcardData? restored = engine.postcardFromRecord(
        record,
        route: route,
      );
      expect(restored, isNotNull);
      expect(restored!.place, data.place);
      expect(restored.event, data.event);
      expect(restored.frontText, data.frontText);
      expect(restored.minutes, data.minutes);
      expect(restored.earthDegrees, data.earthDegrees);
      expect(restored.routeName, route.name);
    });

    test('未知地点返回 null', () {
      const WorldPostcardRecord record = WorldPostcardRecord(
        id: 'p2',
        routeId: 'r',
        trekId: 't',
        completionCount: 1,
        placeId: 'missing',
        createdAt: '2026-01-15T18:00:00.000Z',
      );
      expect(engine.postcardFromRecord(record), isNull);
    });

    test('记录缺 eventId / frontText 时回退事件与模板，route 可缺省', () {
      const WorldPostcardRecord record = WorldPostcardRecord(
        id: 'p3',
        routeId: 'wugongshan-classic',
        trekId: 't3',
        completionCount: 1,
        placeId: 'alaska',
        effectiveSeconds: 1800,
        createdAt: '2026-01-15T18:00:00.000Z',
      );
      final WorldPostcardData? restored = engine.postcardFromRecord(record);
      expect(restored, isNotNull);
      expect(restored!.event?.id, 'alaska-cod-run');
      expect(restored.routeName, 'wugongshan-classic');
      expect(restored.distanceKm, 0);
      expect(restored.minutes, 30);
      expect(restored.frontText, contains('7.5'));
    });

    test('记录 eventId 未知时回退按当地时段选事件', () {
      const WorldPostcardRecord record = WorldPostcardRecord(
        id: 'p4',
        routeId: 'r',
        trekId: 't',
        completionCount: 1,
        placeId: 'alaska',
        eventId: 'missing-event',
        effectiveSeconds: 600,
        createdAt: '2026-01-15T18:00:00.000Z',
      );
      final WorldPostcardData? restored = engine.postcardFromRecord(record);
      expect(restored?.event?.id, 'alaska-cod-run');
    });

    test('仅路线沿途地点时按完成次数在沿途地点中轮换', () {
      final WorldPlace routePlace = catalog.worldNow
          .routePlacesFor('wugongshan-classic')
          .first;
      final WorldNowCatalog routeOnly = WorldNowCatalog(
        places: <WorldPlace>[routePlace],
        almanac: <WorldAlmanacEvent>[
          WorldAlmanacEvent(
            id: 'route-event',
            placeId: routePlace.id,
            months: const <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
            dayparts: const <String>['dawn', 'day', 'dusk', 'night'],
            title: '沿途事件',
            line: '沿途事件文案',
            kind: 'vista',
            sourceNote: '时令',
          ),
        ],
        templates: catalog.worldNow.templates,
        encouragements: catalog.worldNow.encouragements,
      );
      final TrailCatalog routeOnlyCatalog = TrailCatalog(
        routes: catalog.routes,
        focusTags: catalog.focusTags,
        narratives: catalog.narratives,
        landmarks: catalog.landmarks,
        regionPresets: catalog.regionPresets,
        routeShortPlaceLabels: catalog.routeShortPlaceLabels,
        dayparts: catalog.dayparts,
        genericSegments: catalog.genericSegments,
        worldNow: routeOnly,
      );
      final WorldNowEngine routeOnlyEngine = WorldNowEngine(
        catalog: routeOnlyCatalog,
      );
      final WorldPostcardData? data = routeOnlyEngine.postcardFor(
        completedAt: DateTime.utc(2026, 1, 15, 18),
        effectiveSeconds: 600,
        route: catalog.requireRoute('wugongshan-classic'),
        completionCount: 5,
      );
      expect(data, isNotNull);
      expect(data!.place.id, routePlace.id);
    });
  });
}
