import 'dart:math' as math;

import '../models/route.dart';

const double earthRadiusMeters = 6371000;

/// 两点间大圆距离（米）。
double haversineMeters(LatLngPoint a, LatLngPoint b) {
  double toRad(double deg) => deg * math.pi / 180;
  final double dLat = toRad(b.lat - a.lat);
  final double dLng = toRad(b.lng - a.lng);
  final double sinLat = math.sin(dLat / 2);
  final double sinLng = math.sin(dLng / 2);
  final double h =
      sinLat * sinLat +
      math.cos(toRad(a.lat)) * math.cos(toRad(b.lat)) * sinLng * sinLng;
  return 2 * earthRadiusMeters * math.asin(math.min(1, math.sqrt(h)));
}

/// 轨迹是否已足够密：点数 ≥ 里程×15 或最大段长 ≤ 60m。
///
/// 真实轨迹（OSM/BRouter/GPX 重建，段长 ≤ 60m）直接使用原始坐标，
/// 不再做 Catmull-Rom 加密，避免回头弯被抹圆与过冲；仅遗留稀疏示意线才加密。
bool isDenseTrack(List<LatLngPoint> points, double distanceKm) {
  if (points.length < 2) return false;
  if (distanceKm > 0 && points.length >= distanceKm * 15) return true;
  for (int i = 1; i < points.length; i += 1) {
    if (haversineMeters(points[i - 1], points[i]) > 60) return false;
  }
  return true;
}

