import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/track_geometry.dart';
import 'package:focustrail_flutter/domain/support/date_key.dart';
import 'package:focustrail_flutter/domain/support/format.dart';

import '../helpers/catalog_fixture.dart';

void main() {
  final Route route = loadCatalogFromDisk().requireRoute('wugongshan-classic');

  group('geo 直译 utils/geo.ts', () {
    test('haversine 1 度纬度约 111.19km', () {
      final double distance = haversineMeters(
        const LatLngPoint(lat: 27, lng: 114, ele: 0),
        const LatLngPoint(lat: 28, lng: 114, ele: 0),
      );
      expect(distance, closeTo(111194.9266, 0.5));
    });

    test('buildCumulativeTrack 缩放到官方里程', () {
      final CumulativeTrack track = buildCumulativeTrack(
        route.coordinates,
        route.distanceKm,
      );
      expect(track.points, hasLength(route.coordinates.length));
      expect(track.cumMeters.last, closeTo(route.totalMeters, 1e-6));
      expect(track.cumMeters.first, 0);
    });

    test('getPositionAtMeters 起终点与插值海拔取整', () {
      final CumulativeTrack track = buildCumulativeTrack(
        route.coordinates,
        route.distanceKm,
      );
      final TrackPosition start = getPositionAtMeters(track, 0);
      expect(start.lat, route.coordinates.first.lat);
      expect(start.ele, route.coordinates.first.ele);
      expect(start.segmentIndex, 0);

      final TrackPosition end = getPositionAtMeters(
        track,
        route.totalMeters + 100,
      );
      expect(end.lat, route.coordinates.last.lat);
      expect(end.ele, route.coordinates.last.ele);

      final TrackPosition mid = getPositionAtMeters(
        track,
        route.totalMeters / 2,
      );
      expect(mid.ele, mid.ele.roundToDouble());
      expect(mid.segmentIndex, greaterThan(0));
    });

    test('splitTrackAtMeters 三种边界', () {
      final CumulativeTrack track = buildCumulativeTrack(
        route.coordinates,
        route.distanceKm,
      );
      final SplitTrack zero = splitTrackAtMeters(track, 0);
      expect(zero.walked, isEmpty);
      expect(zero.remaining, hasLength(route.coordinates.length));

      final SplitTrack full = splitTrackAtMeters(track, route.totalMeters);
      expect(full.walked, hasLength(route.coordinates.length));
      expect(full.remaining, isEmpty);

      final SplitTrack half = splitTrackAtMeters(track, route.totalMeters / 2);
      expect(half.walked, isNotEmpty);
      expect(half.remaining, isNotEmpty);
      expect(half.walked.last, half.remaining.first);
    });
  });

  group('etc 格式化', () {
    test('formatDistance', () {
      expect(formatDistance(999), '999 m');
      expect(formatDistance(1000), '1.00 km');
      expect(formatDistance(24600), '24.60 km');
    });

    test('formatDurationCompact', () {
      expect(formatDurationCompact(59), '0 min');
      expect(formatDurationCompact(3600), '1h 0m');
      expect(formatDurationCompact(3660), '1h 1m');
    });

    test('formatTimerMmSs', () {
      expect(formatTimerMmSs(0), '00:00');
      expect(formatTimerMmSs(65), '01:05');
      expect(formatTimerMmSs(3665), '01:01:05');
      expect(formatTimerMmSs(-5), '00:00');
    });

    test('dateKey / yesterdayKey 本地日期', () {
      final DateTime now = DateTime(2026, 1, 1, 0, 30);
      expect(todayKey(now: now), '2026-01-01');
      expect(yesterdayKey(now: now), '2025-12-31');
      expect(dateKeyDaysAgo(13, now: now), '2025-12-19');
    });
  });
}
