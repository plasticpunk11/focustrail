import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/milestone.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/terrain_profile.dart';
import 'package:focustrail_flutter/domain/services/soundscape_director.dart';
import 'package:focustrail_flutter/domain/services/soundscape_mapping.dart';
import 'package:focustrail_flutter/domain/services/terrain_profile_builder.dart';

void main() {
  const TerrainProfileBuilder builder = TerrainProfileBuilder();
  final List<LatLngPoint> coordinates = <LatLngPoint>[
    const LatLngPoint(lat: 30.0, lng: 100.0, ele: 1000),
    const LatLngPoint(lat: 30.01, lng: 100.0, ele: 1200),
    const LatLngPoint(lat: 30.02, lng: 100.0, ele: 1500),
    const LatLngPoint(lat: 30.03, lng: 100.0, ele: 1300),
  ];
  final List<Milestone> milestones = <Milestone>[
    const Milestone(
      name: '起点',
      km: 0,
      icon: MilestoneIcon.start,
      note: '',
    ),
    const Milestone(name: '营地', km: 2, icon: MilestoneIcon.camp, note: ''),
    const Milestone(
      name: '峰顶',
      km: 4,
      icon: MilestoneIcon.peak,
      note: '',
      isFinish: true,
    ),
  ];
  final List<TerrainSegment> profile = builder.buildFrom(
    coordinates: coordinates,
    milestones: milestones,
    distanceKm: 4,
    textBlob: '溪流 森林',
  );

  group('TerrainProfileBuilder', () {
    test('分段覆盖 0..distanceKm 且连续', () {
      expect(profile, isNotEmpty);
      expect(profile.first.startKm, 0);
      expect(profile.last.endKm, 4);
      for (int i = 0; i < profile.length - 1; i += 1) {
        expect(profile[i].endKm, profile[i + 1].startKm);
      }
    });

    test('关键词与里程碑生成地形标签', () {
      final Set<TerrainTag> all = profile
          .expand((TerrainSegment s) => s.tags)
          .toSet();
      expect(all, contains(TerrainTag.creek));
      expect(all, contains(TerrainTag.forest));
      expect(all, contains(TerrainTag.camp));
      expect(all, contains(TerrainTag.peak));
    });

    test('海拔均值来自坐标插值', () {
      expect(profile.first.meanEle, greaterThan(1000));
      expect(profile.first.meanEle, lessThan(1500));
    });
  });

  group('SoundscapeMapping', () {
    test('溪谷林间映射到 stream/leaves/birds', () {
      const TerrainSegment seg = TerrainSegment(
        startKm: 0,
        endKm: 1,
        meanEle: 1500,
        slope: 0,
        tags: <TerrainTag>{TerrainTag.creek, TerrainTag.forest},
      );
      final Map<AmbientSoundChannel, double> w = const SoundscapeMapping()
          .weightsFor(seg);
      expect(w[AmbientSoundChannel.stream], greaterThan(0));
      expect(w[AmbientSoundChannel.leaves], greaterThan(0));
      expect(w[AmbientSoundChannel.birds], greaterThan(0));
    });

    test('营地映射到 campfire', () {
      const TerrainSegment seg = TerrainSegment(
        startKm: 0,
        endKm: 1,
        meanEle: 2000,
        slope: 0,
        tags: <TerrainTag>{TerrainTag.camp},
      );
      final Map<AmbientSoundChannel, double> w = const SoundscapeMapping()
          .weightsFor(seg);
      expect(w[AmbientSoundChannel.campfire], greaterThan(0));
    });

    test('雪线映射到 snowwind', () {
      const TerrainSegment seg = TerrainSegment(
        startKm: 0,
        endKm: 1,
        meanEle: 4200,
        slope: 0,
        tags: <TerrainTag>{TerrainTag.snow},
      );
      final Map<AmbientSoundChannel, double> w = const SoundscapeMapping()
          .weightsFor(seg);
      expect(w[AmbientSoundChannel.snowwind], greaterThan(0));
    });

    test('夜间林间映射到 crickets 而非 birds', () {
      const TerrainSegment seg = TerrainSegment(
        startKm: 0,
        endKm: 1,
        meanEle: 1500,
        slope: 0,
        tags: <TerrainTag>{TerrainTag.forest},
      );
      final Map<AmbientSoundChannel, double> w = const SoundscapeMapping()
          .weightsFor(seg, isNight: true);
      expect(w[AmbientSoundChannel.crickets], greaterThan(0));
      expect(w[AmbientSoundChannel.birds], 0);
    });
  });

  group('SoundscapeDirector', () {
    test('首次立即给出混音，短时间重复不切换', () {
      final SoundscapeDirector director = SoundscapeDirector();
      final DateTime t0 = DateTime(2026, 1, 1, 8);
      final first = director.evaluate(
        profile: profile,
        meters: 100,
        isBreak: false,
        now: t0,
      );
      expect(first, isNotNull);
      final again = director.evaluate(
        profile: profile,
        meters: 100,
        isBreak: false,
        now: t0.add(const Duration(seconds: 5)),
      );
      expect(again, isNull);
    });

    test('进入休息切到营地篝火', () {
      final SoundscapeDirector director = SoundscapeDirector();
      final DateTime t0 = DateTime(2026, 1, 1, 8);
      director.evaluate(
        profile: profile,
        meters: 100,
        isBreak: false,
        now: t0,
      );
      final rest = director.evaluate(
        profile: profile,
        meters: 100,
        isBreak: true,
        now: t0.add(const Duration(seconds: 1)),
      );
      expect(rest, isNotNull);
      expect(rest!.campfire, greaterThan(0));
    });

    test('前进足够远后切换新段', () {
      final SoundscapeDirector director = SoundscapeDirector(
        minDwell: const Duration(seconds: 1),
        hysteresisKm: 0.01,
      );
      final DateTime t0 = DateTime(2026, 1, 1, 8);
      director.evaluate(
        profile: profile,
        meters: 100,
        isBreak: false,
        now: t0,
      );
      final next = director.evaluate(
        profile: profile,
        meters: 2600,
        isBreak: false,
        now: t0.add(const Duration(minutes: 2)),
      );
      expect(next, isNotNull);
    });
  });
}