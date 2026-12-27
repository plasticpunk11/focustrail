import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/dayparts.dart';
import 'package:focustrail_flutter/domain/models/journey_whisper.dart';
import 'package:focustrail_flutter/domain/models/narrative.dart';
import 'package:focustrail_flutter/domain/services/journey_whisper_engine.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  final TrailCatalog catalog = loadFullCatalogFromDisk();
  final JourneyWhisperEngine engine = JourneyWhisperEngine(catalog: catalog);
  final DateTime now = DateTime(2026, 1, 15, 10, 30);

  test('slotFor 按不规则间隔推进', () {
    expect(engine.slotFor(effectiveSeconds: 0, segmentIndex: 0), 0);
    expect(engine.slotFor(effectiveSeconds: 36, segmentIndex: 0), 0);
    expect(engine.slotFor(effectiveSeconds: 37, segmentIndex: 0), 1);
    expect(engine.slotFor(effectiveSeconds: 89, segmentIndex: 0), 2);
    expect(engine.slotFor(effectiveSeconds: 172, segmentIndex: 0), 3);
    // 间隔不是固定值。
    final Set<int> gaps = <int>{};
    int previousSlot = 0;
    int lastChange = 0;
    for (int s = 0; s < 400; s += 1) {
      final int slot = engine.slotFor(
        effectiveSeconds: s.toDouble(),
        segmentIndex: 0,
      );
      if (slot != previousSlot) {
        gaps.add(s - lastChange);
        lastChange = s;
        previousSlot = slot;
      }
    }
    expect(gaps.length, greaterThan(3));
  });

  test('路线专属优先，确定性且不连续重复', () {
    final JourneyWhisper? first = engine.firstPersonLineFor(
      routeId: 'wugongshan-classic',
      segmentIndex: 0,
      effectiveSeconds: 0,
      now: now,
      elevationM: 500,
      month: 1,
    );
    final JourneyWhisper? again = engine.firstPersonLineFor(
      routeId: 'wugongshan-classic',
      segmentIndex: 0,
      effectiveSeconds: 0,
      now: now,
      elevationM: 500,
      month: 1,
    );
    expect(first, isNotNull);
    expect(first, again);
    expect(first!.text, isNotEmpty);
    expect(first.place, '龙山村竹林石阶');
    expect(first.segmentIndex, 0);

    final JourneyWhisper? next = engine.firstPersonLineFor(
      routeId: 'wugongshan-classic',
      segmentIndex: 0,
      effectiveSeconds: 40,
      now: now,
      elevationM: 500,
      month: 1,
      previousText: first.text,
    );
    expect(next, isNotNull);
    expect(next!.text, isNot(first.text));
  });

  test('无路线专属时走通用池兜底', () {
    final JourneyWhisper? whisper = engine.firstPersonLineFor(
      routeId: 'kumano-nakahechi',
      segmentIndex: 0,
      effectiveSeconds: 120,
      now: now,
      elevationM: 900,
      month: 4,
    );
    expect(whisper, isNotNull);
    expect(whisper!.text, isNotEmpty);
    expect(whisper.segmentIndex, 0);
  });

  test('无内容时返回 null', () {
    final TrailCatalog empty = TrailCatalog(
      routes: catalog.routes,
      focusTags: catalog.focusTags,
      narratives: const <String, List<NarrativeSegment>>{},
      landmarks: catalog.landmarks,
      regionPresets: catalog.regionPresets,
      routeShortPlaceLabels: catalog.routeShortPlaceLabels,
      dayparts: DaypartsCatalog.empty,
      genericSegments: const <NarrativeSegment>[],
      worldNow: catalog.worldNow,
    );
    final JourneyWhisperEngine emptyEngine = JourneyWhisperEngine(
      catalog: empty,
    );
    expect(
      emptyEngine.firstPersonLineFor(
        routeId: 'wugongshan-classic',
        segmentIndex: 0,
        effectiveSeconds: 0,
        now: now,
        elevationM: 500,
        month: 1,
      ),
      isNull,
    );
  });

  test('slotFor 超过全部间隔后按 90 秒继续推进', () {
    expect(engine.slotFor(effectiveSeconds: 1269, segmentIndex: 0), 16);
    expect(engine.slotFor(effectiveSeconds: 1359, segmentIndex: 0), 17);
  });

  test('段索引越界回退首段', () {
    final JourneyWhisper? whisper = engine.firstPersonLineFor(
      routeId: 'wugongshan-classic',
      segmentIndex: 99,
      effectiveSeconds: 0,
      now: now,
      elevationM: 500,
      month: 1,
    );
    expect(whisper, isNotNull);
    expect(whisper!.place, '龙山村竹林石阶');
  });

  test('无路线专属与通用池时回退 sensoryDetails', () {
    final TrailCatalog custom = TrailCatalog(
      routes: catalog.routes,
      focusTags: catalog.focusTags,
      narratives: <String, List<NarrativeSegment>>{
        'custom-route': <NarrativeSegment>[
          const NarrativeSegment(
            placeLabel: '测试 地点',
            weatherPool: <String>['晴'],
            journalTitles: <String>['标题'],
            sensoryDetails: <String>['感官细节'],
            reflectionHooks: <String>['回响'],
            photoCaptions: <String>['说明'],
          ),
        ],
      },
      landmarks: catalog.landmarks,
      regionPresets: catalog.regionPresets,
      routeShortPlaceLabels: catalog.routeShortPlaceLabels,
      dayparts: DaypartsCatalog.empty,
      genericSegments: const <NarrativeSegment>[],
      worldNow: catalog.worldNow,
    );
    final JourneyWhisper? whisper = JourneyWhisperEngine(catalog: custom)
        .firstPersonLineFor(
          routeId: 'custom-route',
          segmentIndex: 0,
          effectiveSeconds: 0,
          now: now,
          elevationM: 100,
          month: 1,
        );
    expect(whisper, isNotNull);
    expect(whisper!.text, '感官细节');
    expect(whisper.place, '测试');
  });

  test('通用池无关键词命中时按确定性索引兜底', () {
    final TrailCatalog custom = TrailCatalog(
      routes: catalog.routes,
      focusTags: catalog.focusTags,
      narratives: <String, List<NarrativeSegment>>{
        'custom-route': <NarrativeSegment>[
          const NarrativeSegment(
            placeLabel: '测试',
            weatherPool: <String>[''],
            journalTitles: <String>['标题'],
            sensoryDetails: <String>[],
            reflectionHooks: <String>['回响'],
            photoCaptions: <String>['说明'],
          ),
        ],
      },
      landmarks: catalog.landmarks,
      regionPresets: catalog.regionPresets,
      routeShortPlaceLabels: catalog.routeShortPlaceLabels,
      dayparts: const DaypartsCatalog(
        dayparts: <DaypartLabel>[],
        routeWeatherTiers: <WeatherTier>[],
        focusWeatherTiers: <WeatherTier>[],
        fallbackJournalTitleTemplate: '',
        firstPersonPools: <FirstPersonPool>[
          FirstPersonPool(id: 'p', kind: 'unknown', lines: <String>['通用池句子']),
        ],
      ),
      genericSegments: const <NarrativeSegment>[],
      worldNow: catalog.worldNow,
    );
    final JourneyWhisper? whisper = JourneyWhisperEngine(catalog: custom)
        .firstPersonLineFor(
          routeId: 'custom-route',
          segmentIndex: 0,
          effectiveSeconds: 0,
          now: now,
          elevationM: 100,
          month: 1,
        );
    expect(whisper, isNotNull);
    expect(whisper!.text, '通用池句子');
  });

  test('只有一条路线专属且与上一条相同时仍返回该条', () {
    final TrailCatalog custom = TrailCatalog(
      routes: catalog.routes,
      focusTags: catalog.focusTags,
      narratives: <String, List<NarrativeSegment>>{
        'custom-route': <NarrativeSegment>[
          const NarrativeSegment(
            placeLabel: '测试',
            weatherPool: <String>['晴'],
            journalTitles: <String>['标题'],
            sensoryDetails: <String>[],
            reflectionHooks: <String>['回响'],
            photoCaptions: <String>['说明'],
            firstPersonLines: <String>['唯一一句'],
          ),
        ],
      },
      landmarks: catalog.landmarks,
      regionPresets: catalog.regionPresets,
      routeShortPlaceLabels: catalog.routeShortPlaceLabels,
      dayparts: DaypartsCatalog.empty,
      genericSegments: const <NarrativeSegment>[],
      worldNow: catalog.worldNow,
    );
    final JourneyWhisper? whisper = JourneyWhisperEngine(catalog: custom)
        .firstPersonLineFor(
          routeId: 'custom-route',
          segmentIndex: 0,
          effectiveSeconds: 0,
          now: now,
          elevationM: 100,
          month: 1,
          previousText: '唯一一句',
        );
    expect(whisper, isNotNull);
    expect(whisper!.text, '唯一一句');
  });

  test('JourneyWhisperLog 不连续重复并保留最近条目', () {
    final JourneyWhisperLog log = JourneyWhisperLog();
    final JourneyWhisper a = JourneyWhisper(
      text: 'A',
      place: 'P',
      weather: 'W',
      daypart: 'D',
      segmentIndex: 0,
      at: now,
    );
    final JourneyWhisper b = JourneyWhisper(
      text: 'B',
      place: 'P',
      weather: 'W',
      daypart: 'D',
      segmentIndex: 0,
      at: now,
    );
    log.add(a);
    log.add(a);
    log.add(b);
    expect(log.entries.map((JourneyWhisper w) => w.text).toList(), <String>[
      'A',
      'B',
    ]);
    expect(log.recent(1).single.text, 'B');
    expect(log.recent(0), isEmpty);
  });
}
