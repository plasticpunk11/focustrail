import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/active_focus_snapshot.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/encounter.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/journal_entry.dart';
import 'package:focustrail_flutter/domain/models/pending_moment.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/models/trip_photo.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';

import '../helpers/catalog_fixture.dart';

final TrailCatalog _catalog = loadCatalogFromDisk();

/// 每个变体都应改变相等性；同时覆盖 copyWith 的全字段回落分支。
void expectChanged<T extends Object>(T base, List<T> variants) {
  expect(base.hashCode, isA<int>());
  for (int i = 0; i < variants.length; i += 1) {
    expect(variants[i].hashCode, isA<int>());
    expect(variants[i], isNot(base), reason: 'variant $i');
  }
}

void main() {
  group('模型全字段 copyWith / 相等性分支', () {
    test('TrailEncounter + EncounterPalette', () {
      final TrailEncounter base = _catalog.encounters.first;
      expectChanged(base, <TrailEncounter>[
        base.copyWith(id: 'x'),
        base.copyWith(routeId: 'x'),
        base.copyWith(milestoneIndex: 9),
        base.copyWith(milestoneName: 'x'),
        base.copyWith(kind: EncounterKind.vista),
        base.copyWith(title: 'x'),
        base.copyWith(subtitle: 'x'),
        base.copyWith(elevationM: 1),
        base.copyWith(story: 'x'),
        base.copyWith(motif: WildlifeMotif.vista),
        base.copyWith(cabinPropKey: CabinPropKey.starLantern),
        base.copyWith(palette: base.palette.copyWith(accent: '#000000')),
      ]);

      final EncounterPalette palette = base.palette;
      expect(palette.hashCode, isA<int>());
      expectChanged(palette, <EncounterPalette>[
        palette.copyWith(skyTop: '#000000'),
        palette.copyWith(skyBottom: '#000000'),
        palette.copyWith(ridgeBack: '#000000'),
        palette.copyWith(ridgeFront: '#000000'),
        palette.copyWith(accent: '#000000'),
      ]);
    });

    test('DepartureConfig + AmbientMixLevels', () {
      const DepartureConfig base = DepartureConfig(
        durationMinutes: 25,
        timerMode: TimerMode.countdown,
        tagId: 'tag-work',
        convertRate: ConvertRate.rate100,
        ambientSound: AmbientSoundType.none,
        ambientMix: AmbientMixLevels(wind: 0.2, stream: 0.3),
        focusModeSync: true,
        demoSpeedMultiplier: 1,
      );
      expectChanged(base, <DepartureConfig>[
        base.copyWith(durationMinutes: 45),
        base.copyWith(timerMode: TimerMode.countup),
        base.copyWith(tagId: 'tag-read'),
        base.copyWith(convertRate: ConvertRate.rate50),
        base.copyWith(ambientSound: AmbientSoundType.rain),
        base.copyWith(ambientMix: const AmbientMixLevels(rain: 0.9)),
        base.copyWith(focusModeSync: false),
        base.copyWith(demoSpeedMultiplier: 60),
      ]);

      const AmbientMixLevels mix = AmbientMixLevels(
        wind: 1,
        stream: 2,
        campfire: 3,
        rain: 4,
      );
      expectChanged(mix, <AmbientMixLevels>[
        mix.withChannel(AmbientSoundChannel.wind, 0),
        mix.withChannel(AmbientSoundChannel.stream, 0),
        mix.withChannel(AmbientSoundChannel.campfire, 0),
        mix.withChannel(AmbientSoundChannel.rain, 0),
      ]);
      expect(mix.levelFor(AmbientSoundChannel.campfire), 3);
    });

    test('PendingMoment', () {
      const PendingMoment base = PendingMoment(
        id: 'm',
        kind: MomentKind.photo,
        triggerMeters: 10,
        milestoneName: 'n',
        elevationM: 20,
        weather: 'w',
        briefHint: 'b',
        segmentIndex: 1,
        triggeredAtIso: 'a',
      );
      expectChanged(base, <PendingMoment>[
        base.copyWith(id: 'x'),
        base.copyWith(kind: MomentKind.journal),
        base.copyWith(triggerMeters: 1),
        base.copyWith(milestoneName: 'x'),
        base.copyWith(elevationM: 1),
        base.copyWith(weather: 'x'),
        base.copyWith(briefHint: 'x'),
        base.copyWith(segmentIndex: 2),
        base.copyWith(triggeredAtIso: 'b'),
      ]);
    });

    test('ActiveFocusSnapshot', () {
      const ActiveFocusSnapshot base = ActiveFocusSnapshot(
        routeId: 'wugongshan-classic',
        config: DepartureConfig(
          durationMinutes: 25,
          timerMode: TimerMode.countdown,
          tagId: 'tag-work',
          convertRate: ConvertRate.rate100,
          ambientSound: AmbientSoundType.none,
          ambientMix: AmbientMixLevels(),
          focusModeSync: true,
          demoSpeedMultiplier: 1,
        ),
        sessionStartedAtIso: '2026-11-21T09:00:00.000Z',
        effectiveSeconds: 600,
        pauseSeconds: 10,
        distractSeconds: 20,
        distractCount: 1,
        savedAtMs: 1000,
        pendingMoments: <PendingMoment>[
          PendingMoment(
            id: 'm',
            kind: MomentKind.photo,
            triggerMeters: 1,
            milestoneName: 'n',
            elevationM: 1,
            weather: 'w',
            briefHint: 'b',
            segmentIndex: 0,
            triggeredAtIso: 'a',
          ),
        ],
      );
      expectChanged(base, <ActiveFocusSnapshot>[
        base.copyWith(routeId: 'x'),
        base.copyWith(config: base.config.copyWith(durationMinutes: 45)),
        base.copyWith(sessionStartedAtIso: 'x'),
        base.copyWith(effectiveSeconds: 1),
        base.copyWith(pauseSeconds: 2),
        base.copyWith(distractSeconds: 1),
        base.copyWith(distractCount: 2),
        base.copyWith(savedAtMs: 2),
        base.copyWith(pendingMoments: const <PendingMoment>[]),
      ]);
    });

    test('AppStateData', () {
      final AppStateData base = AppStateData.initial().copyWith(
        hasSeenOnboarding: true,
        streakDays: 5,
        lastActiveDate: '2026-11-21',
        lastTagId: 'tag-work',
        lastTimerMode: TimerMode.countdown,
        activeFocusSnapshot: const ActiveFocusSnapshot(
          routeId: 'r',
          config: DepartureConfig(
            durationMinutes: 25,
            timerMode: TimerMode.countdown,
            tagId: 'tag-work',
            convertRate: ConvertRate.rate100,
            ambientSound: AmbientSoundType.none,
            ambientMix: AmbientMixLevels(),
            focusModeSync: true,
            demoSpeedMultiplier: 1,
          ),
          sessionStartedAtIso: 'a',
          effectiveSeconds: 1,
          pauseSeconds: 2,
          distractSeconds: 3,
          distractCount: 4,
          savedAtMs: 5,
        ),
      );
      expectChanged(base, <AppStateData>[
        base.copyWith(hasSeenOnboarding: false),
        base.copyWith(isPro: true),
        base.copyWith(streakDays: 6),
        base.copyWith(lastActiveDate: 'x'),
        base.copyWith(lastTagId: 'x'),
        base.copyWith(lastTimerMode: TimerMode.countup),
        base.copyWith(clearActiveFocusSnapshot: true),
      ]);
    });

    test('FocusSession', () {
      const FocusSession base = FocusSession(
        id: 's',
        trekId: 't',
        routeId: 'r',
        startedAt: 'a',
        endedAt: 'b',
        effectiveSeconds: 60,
        metersEarned: 100,
        pauseSeconds: 1,
        distractSeconds: 2,
        distractCount: 3,
        convertRate: ConvertRate.rate100,
        tagId: 'tag-work',
        timerMode: TimerMode.countdown,
        plannedSeconds: 60,
      );
      expectChanged(base, <FocusSession>[
        base.copyWith(id: 'x'),
        base.copyWith(trekId: 'x'),
        base.copyWith(routeId: 'x'),
        base.copyWith(startedAt: 'x'),
        base.copyWith(endedAt: 'x'),
        base.copyWith(effectiveSeconds: 1),
        base.copyWith(metersEarned: 1),
        base.copyWith(pauseSeconds: 2),
        base.copyWith(distractSeconds: 1),
        base.copyWith(distractCount: 4),
        base.copyWith(convertRate: ConvertRate.rate50),
        base.copyWith(tagId: 'x'),
        base.copyWith(timerMode: TimerMode.countup),
        base.copyWith(plannedSeconds: 1),
      ]);
    });

    test('Trek', () {
      const Trek base = Trek(
        id: 't',
        routeId: 'r',
        status: TrekStatus.active,
        walkedMeters: 1,
        focusSecondsTotal: 2,
        distractionCount: 3,
        abandonCount: 4,
        startedAt: 'a',
        updatedAt: 'b',
        finishedAt: 'c',
        hitMilestoneIndices: <int>[0, 1],
      );
      expectChanged(base, <Trek>[
        base.copyWith(id: 'x'),
        base.copyWith(routeId: 'x'),
        base.copyWith(status: TrekStatus.paused),
        base.copyWith(walkedMeters: 9),
        base.copyWith(focusSecondsTotal: 9),
        base.copyWith(distractionCount: 9),
        base.copyWith(abandonCount: 9),
        base.copyWith(startedAt: 'x'),
        base.copyWith(updatedAt: 'x'),
        base.copyWith(finishedAt: 'x'),
        base.copyWith(clearFinishedAt: true),
        base.copyWith(hitMilestoneIndices: const <int>[0]),
      ]);
    });

    test('JournalEntry', () {
      const JournalEntry base = JournalEntry(
        id: 'j',
        routeId: 'r',
        title: 't',
        content: 'c',
        mood: 'm',
        weather: 'w',
        createdAt: 'a',
        locationLabel: 'l',
        elevationM: 1,
        sessionId: 's',
        isAutoGenerated: true,
      );
      expectChanged(base, <JournalEntry>[
        base.copyWith(id: 'x'),
        base.copyWith(routeId: 'x'),
        base.copyWith(title: 'x'),
        base.copyWith(content: 'x'),
        base.copyWith(mood: 'x'),
        base.copyWith(weather: 'x'),
        base.copyWith(createdAt: 'x'),
        base.copyWith(locationLabel: 'x'),
        base.copyWith(elevationM: 2),
        base.copyWith(sessionId: 'x'),
        base.copyWith(isAutoGenerated: false),
      ]);
    });

    test('TripPhoto', () {
      const TripPhoto base = TripPhoto(
        id: 'p',
        routeId: 'r',
        imageUrl: 'i',
        caption: 'c',
        locationLabel: 'l',
        takenAt: 'a',
        elevationM: 1,
        sessionId: 's',
        isAutoGenerated: true,
      );
      expectChanged(base, <TripPhoto>[
        base.copyWith(id: 'x'),
        base.copyWith(routeId: 'x'),
        base.copyWith(imageUrl: 'x'),
        base.copyWith(caption: 'x'),
        base.copyWith(locationLabel: 'x'),
        base.copyWith(takenAt: 'x'),
        base.copyWith(elevationM: 2),
        base.copyWith(sessionId: 'x'),
        base.copyWith(isAutoGenerated: false),
      ]);
    });

    test('UserSettings', () {
      final UserSettings base = UserSettings.defaults().copyWith(
        cloudSyncedEmail: 'a@b.c',
        lastSyncedAt: '2026-11-21T00:00:00.000Z',
      );
      expectChanged(base, <UserSettings>[
        base.copyWith(theme: AppThemeMode.light),
        base.copyWith(mapStyle: MapStyle.satellite),
        base.copyWith(convertRate: ConvertRate.rate200),
        base.copyWith(dailyGoalMinutes: 90),
        base.copyWith(graceSeconds: 0),
        base.copyWith(lockScreenCountsAsDistraction: false),
        base.copyWith(focusModeSync: false),
        base.copyWith(dailyReminderEnabled: true),
        base.copyWith(dailyReminderTime: '08:00'),
        base.copyWith(animationQuality: AnimationQuality.low),
        base.copyWith(nickname: 'x'),
        base.copyWith(cloudSyncedEmail: 'x@y.z'),
        base.copyWith(lastSyncedAt: '2026-11-22T00:00:00.000Z'),
        base.copyWith(screenAlwaysOn: false),
      ]);
    });
  });
}
