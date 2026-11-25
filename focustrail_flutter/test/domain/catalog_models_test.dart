import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/achievement.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/encounter.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';
import 'package:focustrail_flutter/domain/models/journal_entry.dart';
import 'package:focustrail_flutter/domain/models/landmark.dart';
import 'package:focustrail_flutter/domain/models/milestone.dart';
import 'package:focustrail_flutter/domain/models/narrative.dart';
import 'package:focustrail_flutter/domain/models/pending_moment.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/souvenir.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/models/trip_photo.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  final TrailCatalog catalog = loadCatalogFromDisk();

  group('目录模型 JSON / 相等 / copyWith', () {
    test('10 条路线及其子模型全量往返', () {
      for (final Route route in catalog.routes) {
        expect(Route.fromJson(route.toJson()), route, reason: route.id);
        expect(Route.fromJson(route.toJson()).hashCode, route.hashCode);
        expect(route.copyWith(name: '${route.name}x'), isNot(route));
        expect(route.copyWith(name: route.name), route);
        expect(route.copyWith(themes: <String>['x']), isNot(route));

        for (final LatLngPoint point in route.coordinates) {
          expect(LatLngPoint.fromJson(point.toJson()), point);
          expect(point.copyWith(lat: point.lat + 1), isNot(point));
        }
        for (final Milestone milestone in route.milestones) {
          expect(Milestone.fromJson(milestone.toJson()), milestone);
          expect(milestone.copyWith(name: 'x'), isNot(milestone));
          expect(
            milestone.hashCode,
            Milestone.fromJson(milestone.toJson()).hashCode,
          );
        }
        final Souvenir souvenir = route.souvenir;
        expect(Souvenir.fromJson(souvenir.toJson()), souvenir);
        expect(souvenir.copyWith(name: 'x'), isNot(souvenir));
      }
    });

    test('29 条奇遇与调色板', () {
      for (final TrailEncounter encounter in catalog.encounters) {
        expect(TrailEncounter.fromJson(encounter.toJson()), encounter);
        expect(encounter.copyWith(title: 'x'), isNot(encounter));
        final EncounterPalette palette = encounter.palette;
        expect(EncounterPalette.fromJson(palette.toJson()), palette);
        expect(palette.copyWith(accent: '#000000'), isNot(palette));
      }
    });

    test('标签 / 成就 / 地标 / 预设 / 叙事 全量往返', () {
      for (final FocusTag tag in catalog.focusTags) {
        expect(FocusTag.fromJson(tag.toJson()), tag);
        expect(tag.copyWith(name: 'x'), isNot(tag));
      }
      for (final AchievementDef achievement in catalog.achievements) {
        expect(AchievementDef.fromJson(achievement.toJson()), achievement);
        expect(achievement.copyWith(title: 'x'), isNot(achievement));
      }
      for (final TrailLandmark landmark in catalog.landmarks) {
        expect(TrailLandmark.fromJson(landmark.toJson()), landmark);
      }
      for (final MapRegionPreset preset in catalog.regionPresets) {
        expect(MapRegionPreset.fromJson(preset.toJson()), preset);
        expect(preset.bounds.toJson(), isNotEmpty);
      }
      for (final List<NarrativeSegment> segments in catalog.narratives.values) {
        for (final NarrativeSegment segment in segments) {
          expect(NarrativeSegment.fromJson(segment.toJson()), segment);
          expect(segment.copyWith(placeLabel: 'x'), isNot(segment));
        }
      }
    });

    test('UnlockedEncounter / AchievementProgress / AppStateData', () {
      const UnlockedEncounter unlocked = UnlockedEncounter(
        encounterId: 'e',
        routeId: 'r',
        obtainedAt: '2026-11-21T00:00:00.000Z',
        focusSecondsAtUnlock: 1200,
      );
      expect(UnlockedEncounter.fromJson(unlocked.toJson()), unlocked);
      expect(unlocked.hashCode, isA<int>());
      expect(unlocked == unlocked.copyWith(), isTrue);
      expect(unlocked == unlocked.copyWith(encounterId: 'x'), isFalse);
      expect(unlocked.copyWith(focusSecondsAtUnlock: 1), isNot(unlocked));

      const AchievementProgress progress = AchievementProgress(
        id: 'a',
        current: 1,
        target: 2,
        unlocked: false,
      );
      expect(progress.toJson()['id'], 'a');
      expect(
        progress,
        const AchievementProgress(
          id: 'a',
          current: 1,
          target: 2,
          unlocked: false,
        ),
      );

      final AppStateData state = AppStateData.initial().copyWith(
        isPro: true,
        streakDays: 9,
        lastTagId: 'tag-read',
        lastTimerMode: TimerMode.countup,
      );
      expect(state.isPro, isTrue);
      expect(state.copyWith(streakDays: 10).streakDays, 10);
    });

    test('会话 / trek / 日记 / 照片 可选字段', () {
      const FocusSession session = FocusSession(
        id: 's',
        trekId: 't',
        routeId: 'r',
        startedAt: 'a',
        endedAt: 'b',
        effectiveSeconds: 60,
        metersEarned: 100,
        pauseSeconds: 0,
        distractSeconds: 0,
        distractCount: 0,
        convertRate: ConvertRate.rate100,
      );
      expect(FocusSession.fromJson(session.toJson()), session);
      expect(session.copyWith(tagId: 'tag-work').tagId, 'tag-work');

      const Trek trek = Trek(
        id: 't',
        routeId: 'r',
        status: TrekStatus.finished,
        walkedMeters: 1,
        focusSecondsTotal: 2,
        distractionCount: 3,
        abandonCount: 4,
        startedAt: 'a',
        updatedAt: 'b',
        finishedAt: 'c',
        hitMilestoneIndices: <int>[0, 1],
      );
      expect(Trek.fromJson(trek.toJson()), trek);
      expect(trek.copyWith(abandonCount: 5), isNot(trek));

      const JournalEntry journal = JournalEntry(
        id: 'j',
        routeId: 'r',
        title: 't',
        content: 'c',
        mood: 'm',
        weather: 'w',
        createdAt: 'a',
      );
      expect(JournalEntry.fromJson(journal.toJson()), journal);
      expect(journal.copyWith(locationLabel: 'x').locationLabel, 'x');

      const TripPhoto photo = TripPhoto(
        id: 'p',
        routeId: 'r',
        imageUrl: 'assets/images/a.jpg',
        caption: 'c',
        locationLabel: 'l',
        takenAt: 'a',
      );
      expect(TripPhoto.fromJson(photo.toJson()), photo);
      expect(photo.copyWith(elevationM: 100).elevationM, 100);
    });

    test('PendingMoment / DepartureConfig / UserSettings copyWith', () {
      const PendingMoment moment = PendingMoment(
        id: 'm',
        kind: MomentKind.journal,
        triggerMeters: 1,
        milestoneName: 'n',
        elevationM: 2,
        weather: 'w',
        briefHint: 'b',
        segmentIndex: 0,
        triggeredAtIso: 'a',
      );
      expect(PendingMoment.fromJson(moment.toJson()), moment);

      const DepartureConfig config = DepartureConfig(
        durationMinutes: 25,
        timerMode: TimerMode.countup,
        tagId: 'tag-work',
        convertRate: ConvertRate.rate50,
        ambientSound: AmbientSoundType.none,
        ambientMix: AmbientMixLevels(),
        focusModeSync: true,
        demoSpeedMultiplier: 1,
      );
      expect(DepartureConfig.fromJson(config.toJson()), config);
      expect(config.copyWith(durationMinutes: 45).durationMinutes, 45);
      expect(config.plannedSeconds, isNull);

      final UserSettings settings = UserSettings.defaults().copyWith(
        cloudSyncedEmail: 'a@b.c',
        lastSyncedAt: '2026-11-21T00:00:00.000Z',
      );
      expect(settings.cloudSyncedEmail, 'a@b.c');
      expect(
        settings.copyWith(clearCloudSyncedEmail: true).cloudSyncedEmail,
        isNull,
      );
      expect(settings.copyWith(clearLastSyncedAt: true).lastSyncedAt, isNull);
      expect(settings.copyWith(graceSeconds: 0).graceSeconds, 0);
      expect(
        settings.copyWith(animationQuality: AnimationQuality.low),
        isNot(settings),
      );
    });
  });

  group('枚举 wire 全覆盖', () {
    test('每个枚举值可双向往返', () {
      for (final TabKey v in TabKey.values) {
        expect(TabKey.fromWire(v.wire), v);
      }
      for (final ConvertRate v in ConvertRate.values) {
        expect(ConvertRate.fromWire(v.metersPerMinute), v);
      }
      for (final MapStyle v in MapStyle.values) {
        expect(MapStyle.fromWire(v.wire), v);
      }
      for (final AmbientSoundChannel v in AmbientSoundChannel.values) {
        expect(AmbientSoundChannel.fromWire(v.wire), v);
      }
      for (final AmbientSoundType v in AmbientSoundType.values) {
        expect(AmbientSoundType.fromWire(v.wire), v);
      }
      for (final TimerMode v in TimerMode.values) {
        expect(TimerMode.fromWire(v.wire), v);
      }
      for (final RoutePriceType v in RoutePriceType.values) {
        expect(RoutePriceType.fromWire(v.wire), v);
      }
      for (final TrekStatus v in TrekStatus.values) {
        expect(TrekStatus.fromWire(v.wire), v);
      }
      for (final MilestoneIcon v in MilestoneIcon.values) {
        expect(MilestoneIcon.fromWire(v.wire), v);
      }
      for (final SouvenirSymbol v in SouvenirSymbol.values) {
        expect(SouvenirSymbol.fromWire(v.wire), v);
      }
      for (final FocusTagIcon v in FocusTagIcon.values) {
        expect(FocusTagIcon.fromWire(v.wire), v);
      }
      for (final EncounterKind v in EncounterKind.values) {
        expect(EncounterKind.fromWire(v.wire), v);
      }
      for (final WildlifeMotif v in WildlifeMotif.values) {
        expect(WildlifeMotif.fromWire(v.wire), v);
      }
      for (final CabinPropKey v in CabinPropKey.values) {
        expect(CabinPropKey.fromWire(v.wire), v);
      }
      for (final AchievementCategory v in AchievementCategory.values) {
        expect(AchievementCategory.fromWire(v.wire), v);
      }
      for (final AppThemeMode v in AppThemeMode.values) {
        expect(AppThemeMode.fromWire(v.wire), v);
      }
      for (final AnimationQuality v in AnimationQuality.values) {
        expect(AnimationQuality.fromWire(v.wire), v);
      }
      for (final MomentKind v in MomentKind.values) {
        expect(MomentKind.fromWire(v.wire), v);
      }
      for (final StatsRange v in StatsRange.values) {
        expect(StatsRange.fromWire(v.wire), v);
      }
      for (final LandmarkKind v in LandmarkKind.values) {
        expect(LandmarkKind.fromWire(v.wire), v);
      }
    });
  });
}
