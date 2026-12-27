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
