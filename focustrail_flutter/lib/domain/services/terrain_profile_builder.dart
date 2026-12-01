import 'dart:math' as math;

import '../models/enums.dart';
import '../models/milestone.dart';
import '../models/route.dart';
import '../models/terrain_profile.dart';

/// 从路线派生地形段表（不需要修改 `routes.json`）。
///
/// 断点优先取里程碑 km，区间过长时按 [maxSegmentKm] 细分；
/// 海拔由坐标（按官方里程缩放后）线性插值得到。
class TerrainProfileBuilder {
  const TerrainProfileBuilder({this.maxSegmentKm = 5});

  final double maxSegmentKm;

  List<TerrainSegment> build(Route route) => buildFrom(
    coordinates: route.coordinates,
    milestones: route.milestones,
    distanceKm: route.distanceKm,
    textBlob:
        '${route.name} ${route.englishName} ${route.intro} '
        '${route.themes.join(' ')}',
  );

  List<TerrainSegment> buildFrom({
    required List<LatLngPoint> coordinates,
    required List<Milestone> milestones,
    required double distanceKm,
    String textBlob = '',
  }) {
    if (distanceKm <= 0) return const <TerrainSegment>[];

    final Set<double> breakpoints = <double>{0, distanceKm};
    for (final Milestone m in milestones) {
      if (m.km > 0 && m.km < distanceKm) breakpoints.add(m.km);
    }
    final List<double> sorted = breakpoints.toList()..sort();

    final List<double> ticks = <double>[];
    for (int i = 0; i < sorted.length - 1; i += 1) {
      final double a = sorted[i];
      final double b = sorted[i + 1];
      final double span = b - a;
      final int n = math.max(1, (span / maxSegmentKm).ceil());
      for (int j = 0; j < n; j += 1) {
        ticks.add(a + span * j / n);
      }
    }
    ticks.add(sorted.last);

    final Set<TerrainTag> keywords = _keywordTags(textBlob);
    final List<TerrainSegment> segments = <TerrainSegment>[];
    for (int i = 0; i < ticks.length - 1; i += 1) {
      final double start = ticks[i];
      final double end = ticks[i + 1];
      final double eleStart = _eleAtKm(coordinates, start, distanceKm);
      final double eleEnd = _eleAtKm(coordinates, end, distanceKm);
      final double meanEle = (eleStart + eleEnd) / 2;
      final double slope = (eleEnd - eleStart) / ((end - start) * 1000);
      final MilestoneIcon? anchor = _anchorAt(milestones, end, distanceKm);
      segments.add(
        TerrainSegment(
          startKm: start,
          endKm: end,
          meanEle: meanEle,
          slope: slope,
          tags: _tagsFor(
            meanEle: meanEle,
            slope: slope,
            anchor: anchor,
            keywords: keywords,
          ),
          anchor: anchor,
        ),
      );
    }
    return segments;
  }

  Set<TerrainTag> _tagsFor({
    required double meanEle,
    required double slope,
    required MilestoneIcon? anchor,
    required Set<TerrainTag> keywords,
  }) {
    final Set<TerrainTag> tags = <TerrainTag>{};
    if (meanEle >= 3500) {
      tags.addAll(<TerrainTag>[TerrainTag.snow, TerrainTag.alpine]);
    } else if (meanEle >= 2500) {
      tags.addAll(<TerrainTag>[TerrainTag.alpine, TerrainTag.montane]);
    } else if (meanEle >= 1200) {
      tags.add(TerrainTag.montane);
    } else {
      tags.add(TerrainTag.lowland);
    }
    if (slope > 0.04) tags.add(TerrainTag.scree);

    if (anchor == MilestoneIcon.camp) tags.add(TerrainTag.camp);
    if (anchor == MilestoneIcon.village) tags.add(TerrainTag.village);
    if (anchor == MilestoneIcon.pass) tags.add(TerrainTag.pass);
    if (anchor == MilestoneIcon.peak) tags.add(TerrainTag.peak);

    tags.addAll(keywords);
    return tags;
  }

  Set<TerrainTag> _keywordTags(String textBlob) {
    final String text = textBlob.toLowerCase();
    final Set<TerrainTag> tags = <TerrainTag>{};
    bool has(List<String> words) =>
        words.any((String word) => text.contains(word));
    if (has(<String>['溪', 'creek', 'stream', 'valley', 'river', '峡谷'])) {
      tags.add(TerrainTag.creek);
    }
    if (has(<String>['林', 'forest', 'wood', 'jungle'])) {
      tags.add(TerrainTag.forest);
    }
    if (has(<String>['草甸', 'meadow'])) tags.add(TerrainTag.meadow);
    if (has(<String>['冰川', 'glacier', '雪', 'snow'])) tags.add(TerrainTag.snow);
    if (has(<String>['碎石', 'scree', 'rubble', 'rocky'])) {
      tags.add(TerrainTag.scree);
    }
    if (has(<String>['营地', 'camp'])) tags.add(TerrainTag.camp);
    if (has(<String>['村', 'village'])) tags.add(TerrainTag.village);
    return tags;
  }

  MilestoneIcon? _anchorAt(
    List<Milestone> milestones,
    double km,
    double distanceKm,
  ) {
    for (final Milestone m in milestones) {
      if ((m.km - km).abs() < 1e-6) return m.icon;
    }
    if ((km - distanceKm).abs() < 1e-6 && milestones.isNotEmpty) {
      return milestones.last.icon;
    }
    return null;
  }

  double _eleAtKm(List<LatLngPoint> coordinates, double km, double totalKm) {
    if (coordinates.isEmpty) return 0;
    if (coordinates.length == 1) return coordinates.first.ele;

    final List<double> cumulative = <double>[0];
    double sum = 0;
    for (int i = 1; i < coordinates.length; i += 1) {
      sum += _distanceMeters(coordinates[i - 1], coordinates[i]);
      cumulative.add(sum);
    }
    if (sum <= 0) return coordinates.first.ele;

    final double target = (km / totalKm) * sum;
    for (int i = 1; i < coordinates.length; i += 1) {
      if (cumulative[i] >= target) {
        final double span = cumulative[i] - cumulative[i - 1];
        final double t = span <= 0 ? 0 : (target - cumulative[i - 1]) / span;
        return coordinates[i - 1].ele +
            (coordinates[i].ele - coordinates[i - 1].ele) * t;
      }
    }
    return coordinates.last.ele;
  }

  double _distanceMeters(LatLngPoint a, LatLngPoint b) {
    const double radius = 6371000;
    final double dLat = (b.lat - a.lat) * math.pi / 180;
    final double dLng = (b.lng - a.lng) * math.pi / 180;
    final double la1 = a.lat * math.pi / 180;
    final double la2 = b.lat * math.pi / 180;
    final double sinLat = math.sin(dLat / 2);
    final double sinLng = math.sin(dLng / 2);
    final double h =
        sinLat * sinLat + math.cos(la1) * math.cos(la2) * sinLng * sinLng;
    return 2 * radius * math.asin(math.sqrt(h));
  }
}