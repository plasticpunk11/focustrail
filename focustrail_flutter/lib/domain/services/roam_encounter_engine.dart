import 'dart:math' as math;

import '../models/roam_encounter.dart';
import '../models/roam_graph.dart';
import '../models/roam_session.dart';
import '../models/route.dart';
import '../support/roam_policy.dart';
import 'track_geometry.dart';

const double _earthRadiusMeters = 6371008.8;

class _Projection {
  const _Projection({required this.distanceM, required this.alongM});

  final double distanceM;
  final double alongM;
}

_Projection? _nearestOnPolyline(LatLngPoint point, List<LatLngPoint> points) {
  if (points.length < 2) return null;
  _Projection? best;
  double along = 0;
  for (int i = 1; i < points.length; i += 1) {
    final LatLngPoint a = points[i - 1];
    final LatLngPoint b = points[i];
    final double segLen = haversineMeters(a, b);
    final double latRad = a.lat * math.pi / 180;
    const double ax = 0;
    const double ay = 0;
    final double bx =
        (b.lng - a.lng) * math.pi / 180 * _earthRadiusMeters * math.cos(latRad);
    final double by = (b.lat - a.lat) * math.pi / 180 * _earthRadiusMeters;
    final double px =
        (point.lng - a.lng) *
        math.pi /
        180 *
        _earthRadiusMeters *
        math.cos(latRad);
    final double py = (point.lat - a.lat) * math.pi / 180 * _earthRadiusMeters;
    final double dx = bx - ax;
    final double dy = by - ay;
    final double lenSq = dx * dx + dy * dy;
    final double t = lenSq == 0
        ? 0
        : (((px - ax) * dx + (py - ay) * dy) / lenSq).clamp(0.0, 1.0);
    final double lat = a.lat + (b.lat - a.lat) * t;
    final double lng = a.lng + (b.lng - a.lng) * t;
    final double distanceM = haversineMeters(
      point,
      LatLngPoint(lat: lat, lng: lng, ele: 0),
    );
    final _Projection candidate = _Projection(
      distanceM: distanceM,
      alongM: along + segLen * t,
    );
    if (best == null || candidate.distanceM < best.distanceM) best = candidate;
    along += segLen;
  }
  return best;
}

class _Candidate {
  const _Candidate({
    required this.poi,
    required this.atM,
    required this.offsetM,
  });

  final RoamPoi poi;
  final double atM;
  final double offsetM;
}

/// 从生成路线的边序列与图上 POI 规划 encounter 锚点。
///
/// 规则：POI 距边 ≤50m；按里程排序；相邻至少 85m；前 4 个尽量类别多样；
/// 最多 30 个；同一 POI 只出现一次。
class RoamEncounterPlanner {
  const RoamEncounterPlanner({
    this.minSpacingM = 85,
    this.maxEncounters = 30,
    this.minCategoryDiversityCount = 4,
    this.maxPoiDistanceM = kRoamMaxPoiDistanceM,
  });

  final double minSpacingM;
  final int maxEncounters;
  final int minCategoryDiversityCount;
  final double maxPoiDistanceM;