/// Catmull-Rom 插值：把稀疏路线（如 12 点）加密成有形态的轨迹。
///
/// 每对相邻点之间插入 [segmentsPerLeg] 个子段（共插入 `segmentsPerLeg - 1`
/// 个中间点），`n` 个点变成约 `(n - 1) * segmentsPerLeg + 1` 个点。
/// - 原始点严格保留（含首尾端点），保证里程碑锚点不漂移；
/// - 经纬度走 Catmull-Rom，海拔走线性插值（不伪造不存在的地形起伏）；
/// - 只改变几何形态，**不改变里程语义**：调用方仍用 [buildCumulativeTrack]
///   按官方 `distanceKm` 归一化。
///
/// [segmentsPerLeg] 为 1 或点数不足 2 时原样返回。
List<LatLngPoint> densifyTrack(
  List<LatLngPoint> points, {
  int segmentsPerLeg = 10,
}) {
  if (points.length < 2 || segmentsPerLeg <= 1) {
    return List<LatLngPoint>.unmodifiable(points);
  }

  // Catmull-Rom 统一参数化：P(t) = 0.5 * ((2P1) + (-P0+P2)t +
  //   (2P0-5P1+4P2-P3)t² + (-P0+3P1-3P2+P3)t³)
  double catmullRom(double p0, double p1, double p2, double p3, double t) {
    final double t2 = t * t;
    final double t3 = t2 * t;
    return 0.5 *
        (2 * p1 +
            (-p0 + p2) * t +
            (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 +
            (-p0 + 3 * p1 - 3 * p2 + p3) * t3);
  }

  final List<LatLngPoint> result = <LatLngPoint>[];
  for (int i = 0; i < points.length - 1; i += 1) {
    final LatLngPoint p1 = points[i];
    final LatLngPoint p2 = points[i + 1];
    final LatLngPoint p0 = points[i == 0 ? 0 : i - 1];
    final LatLngPoint p3 =
        points[i + 2 >= points.length ? points.length - 1 : i + 2];
    for (int s = 0; s < segmentsPerLeg; s += 1) {
      final double t = s / segmentsPerLeg;
      result.add(
        LatLngPoint(
          lat: catmullRom(p0.lat, p1.lat, p2.lat, p3.lat, t),
          lng: catmullRom(p0.lng, p1.lng, p2.lng, p3.lng, t),
          ele: p1.ele + (p2.ele - p1.ele) * t,
        ),
      );
    }
  }
  // 严格保留末端点（循环只产出各段的 t∈[0,1) 点，不含最后一段终点）。
  result.add(points.last);
  return List<LatLngPoint>.unmodifiable(result);
}

/// 累计里程表（已按官方里程整体缩放）。
class CumulativeTrack {
  const CumulativeTrack({
    required this.points,
    required this.cumMeters,
    required this.rawTotalMeters,
  });

  final List<LatLngPoint> points;
  final List<double> cumMeters;
  final double rawTotalMeters;
}

/// 按官方 `distanceKm` 归一化，保证里程碑与轨迹 1:1 对齐。
CumulativeTrack buildCumulativeTrack(
  List<LatLngPoint> points,
  double officialDistanceKm,
) {
  if (points.isEmpty) {
    return const CumulativeTrack(
      points: <LatLngPoint>[],
      cumMeters: <double>[0],
      rawTotalMeters: 0,
    );
  }
  final List<double> rawCum = <double>[0];
  for (int i = 1; i < points.length; i += 1) {
    rawCum.add(rawCum[i - 1] + haversineMeters(points[i - 1], points[i]));
  }
  final double rawTotal = rawCum.last == 0 ? 1 : rawCum.last;
  final double scale = officialDistanceKm * 1000 / rawTotal;
  return CumulativeTrack(
    points: points,
    cumMeters: rawCum.map((double d) => d * scale).toList(growable: false),
    rawTotalMeters: rawTotal,
  );
}

/// 轨迹插值结果。
class TrackPosition {
  const TrackPosition({
    required this.lat,
    required this.lng,
    required this.ele,
    required this.segmentIndex,
  });

  final double lat;
  final double lng;
  final double ele;
  final int segmentIndex;

  Map<String, Object?> toJson() => <String, Object?>{
    'lat': lat,
    'lng': lng,
    'ele': ele,
    'segmentIndex': segmentIndex,
  };
}

/// 二分 + 线性插值（海拔取整）。
TrackPosition getPositionAtMeters(CumulativeTrack track, double targetMeters) {
  final List<LatLngPoint> points = track.points;
  if (points.isEmpty) {
    return const TrackPosition(lat: 0, lng: 0, ele: 0, segmentIndex: 0);
  }
  if (targetMeters <= 0 || points.length == 1) {
    final LatLngPoint p = points.first;
    return TrackPosition(lat: p.lat, lng: p.lng, ele: p.ele, segmentIndex: 0);
  }
  final double total = track.cumMeters.last;
  if (targetMeters >= total) {
    final LatLngPoint p = points.last;
    return TrackPosition(
      lat: p.lat,
      lng: p.lng,
      ele: p.ele,
      segmentIndex: points.length - 1,
    );
  }

  int lo = 0;
  int hi = track.cumMeters.length - 1;
  while (lo + 1 < hi) {
    final int mid = (lo + hi) >> 1;
    if (track.cumMeters[mid] <= targetMeters) {
      lo = mid;
    } else {
      hi = mid;
    }
  }

  final double segStart = track.cumMeters[lo];
  final double segEnd = track.cumMeters[hi];
  final double span = segEnd - segStart == 0 ? 1 : segEnd - segStart;
  final double t = ((targetMeters - segStart) / span).clamp(0.0, 1.0);
  final LatLngPoint p0 = points[lo];
  final LatLngPoint p1 = points[hi];
  return TrackPosition(
    lat: p0.lat + (p1.lat - p0.lat) * t,
    lng: p0.lng + (p1.lng - p0.lng) * t,
    ele: (p0.ele + (p1.ele - p0.ele) * t).roundToDouble(),
    segmentIndex: lo,
  );
}

/// 前进方向方位角（0..360，正北为 0）。
///
/// 直译 Web `FocusTrailMap25D.tsx` 的 `computeForwardBearing`：
/// 取当前位置后方 80m 与前方最多 380m 的两点连线的方位角；
/// 两点重合（路线过短或位于端点）时回退到 -18°（等价 342°）。
double computeForwardBearing(CumulativeTrack track, double walkedMeters) {
  if (track.points.length < 2 || track.cumMeters.isEmpty) return 342;
  final double total = track.cumMeters.last;
  final double ahead = math.min(total, math.max(0, walkedMeters) + 380);
  final TrackPosition p1 = getPositionAtMeters(
    track,
    math.max(0, walkedMeters - 80),
  );
  final TrackPosition p2 = getPositionAtMeters(track, ahead);
  if ((p1.lat - p2.lat).abs() < 1e-6 && (p1.lng - p2.lng).abs() < 1e-6) {
    return 342;
  }
  double toRad(double deg) => deg * math.pi / 180;
  final double dLng = toRad(p2.lng - p1.lng);
  final double y = math.sin(dLng) * math.cos(toRad(p2.lat));
  final double x =
      math.cos(toRad(p1.lat)) * math.sin(toRad(p2.lat)) -
      math.sin(toRad(p1.lat)) * math.cos(toRad(p2.lat)) * math.cos(dLng);
  final double bearing = math.atan2(y, x) * 180 / math.pi;
  return (bearing + 360) % 360;
}

/// 已走 / 未走轨迹分段。
class SplitTrack {
  const SplitTrack({required this.walked, required this.remaining});

  final List<List<double>> walked;
  final List<List<double>> remaining;
}

/// 在 `walkedMeters` 处切分轨迹。
SplitTrack splitTrackAtMeters(CumulativeTrack track, double walkedMeters) {
  final List<LatLngPoint> points = track.points;
  if (points.isEmpty) {
    return const SplitTrack(
      walked: <List<double>>[],
      remaining: <List<double>>[],
    );
  }
  final double total = track.cumMeters.last;
  List<double> toPair(LatLngPoint p) => <double>[p.lat, p.lng];

  if (walkedMeters <= 0) {
    return SplitTrack(
      walked: const <List<double>>[],
      remaining: points.map(toPair).toList(growable: false),
    );
  }
  if (walkedMeters >= total) {
    return SplitTrack(
      walked: points.map(toPair).toList(growable: false),
      remaining: const <List<double>>[],
    );
  }

  final TrackPosition pos = getPositionAtMeters(track, walkedMeters);
  final List<List<double>> walked = <List<double>>[];
  final List<List<double>> remaining = <List<double>>[
    <double>[pos.lat, pos.lng],
  ];
  for (int i = 0; i < points.length; i += 1) {
    if (i <= pos.segmentIndex) {
      walked.add(toPair(points[i]));
    } else {
      remaining.add(toPair(points[i]));
    }
  }
  walked.add(<double>[pos.lat, pos.lng]);
  return SplitTrack(walked: walked, remaining: remaining);
}
