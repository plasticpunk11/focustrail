import 'dart:math' as math;

import '../../domain/models/landmark.dart';
import '../../domain/models/route.dart';

/// 当前地图视野（经纬度包围盒）。
class MapViewBounds {
  const MapViewBounds({
    required this.south,
    required this.west,
    required this.north,
    required this.east,
  });

  factory MapViewBounds.fromGeoBounds(GeoBounds bounds) => MapViewBounds(
    south: bounds.south,
    west: bounds.west,
    north: bounds.north,
    east: bounds.east,
  );

  factory MapViewBounds.fromPoints(Iterable<LatLngPoint> points) {
    double south = 90;
    double west = 180;
    double north = -90;
    double east = -180;
    bool any = false;
    for (final LatLngPoint point in points) {
      any = true;
      south = math.min(south, point.lat);
      north = math.max(north, point.lat);
      west = math.min(west, point.lng);
      east = math.max(east, point.lng);
    }
    if (!any) {
      return const MapViewBounds(south: -85, west: -180, north: 85, east: 180);
    }
    return MapViewBounds(south: south, west: west, north: north, east: east);
  }

  final double south;
  final double west;
  final double north;
  final double east;

  bool contains(LatLngPoint point) {
    final double lat = point.lat;
    final double lng = point.lng;
    final bool latOk = lat >= south && lat <= north;
    if (west <= east) {
      return latOk && lng >= west && lng <= east;
    }
    // 跨 180 经线。
    return latOk && (lng >= west || lng <= east);
  }

  bool containsLatLng(double lat, double lng) =>
      contains(LatLngPoint(lat: lat, lng: lng, ele: 0));

  double get latSpan => north - south;
  double get lngSpan => east - west;

  MapViewBounds inflate(double factor) {
    final double dLat = latSpan * factor;
    final double dLng = lngSpan * factor;
    return MapViewBounds(
      south: (south - dLat).clamp(-85.0, 85.0),
      west: (west - dLng).clamp(-180.0, 180.0),
      north: (north + dLat).clamp(-85.0, 85.0),
      east: (east + dLng).clamp(-180.0, 180.0),
    );
  }
}

/// 视野内路线（任一坐标落在包围盒内，对齐 Web `b.contains`）。
List<String> visibleRouteIds({
  required List<Route> routes,
  required MapViewBounds bounds,
}) {
  final List<String> result = <String>[];
  for (final Route route in routes) {
    for (final LatLngPoint point in route.coordinates) {
      if (bounds.contains(point)) {
        result.add(route.id);
        break;
      }
    }
  }
  return result;
}

/// 视野内地标。
List<TrailLandmark> landmarksInBounds({
  required List<TrailLandmark> landmarks,
  required MapViewBounds bounds,
}) {
  return landmarks
      .where((TrailLandmark lm) => bounds.containsLatLng(lm.lat, lm.lng))
      .toList(growable: false);
}

/// 相机拟合结果（纯数学，便于单测）。
class FitCamera {
  const FitCamera({required this.lat, required this.lng, required this.zoom});

  final double lat;
  final double lng;
  final double zoom;

  static const FitCamera fallback = FitCamera(lat: 27.5, lng: 100, zoom: 3.2);
}

double _latToMercatorY(double lat) {
  final double clamped = lat.clamp(-85.05112878, 85.05112878);
  return math.log(math.tan(math.pi / 4 + clamped * math.pi / 360));
}

double _mercatorYToLat(double y) =>
    (2 * math.atan(math.exp(y)) - math.pi / 2) * 180 / math.pi;

/// 复刻 Leaflet `fitBounds`：按可用像素与包围盒跨度求最小 zoom，并夹到 [maxZoom]。
FitCamera fitBoundsCamera({
  required GeoBounds bounds,
  required double width,
  required double height,
  double padding = 28,
  double maxZoom = 18,
  double minZoom = 2,
}) {
  final double usableWidth = math.max(1, width - padding * 2);
  final double usableHeight = math.max(1, height - padding * 2);
  final double lngSpan = (bounds.east - bounds.west).abs();
  final double yNorth = _latToMercatorY(bounds.north);
  final double ySouth = _latToMercatorY(bounds.south);
  final double ySpan = (yNorth - ySouth).abs();
  if (lngSpan <= 0 && ySpan <= 0) {
    return FitCamera(
      lat: bounds.north,
      lng: bounds.west,
      zoom: maxZoom.clamp(minZoom, 18),
    );
  }

  const double tileSize = 256;
  double zoom = 18;
  if (lngSpan > 0) {
    zoom = math.min(
      zoom,
      math.log(usableWidth * 360 / (tileSize * lngSpan)) / math.ln2,
    );
  }
  if (ySpan > 0) {
    zoom = math.min(
      zoom,
      math.log(usableHeight * 2 * math.pi / (tileSize * ySpan)) / math.ln2,
    );
  }
  return FitCamera(
    lat: _mercatorYToLat((yNorth + ySouth) / 2),
    lng: (bounds.west + bounds.east) / 2,
    zoom: zoom.clamp(minZoom, maxZoom).toDouble(),
  );
}
