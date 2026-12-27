import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/world_now.dart';

Map<String, dynamic> _rawWorldNow() =>
    jsonDecode(File('assets/data/world_now.json').readAsStringSync())
        as Map<String, dynamic>;

Map<String, dynamic> _paletteJson() => <String, dynamic>{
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
};

Map<String, dynamic> _minimalCatalogRaw() => <String, dynamic>{
  'places': <dynamic>[
    <String, dynamic>{
      'id': 'world-1',
      'name': '世界地点',
      'shortLabel': '世界',
      'countryCode': 'CN',
      'lat': 30,
      'lng': 120,
      'utcOffsetMinutes': 480,
      'region': '测试',
      'scope': 'world',
      'motifKey': 'mountain',
      'palette': _paletteJson(),
    },
    <String, dynamic>{
      'id': 'route-1',
      'name': '沿途地点',
      'shortLabel': '沿途',
      'countryCode': 'CN',
      'lat': 30,
      'lng': 120,
      'utcOffsetMinutes': 480,
      'region': '测试',
      'scope': 'route',
      'routeIds': <String>['r1'],
      'milestoneIndex': 0,
      'landmarkId': 'l1',
      'motifKey': 'mountain',
      'palette': _paletteJson(),
    },
  ],
  'almanac': <dynamic>[
    <String, dynamic>{
      'id': 'event-1',
      'placeId': 'world-1',
      'months': <int>[1],
      'dayparts': <String>['day'],
      'title': '时令事件',
      'line': '事件文案',
      'kind': 'vista',
      'sourceNote': '时令口径',
      'routeIds': <String>['r1'],
    },
  ],
  'templates': _rawWorldNow()['templates'],
  'encouragements': <dynamic>[
    <String, dynamic>{'id': 'enc-1', 'text': '加油', 'tone': 'self'},
  ],
};