  List<RoamEncounterSeed> plan({
    required RoamGraph graph,
    required RoamRoute route,
  }) {
    if (route.edgeIds.isEmpty) return const <RoamEncounterSeed>[];
    final Map<String, RoamEdge> edgeById = graph.edgeById;
    final Map<String, RoamPoi> poiById = graph.poiById;
    final List<_Candidate> candidates = <_Candidate>[];
    final Set<String> seenPoi = <String>{};
    double cumulative = 0;
    for (int i = 0; i < route.edgeIds.length; i += 1) {
      final RoamEdge? edge = edgeById[route.edgeIds[i]];
      if (edge == null) continue;
      final bool forward =
          i >= route.nodeIds.length || route.nodeIds[i] == edge.fromNodeId;
      final List<LatLngPoint> geometry = forward
          ? edge.geometry
          : edge.geometry.reversed.toList(growable: false);
      for (final String poiId in edge.poiIds) {
        if (seenPoi.contains(poiId)) continue;
        final RoamPoi? poi = poiById[poiId];
        if (poi == null) continue;
        final _Projection? projection = _nearestOnPolyline(
          LatLngPoint(lat: poi.lat, lng: poi.lng, ele: 0),
          geometry,
        );
        if (projection == null || projection.distanceM > maxPoiDistanceM) {
          continue;
        }
        seenPoi.add(poiId);
        candidates.add(
          _Candidate(
            poi: poi,
            atM: cumulative + projection.alongM,
            offsetM: projection.distanceM,
          ),
        );
      }
      cumulative += edge.lengthM;
    }
    candidates.sort((_Candidate a, _Candidate b) => a.atM.compareTo(b.atM));
    final List<RoamEncounterSeed> selected = <RoamEncounterSeed>[];
    final Set<RoamPoiCategory> usedCategories = <RoamPoiCategory>{};
    double? lastAtM;
    for (final _Candidate candidate in candidates) {
      if (selected.length >= maxEncounters) break;
      if (lastAtM != null && candidate.atM - lastAtM < minSpacingM) continue;
      if (selected.length >= minCategoryDiversityCount &&
          usedCategories.contains(candidate.poi.category)) {
        continue;
      }
      selected.add(
        RoamEncounterSeed(
          poiId: candidate.poi.id,
          name: candidate.poi.name,
          nameEn: candidate.poi.nameEn,
          category: candidate.poi.category,
          atM: candidate.atM,
          lat: candidate.poi.lat,
          lng: candidate.poi.lng,
          offsetM: candidate.offsetM,
          shortLineKey: candidate.poi.shortLineKey,
        ),
      );
      usedCategories.add(candidate.poi.category);
      lastAtM = candidate.atM;
    }
    return List<RoamEncounterSeed>.unmodifiable(selected);
  }
}

/// 运行期 encounter 触发引擎：按已走里程触发，带 80m/45s 冷却与去重。
class RoamEncounterEngine {
  const RoamEncounterEngine({
    this.minGapMeters = 80,
    this.minGapSeconds = 45,
    this.metersPerMinute = 100,
  });

  final double minGapMeters;
  final double minGapSeconds;
  final double metersPerMinute;

  List<RoamEncounter> evaluate({
    required List<RoamEncounterSeed> seeds,
    required double walkedMeters,
    required double effectiveSeconds,
    required Set<String> triggeredPoiIds,
    double? lastTriggeredAtMeters,
    double? lastTriggeredAtSeconds,
    DateTime? now,
  }) {
    final List<RoamEncounterSeed> sorted = List<RoamEncounterSeed>.of(seeds)
      ..sort(
        (RoamEncounterSeed a, RoamEncounterSeed b) => a.atM.compareTo(b.atM),
      );
    final List<RoamEncounter> triggered = <RoamEncounter>[];
    double? lastM = lastTriggeredAtMeters;
    double? lastS = lastTriggeredAtSeconds;
    final DateTime timestamp = now ?? DateTime.now();
    for (final RoamEncounterSeed seed in sorted) {
      if (seed.atM > walkedMeters + 1e-9) continue;
      if (triggeredPoiIds.contains(seed.poiId)) continue;
      final double atSeconds = seed.atM / metersPerMinute * 60;
      if (effectiveSeconds + 1e-9 < atSeconds) continue;
      if (lastM != null && seed.atM - lastM < minGapMeters) continue;
      if (lastS != null && atSeconds - lastS < minGapSeconds) continue;
      triggeredPoiIds.add(seed.poiId);
      triggered.add(
        RoamEncounter(
          poiId: seed.poiId,
          name: seed.name,
          category: seed.category,
          atM: seed.atM,
          atSeconds: atSeconds,
          triggeredAt: timestamp,
        ),
      );
      lastM = seed.atM;
      lastS = atSeconds;
    }
    return triggered;
  }

  /// 恢复会话时静默标记已走过的 POI，不弹 toast。
  Set<String> restoreTriggered({
    required List<RoamEncounterSeed> seeds,
    required double walkedMeters,
  }) => seeds
      .where((RoamEncounterSeed seed) => seed.atM <= walkedMeters + 1e-9)
      .map((RoamEncounterSeed seed) => seed.poiId)
      .toSet();
}
