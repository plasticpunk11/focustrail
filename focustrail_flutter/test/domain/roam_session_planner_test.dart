import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/roam_session_spec.dart';
import 'package:focustrail_flutter/domain/services/roam_session_planner.dart';
import 'package:focustrail_flutter/domain/support/roam_policy.dart';

import '../support/roam_fixtures.dart';

DepartureConfig _config({
  TimerMode mode = TimerMode.countdown,
  int durationMinutes = 15,
  int pomoPeriod = 25,
}) => DepartureConfig(
  durationMinutes: durationMinutes,
  timerMode: mode,
  tagId: 'tag-work',
  ambientSound: AmbientSoundType.none,
  ambientMix: const AmbientMixLevels(),
  focusModeSync: true,
  demoSpeedMultiplier: 1,
  pomodoroFocusMinutes: pomoPeriod,
);

void main() {
  group('漫游时长与目标里程口径', () {
    test('倒计时 5–90 分钟、5 分钟步进；目标里程 = 分钟 × 100 × 1.2', () {
      expect(
        roamPlannedMinutes(
          mode: TimerMode.countdown,
          durationMinutes: 15,
          pomoPeriod: 25,
        ),
        15,
      );
      expect(
        roamTargetMeters(
          mode: TimerMode.countdown,
          durationMinutes: 15,
          pomoPeriod: 25,
        ),
        closeTo(1800, 1e-9),
      );
      expect(
        roamTargetMeters(
          mode: TimerMode.countdown,
          durationMinutes: 45,
          pomoPeriod: 25,
        ),
        closeTo(5400, 1e-9),
      );
      expect(
        roamTargetMeters(
          mode: TimerMode.countdown,
          durationMinutes: 90,
          pomoPeriod: 25,
        ),
        closeTo(10800, 1e-9),
      );
      expect(
        roamPlannedMinutes(
          mode: TimerMode.countdown,
          durationMinutes: 120,
          pomoPeriod: 25,
        ),
        kRoamMaxMinutes,
      );
      expect(
        roamPlannedMinutes(
          mode: TimerMode.countdown,
          durationMinutes: 1,
          pomoPeriod: 25,
        ),
        kRoamMinMinutes,
      );
    });

    test('正计时上限 90 分钟；番茄 10–60 分钟', () {
      expect(
        roamPlannedMinutes(
          mode: TimerMode.countup,
          durationMinutes: 15,
          pomoPeriod: 25,
        ),
        90,
      );
      expect(
        roamTargetMeters(
          mode: TimerMode.countup,
          durationMinutes: 15,
          pomoPeriod: 25,
        ),
        closeTo(10800, 1e-9),
      );
      expect(
        roamPlannedMinutes(
          mode: TimerMode.pomodoro,
          durationMinutes: 15,
          pomoPeriod: 25,
        ),
        25,
      );
      expect(
        roamTargetMeters(
          mode: TimerMode.pomodoro,
          durationMinutes: 15,
          pomoPeriod: 25,
        ),
        closeTo(3000, 1e-9),
      );
      expect(
        roamPlannedMinutes(
          mode: TimerMode.pomodoro,
          durationMinutes: 15,
          pomoPeriod: 5,
        ),
        kRoamPomodoroMinMinutes,
      );
      expect(
        roamPlannedMinutes(
          mode: TimerMode.pomodoro,
          durationMinutes: 15,
          pomoPeriod: 90,
        ),
        kRoamPomodoroMaxMinutes,
      );
    });
  });

  group('RoamSessionPlanner', () {
    test('生成 RoamSessionSpec：合成 Route 经 RoamRouteResolver、快照可还原', () {
      final RoamPlace place = testRoamPlace();
      final RoamSessionSpec spec = const RoamSessionPlanner().plan(
        place: place,
        graph: testRoamGraph(),
        config: _config(durationMinutes: 15),
        seed: 'seed-a',
      );
      expect(spec.place, place);
      expect(spec.routeId, 'roam:test:seed-a');
      expect(spec.placeId, 'test');
      expect(spec.seed, 'seed-a');
      expect(spec.targetMeters, closeTo(1800, 1e-9));
      expect(spec.route.id, 'roam:test:seed-a');
      expect(spec.route.name, '测试 · 漫游');
      expect(spec.route.milestones, isEmpty);
      expect(spec.route.distanceKm, closeTo(spec.distanceMeters / 1000, 1e-9));
      expect(spec.encounters, isNotEmpty);
      expect(spec.graphVersion, kRoamGraphVersion);
      expect(spec.algorithmVersion, kRoamAlgorithmVersion);

      final RoamRoute decoded = RoamRoute.fromJson(
        (jsonDecode(spec.routeSnapshotJson) as Map).cast<String, dynamic>(),
      );
      expect(decoded, spec.roamRoute);
    });

    test('真实地点按 15 分钟目标里程生成路线', () {
      final RoamPlace place = loadRoamPlacesFromDisk().first;
      final RoamSessionSpec spec = const RoamSessionPlanner().plan(
        place: place,
        graph: loadRoamGraphFromDisk(place),
        config: _config(durationMinutes: 15),
        seed: 'real-seed',
      );
      expect(spec.routeId, 'roam:${place.id}:real-seed');
      expect(spec.targetMeters, closeTo(1800, 1e-9));
      expect(spec.distanceMeters, greaterThanOrEqualTo(spec.targetMeters));
      expect(spec.route.coordinates, isNotEmpty);
      expect(spec.route.milestones, isEmpty);
    });
  });
}