void main() {
  group('DstRule', () {
    const DstRule rule = DstRule(
      startMonth: 3,
      startWeek: 2,
      startWeekday: 7,
      startHourUtc: 2,
      endMonth: 11,
      endWeek: 1,
      endWeekday: 7,
      endHourUtc: 2,
      offsetMinutes: 60,
    );

    test('fromJson / toJson 往返与相等性', () {
      final DstRule parsed = DstRule.fromJson(rule.toJson());
      expect(parsed, rule);
      expect(parsed.hashCode, rule.hashCode);
      expect(
        parsed,
        isNot(
          const DstRule(
            startMonth: 3,
            startWeek: 2,
            startWeekday: 7,
            startHourUtc: 2,
            endMonth: 11,
            endWeek: 1,
            endWeekday: 7,
            endHourUtc: 2,
            offsetMinutes: 30,
          ),
        ),
      );
    });

    test('省略切换小时时默认 01:00 UTC', () {
      final DstRule parsed = DstRule.fromJson(<String, dynamic>{
        'startMonth': 3,
        'startWeek': 2,
        'startWeekday': 7,
        'endMonth': 11,
        'endWeek': 1,
        'endWeekday': 7,
        'offsetMinutes': 60,
      });
      expect(parsed.startHourUtc, 1);
      expect(parsed.endHourUtc, 1);
    });

    test('同月内起止的夏令时窗口', () {
      const DstRule sameMonth = DstRule(
        startMonth: 3,
        startWeek: 2,
        startWeekday: 7,
        endMonth: 3,
        endWeek: 4,
        endWeekday: 7,
        offsetMinutes: 60,
      );
      expect(sameMonth.offsetMinutesAt(DateTime.utc(2026, 3, 10)), 0);
      expect(sameMonth.offsetMinutesAt(DateTime.utc(2026, 3, 20)), 60);
      expect(sameMonth.offsetMinutesAt(DateTime.utc(2026, 3, 29)), 0);
    });
  });

  group('WorldPalette', () {
    test('fromJson / toJson / 相等性', () {
      final WorldPalette palette = WorldPalette.fromJson(<String, dynamic>{
        'skyTop': '#1B2F4A',
        'skyBottom': '#F0B48A',
        'ink': '#F7F2EA',
        'accent': '#F2C39B',
      });
      expect(palette.toJson(), <String, dynamic>{
        'skyTop': '#1B2F4A',
        'skyBottom': '#F0B48A',
        'ink': '#F7F2EA',
        'accent': '#F2C39B',
      });
      expect(
        palette,
        const WorldPalette(
          skyTop: '#1B2F4A',
          skyBottom: '#F0B48A',
          ink: '#F7F2EA',
          accent: '#F2C39B',
        ),
      );
      expect(palette.hashCode, palette.hashCode);
      expect(
        palette,
        isNot(
          const WorldPalette(
            skyTop: '#000000',
            skyBottom: '#F0B48A',
            ink: '#F7F2EA',
            accent: '#F2C39B',
          ),
        ),
      );
    });
  });

  group('WorldPlace / WorldAlmanacEvent / WorldEncouragement', () {
    test('WorldPlace 往返、相等性与 scope 判断', () {
      final Map<String, dynamic> raw = _rawWorldNow();
      final WorldPlace world = WorldPlace.fromJson(
        (raw['places']! as List<dynamic>).first as Map<String, dynamic>,
      );
      final WorldPlace parsed = WorldPlace.fromJson(world.toJson());
      expect(parsed, world);
      expect(parsed.hashCode, world.hashCode);
      expect(parsed.isWorld, isTrue);
      expect(parsed.isRoute, isFalse);
      expect(parsed.dstRule, isNotNull);

      final Map<String, dynamic> routeRaw =
          (raw['places']! as List<dynamic>).firstWhere(
                (Object? e) => (e! as Map<String, dynamic>)['scope'] == 'route',
              )
              as Map<String, dynamic>;
      final WorldPlace routePlace = WorldPlace.fromJson(routeRaw);
      expect(WorldPlace.fromJson(routePlace.toJson()), routePlace);
      expect(routePlace.isRoute, isTrue);
      expect(routePlace.isWorld, isFalse);
      expect(routePlace.routeIds, isNotEmpty);
      expect(routePlace.milestoneIndex, isNotNull);
      expect(routePlace.hashCode, routePlace.hashCode);
      expect(routePlace, isNot(world));
    });

    test('WorldAlmanacEvent 往返、相等性与 matches', () {
      final Map<String, dynamic> raw = _rawWorldNow();
      final WorldAlmanacEvent event = WorldAlmanacEvent.fromJson(
        (raw['almanac']! as List<dynamic>).first as Map<String, dynamic>,
      );
      final WorldAlmanacEvent parsed = WorldAlmanacEvent.fromJson(
        event.toJson(),
      );
      expect(parsed, event);
      expect(parsed.hashCode, event.hashCode);
      expect(event.matches(month: 1, daypart: 'day'), isTrue);
      expect(event.matches(month: 7, daypart: 'day'), isFalse);
      expect(
        event,
        isNot(
          WorldAlmanacEvent(
            id: event.id,
            placeId: event.placeId,
            months: event.months,
            dayparts: event.dayparts,
            title: event.title,
            line: event.line,
            kind: event.kind,
            sourceNote: event.sourceNote,
            routeIds: const <String>['other-route'],
          ),
        ),
      );
    });

    test('WorldEncouragement 往返与相等性', () {
      final Map<String, dynamic> raw = _rawWorldNow();
      final WorldEncouragement encouragement = WorldEncouragement.fromJson(
        (raw['encouragements']! as List<dynamic>).first as Map<String, dynamic>,
      );
      final WorldEncouragement parsed = WorldEncouragement.fromJson(
        encouragement.toJson(),
      );
      expect(parsed, encouragement);
      expect(parsed.hashCode, encouragement.hashCode);
      expect(
        parsed,
        isNot(
          WorldEncouragement(
            id: encouragement.id,
            text: '另一句',
            tone: encouragement.tone,
          ),
        ),
      );
    });

    test('WorldMoment / WorldPostcardData 相等性与哈希', () {
      final WorldPlace place = WorldPlace.fromJson(
        (_rawWorldNow()['places']! as List<dynamic>).first
            as Map<String, dynamic>,
      );
      final WorldMoment moment = WorldMoment(
        place: place,
        localTime: DateTime.utc(2026, 1, 15, 9),
        daypart: 'day',
        event: null,
        text: '文案',
      );
      final WorldMoment sameMoment = WorldMoment(
        place: place,
        localTime: DateTime.utc(2026, 1, 15, 9),
        daypart: 'day',
        event: null,
        text: '文案',
      );
      expect(moment, sameMoment);
      expect(moment.hashCode, sameMoment.hashCode);
      expect(
        moment,
        isNot(
          WorldMoment(
            place: place,
            localTime: DateTime.utc(2026, 1, 15, 9),
            daypart: 'day',
            event: null,
            text: '另一句',
          ),
        ),
      );

      WorldPostcardData postcard({String frontText = '正面'}) =>
          WorldPostcardData(
            place: place,
            localTime: DateTime.utc(2026, 1, 15, 9),
            daypart: 'day',
            event: null,
            frontText: frontText,
            earthDegrees: 7.5,
            minutes: 30,
            routeId: 'r1',
            routeName: '路线',
            distanceKm: 12.5,
            completedAt: DateTime.utc(2026, 1, 15, 18),
            completionCount: 1,
          );
      expect(postcard(), postcard());
      expect(postcard().hashCode, postcard().hashCode);
      expect(postcard(), isNot(postcard(frontText: '另一面')));
    });
  });

  group('WorldNowCatalog', () {
    test('最小目录通过校验并支持查询与路线事件回退', () {
      final WorldNowCatalog catalog = WorldNowCatalog.fromJson(
        _minimalCatalogRaw(),
      );
      expect(catalog.validate(), isEmpty);
      expect(catalog.isEmpty, isFalse);
      expect(catalog.worldPlaces.map((WorldPlace p) => p.id), <String>[
        'world-1',
      ]);
      expect(catalog.routePlacesFor('r1').map((WorldPlace p) => p.id), <String>[
        'route-1',
      ]);
      expect(catalog.placeById('missing'), isNull);
      expect(catalog.template('missing'), '');
      expect(catalog.template('ambient'), isNotEmpty);

      final WorldPlace routePlace = catalog.placeById('route-1')!;
      final List<WorldAlmanacEvent> fallback = catalog.eventsForPlace(
        routePlace,
        month: 1,
        daypart: 'day',
      );
      expect(fallback.map((WorldAlmanacEvent e) => e.id), <String>['event-1']);
      expect(
        catalog.eventsForPlace(routePlace, month: 2, daypart: 'day'),
        isEmpty,
      );
    });

    test('validate 覆盖全部结构错误并给出可读异常', () {
      WorldNowCatalog catalogFromRaw(Map<String, dynamic> raw) =>
          WorldNowCatalog(
            places: (raw['places']! as List<dynamic>)
                .map(
                  (Object? e) =>
                      WorldPlace.fromJson(e! as Map<String, dynamic>),
                )
                .toList(growable: false),
            almanac: (raw['almanac']! as List<dynamic>)
                .map(
                  (Object? e) =>
                      WorldAlmanacEvent.fromJson(e! as Map<String, dynamic>),
                )
                .toList(growable: false),
            templates: <String, String>{
              for (final MapEntry<String, dynamic> e
                  in (raw['templates']! as Map<String, dynamic>).entries)
                e.key: e.value as String,
            },
            encouragements: (raw['encouragements']! as List<dynamic>)
                .map(
                  (Object? e) =>
                      WorldEncouragement.fromJson(e! as Map<String, dynamic>),
                )
                .toList(growable: false),
          );

      String errorsFor(void Function(Map<String, dynamic> raw) mutate) {
        final Map<String, dynamic> raw = _minimalCatalogRaw();
        mutate(raw);
        return catalogFromRaw(raw).validate().join('\n');
      }

      expect(
        errorsFor((Map<String, dynamic> raw) => raw['places'] = <dynamic>[]),
        contains('places 为空'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['places']! as List<dynamic>).first
                  as Map<String, dynamic>)['name'] =
              '';
        }),
        contains('缺少名称'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['places']! as List<dynamic>).first
                  as Map<String, dynamic>)['lat'] =
              91;
        }),
        contains('lat 越界'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['places']! as List<dynamic>).first
                  as Map<String, dynamic>)['lng'] =
              181;
        }),
        contains('lng 越界'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['places']! as List<dynamic>).first
                  as Map<String, dynamic>)['utcOffsetMinutes'] =
              900;
        }),
        contains('utcOffsetMinutes 越界'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['places']! as List<dynamic>).first
                  as Map<String, dynamic>)['scope'] =
              'bad';
        }),
        contains('scope 非法'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['places']! as List<dynamic>)[1]
                  as Map<String, dynamic>)['routeIds'] =
              <String>[];
        }),
        contains('路线地点缺少 routeIds'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          (((raw['places']! as List<dynamic>).first
                      as Map<String, dynamic>)['palette']
                  as Map<String, dynamic>)
              .remove('dawn');
        }),
        contains('palette 缺少 dawn'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['places']! as List<dynamic>).first
              as Map<String, dynamic>)['dstRule'] = <String, dynamic>{
            'startMonth': 13,
            'startWeek': 2,
            'startWeekday': 7,
            'endMonth': 11,
            'endWeek': 1,
            'endWeekday': 7,
            'offsetMinutes': 60,
          };
        }),
        contains('dstRule 非法'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          (raw['almanac']! as List<dynamic>).add(<String, dynamic>{
            'id': 'event-1',
            'placeId': 'world-1',
            'months': <int>[1],
            'dayparts': <String>['day'],
            'title': '重复',
            'line': '文案',
            'kind': 'vista',
            'sourceNote': '口径',
          });
        }),
        contains('事件 id 重复'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['almanac']! as List<dynamic>).first
                  as Map<String, dynamic>)['placeId'] =
              'missing';
        }),
        contains('指向未知地点'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['almanac']! as List<dynamic>).first
              as Map<String, dynamic>)['dayparts'] = <String>[
            'noon',
          ];
        }),
        contains('dayparts 非法'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['almanac']! as List<dynamic>).first
                  as Map<String, dynamic>)['title'] =
              '';
        }),
        contains('缺少文案'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['almanac']! as List<dynamic>).first
                  as Map<String, dynamic>)['kind'] =
              'bad';
        }),
        contains('kind 非法'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          (raw['templates']! as Map<String, dynamic>).remove('ambient');
        }),
        contains('templates 缺少 ambient'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          (raw['encouragements']! as List<dynamic>).add(<String, dynamic>{
            'id': 'enc-1',
            'text': '重复',
            'tone': 'self',
          });
        }),
        contains('寄语 id 重复'),
      );
      expect(
        errorsFor((Map<String, dynamic> raw) {
          ((raw['encouragements']! as List<dynamic>).first
                  as Map<String, dynamic>)['text'] =
              '';
        }),
        contains('缺少寄语文本'),
      );

      final Map<String, dynamic> broken = _minimalCatalogRaw();
      broken['places'] = <dynamic>[];
      expect(
        () => WorldNowCatalog.fromJson(broken),
        throwsA(
          isA<WorldNowValidationException>().having(
            (WorldNowValidationException e) => e.toString(),
            'toString',
            contains('世界此刻数据校验失败'),
          ),
        ),
      );
    });
  });
}
