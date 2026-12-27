// `trail_map.dart` 的离线示意 part：无平台视图时的自绘回退。
part of 'trail_map.dart';

extension _TrailMapOffline on _TrailMapState {
  Widget _buildOfflineFallback(
    TrailPalette palette,
    DesignTokens tokens,
    AppLocalizations l10n,
  ) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = Size(
          math.max(1, constraints.maxWidth),
          math.max(1, constraints.maxHeight),
        );
        final MapViewBounds? bounds = _offlineBounds();
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(
                painter: _OfflineTrailMapPainter(
                  mode: widget.mode,
                  routes: widget.routes,
                  route: widget.route,
                  walkedMeters: widget.walkedMeters,
                  completedRouteIds: widget.completedRouteIds,
                  selectedRouteId: widget.selectedRouteId,
                  teammates: widget.teammates,
                  roamMode: widget.roamMode,
                  palette: palette,
                  // 离线示意背景 = 底图陆地色（Storybook 羊皮纸），
                  // 深色主题下也不会出现深底 + 暖色轨迹的可读性反转。
                  background: palette.basemap,
                  grid: palette.labelBorder,
                  bounds: bounds,
                ),
              ),
            ),
            if (bounds != null)
              for (final RoamPlace place in widget.roamPlaces)
                _offlineRoamMarker(place, bounds, size),
            Positioned(
              left: 10,
              bottom: 10,
              child: _Chip(label: l10n.mapOfflineIllustration, tokens: tokens),
            ),
            _buildToolbar(tokens),
          ],
        );
      },
    );
  }

  MapViewBounds? _offlineBounds() {
    final bool multiRoute =
        widget.mode == TrailMapMode.explore ||
        widget.mode == TrailMapMode.footprint;
    final List<LatLngPoint> points = <LatLngPoint>[
      if (multiRoute)
        for (final Route item in widget.routes) ...item.coordinates
      else
        ...?widget.route?.coordinates,
      for (final RoamPlace place in widget.roamPlaces)
        LatLngPoint(lat: place.centerLat, lng: place.centerLng, ele: 0),
    ];
    if (points.isEmpty) return null;
    return MapViewBounds.fromPoints(points).inflate(0.08);
  }

  Widget _offlineRoamMarker(RoamPlace place, MapViewBounds bounds, Size size) {
    const double padding = 18;
    final double usableWidth = math.max(1, size.width - padding * 2);
    final double usableHeight = math.max(1, size.height - padding * 2);
    final double spanLat = math.max(0.0001, bounds.latSpan);
    final double spanLng = math.max(0.0001, bounds.lngSpan);
    final double x =
        padding + (place.centerLng - bounds.west) / spanLng * usableWidth;
    final double y =
        padding + (bounds.north - place.centerLat) / spanLat * usableHeight;
    final bool selected = widget.selectedRoamPlaceId == place.id;
    final String label = widget.roamPlaceLabels[place.id] ?? place.name;
    return Positioned(
      left: x - 9,
      top: y - 9,
      child: GestureDetector(
        key: Key('roam-marker-${place.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: widget.onSelectRoamPlace == null
            ? null
            : () => widget.onSelectRoamPlace!(place.id),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _RoamGlowDot(highlighted: selected),
            const SizedBox(width: 6),
            _RoamLabel(label: label, highlighted: selected),
          ],
        ),
      ),
    );
  }
}

/// 无平台视图时的离线示意（测试 / 桌面 / 样式加载失败）。
class _OfflineTrailMapPainter extends CustomPainter {
  const _OfflineTrailMapPainter({
    required this.mode,
    required this.routes,
    required this.route,
    required this.walkedMeters,
    required this.completedRouteIds,
    required this.selectedRouteId,
    required this.palette,
    required this.background,
    required this.grid,
    this.teammates = const <TrailTeammate>[],
    this.bounds,
    this.roamMode = false,
  });

