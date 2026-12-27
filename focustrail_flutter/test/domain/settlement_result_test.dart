import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/journey_whisper.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/settlement_result.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  final Route route = loadFullCatalogFromDisk().requireRoute(
    'wugongshan-classic',
  );
  const FocusSession session = FocusSession(
    id: 's1',
    trekId: 't1',
    routeId: 'wugongshan-classic',
    startedAt: '2026-12-28T08:00:00.000Z',
    endedAt: '2026-12-28T08:25:00.000Z',
    effectiveSeconds: 1500,
    metersEarned: 2500,
    pauseSeconds: 0,
    distractSeconds: 0,
    distractCount: 0,
    convertRate: ConvertRate.rate100,
    tagId: 'tag-work',
    timerMode: TimerMode.countdown,
    plannedSeconds: 1500,
  );
  final JourneyWhisper whisper = JourneyWhisper(
    text: '我看见一只小松鼠从石阶边窜过。',
    place: '龙山村',
    weather: '晴',
    daypart: 'day',
    segmentIndex: 0,
    at: DateTime.utc(2026, 12, 28, 8, 5),
  );

  SettlementResult build({List<JourneyWhisper> whispers = const []}) =>
      SettlementResult(
        session: session,
        route: route,
        prevWalkedMeters: 0,
        newWalkedMeters: 2500,
        newlyHitMilestones: const [],
        newlyGeneratedJournals: const [],
        newlyCapturedPhotos: const [],
        justFinished: false,
        overflowMeters: 0,
        journeyWhispers: whispers,
      );

  test('SettlementResult 相等性与哈希包含路途感受', () {
    final SettlementResult a = build(whispers: <JourneyWhisper>[whisper]);
    final SettlementResult b = build(whispers: <JourneyWhisper>[whisper]);
    final SettlementResult empty = build();
    final SettlementResult other = build(
      whispers: <JourneyWhisper>[
        JourneyWhisper(
          text: '另一句',
          place: '龙山村',
          weather: '晴',
          daypart: 'day',
          segmentIndex: 0,
          at: DateTime.utc(2026, 12, 28, 8, 5),
        ),
      ],
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(empty));
    expect(a, isNot(other));
  });
}