  final TrailMapMode mode;
  final List<Route> routes;
  final Route? route;
  final double walkedMeters;
  final Set<String> completedRouteIds;
  final String? selectedRouteId;
  final bool roamMode;
  final TrailPalette palette;
  final Color background;
  final Color grid;
  final List<TrailTeammate> teammates;
  final MapViewBounds? bounds;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final Paint gridPaint = Paint()
      ..color = grid.withValues(alpha: 0.5)
      ..strokeWidth = 0.6;
    for (double x = 0; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final bool multiRoute =
        mode == TrailMapMode.explore || mode == TrailMapMode.footprint;
    final MapViewBounds? bounds = this.bounds;
    if (bounds == null) return;

    final double spanLat = math.max(0.0001, bounds.latSpan);
    final double spanLng = math.max(0.0001, bounds.lngSpan);
    const double padding = 18;
    final double usableWidth = math.max(1, size.width - padding * 2);
    final double usableHeight = math.max(1, size.height - padding * 2);
    Offset project(LatLngPoint point) => Offset(
      padding + (point.lng - bounds.west) / spanLng * usableWidth,
      padding + (bounds.north - point.lat) / spanLat * usableHeight,
    );

    final Paint casingPaint = Paint()
      ..color = palette.routeCasing
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 5;
    final Paint mutedPaint = Paint()
      ..color = palette.strokeMuted
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.2;
    final Paint primaryPaint = Paint()
      ..color = palette.strokePrimary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3;

    if (multiRoute) {
      for (final Route item in routes) {
        if (item.coordinates.length < 2) continue;
        final bool completed = completedRouteIds.contains(item.id);
        final bool selected = selectedRouteId == item.id;
        final Path path = _pathOf(item.coordinates.map(project));
        canvas.drawPath(path, casingPaint);
        canvas.drawPath(
          path,
          selected || completed
              ? (Paint()
                  ..color = palette.strokePrimary
                  ..style = PaintingStyle.stroke
                  ..strokeCap = StrokeCap.round
                  ..strokeWidth = selected ? 3.4 : 2.8)
              : mutedPaint,
        );
        _drawStartPin(
          canvas,
          project(item.coordinates.first),
          completed: completed,
          selected: selected,
        );
      }
      return;
    }

    final Route? single = route;
    if (single == null || single.coordinates.length < 2) return;
    final CumulativeTrack track = buildCumulativeTrack(
      single.coordinates,
      single.distanceKm,
    );
    final SplitTrack split = splitTrackAtMeters(track, walkedMeters);

    if (roamMode) {
      // 漫游：只画已走轨迹（不画底图路线 / 剩余虚线 / 里程碑）。
      if (split.walked.length >= 2) {
        final Path walkedPath = _pathOf(
          split.walked.map(
            (List<double> pair) =>
                project(LatLngPoint(lat: pair[0], lng: pair[1], ele: 0)),
          ),
        );
        canvas.drawPath(walkedPath, casingPaint);
        canvas.drawPath(walkedPath, primaryPaint);
      }
      final TrackPosition hiker = getPositionAtMeters(track, walkedMeters);
      _drawHiker(
        canvas,
        project(LatLngPoint(lat: hiker.lat, lng: hiker.lng, ele: 0)),
      );
      return;
    }

    canvas.drawPath(_pathOf(single.coordinates.map(project)), casingPaint);
    if (split.remaining.length >= 2) {
      _drawDashedPath(
        canvas,
        _pathOf(
          split.remaining.map(
            (List<double> pair) =>
                project(LatLngPoint(lat: pair[0], lng: pair[1], ele: 0)),
          ),
        ),
        mutedPaint,
      );
    }
    if (split.walked.length >= 2) {
      canvas.drawPath(
        _pathOf(
          split.walked.map(
            (List<double> pair) =>
                project(LatLngPoint(lat: pair[0], lng: pair[1], ele: 0)),
          ),
        ),
        primaryPaint,
      );
    }
    for (final Milestone milestone in single.milestones) {
      final TrackPosition position = getPositionAtMeters(
        track,
        milestone.km * 1000,
      );
      final bool reached = walkedMeters >= milestone.km * 1000 - 1;
      final Offset offset = project(
        LatLngPoint(lat: position.lat, lng: position.lng, ele: position.ele),
      );
      canvas.drawCircle(
        offset,
        4.2,
        Paint()..color = reached ? palette.strokePrimary : palette.surface,
      );
      canvas.drawCircle(
        offset,
        4.2,
        Paint()
          ..color = palette.strokePrimary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
    final TrackPosition hiker = getPositionAtMeters(track, walkedMeters);
    if (teammates.isEmpty) {
      _drawHiker(
        canvas,
        project(LatLngPoint(lat: hiker.lat, lng: hiker.lng, ele: 0)),
      );
    } else {
      for (final TrailTeammate mate in teammates) {
        final TrackPosition pos = getPositionAtMeters(
          track,
          mate.runWalkedMeters,
        );
        _drawTeammate(
          canvas,
          project(LatLngPoint(lat: pos.lat, lng: pos.lng, ele: 0)),
          mate,
        );
      }
    }
  }

  void _drawTeammate(Canvas canvas, Offset offset, TrailTeammate mate) {
    final bool self = mate.isSelf;
    final bool resting = mate.status == TeammateStatus.resting;
    final bool offline = mate.status == TeammateStatus.offline;
    final double radius = self ? 6.5 : 5.5;
    final double opacity = offline ? 0.4 : (resting ? 0.6 : 1.0);
    final Color fill = self
        ? palette.strokePrimary
        : (offline ? palette.strokeMuted : palette.surface);
    canvas.drawCircle(
      offset,
      radius,
      Paint()..color = fill.withValues(alpha: opacity),
    );
    canvas.drawCircle(
      offset,
      radius,
      Paint()
        ..color = palette.strokePrimary.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    if (resting) {
      canvas.drawCircle(
        offset,
        radius + 2.4,
        Paint()
          ..color = palette.strokeMuted.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
  }

  Path _pathOf(Iterable<Offset> offsets) {
    final Path path = Path();
    bool first = true;
    for (final Offset offset in offsets) {
      if (first) {
        path.moveTo(offset.dx, offset.dy);
        first = false;
      } else {
        path.lineTo(offset.dx, offset.dy);
      }
    }
    return path;
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    final Paint dashed = Paint()
      ..color = paint.color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.6;
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = math.min(distance + 8, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), dashed);
        distance = end + 6;
      }
    }
  }

  void _drawStartPin(
    Canvas canvas,
    Offset offset, {
    required bool completed,
    required bool selected,
  }) {
    final double radius = selected ? 8 : 6.5;
    final bool filled = completed || selected;
    canvas.drawCircle(
      offset,
      radius,
      Paint()..color = filled ? palette.strokePrimary : palette.surface,
    );
    canvas.drawCircle(
      offset,
      radius,
      Paint()
        ..color = palette.strokePrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }

  void _drawHiker(Canvas canvas, Offset offset) {
    canvas.drawCircle(
      offset,
      7,
      Paint()
        ..color = palette.strokePrimary.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawCircle(offset, 4, Paint()..color = palette.strokePrimary);
  }

  @override
  bool shouldRepaint(_OfflineTrailMapPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.roamMode != roamMode ||
      oldDelegate.routes != routes ||
      oldDelegate.route != route ||
      oldDelegate.walkedMeters != walkedMeters ||
      oldDelegate.selectedRouteId != selectedRouteId ||
      oldDelegate.completedRouteIds != completedRouteIds ||
      oldDelegate.teammates != teammates ||
      oldDelegate.background != background ||
      oldDelegate.bounds?.south != bounds?.south ||
      oldDelegate.bounds?.west != bounds?.west ||
      oldDelegate.bounds?.north != bounds?.north ||
      oldDelegate.bounds?.east != bounds?.east;
}
