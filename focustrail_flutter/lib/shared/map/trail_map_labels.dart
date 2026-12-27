// `trail_map.dart` 的投影/标签 part：墨卡托投影、标签定位与刷新。
part of 'trail_map.dart';

extension _TrailMapLabels on _TrailMapState {
  double _worldSizeForZoom(double zoom) =>
      512.0 * math.pow(2.0, zoom) * _projectionScale;
  void _calibrateProjection(
    CameraPosition camera,
    List<TrailMarkerSpec> specs,
    List<math.Point<num>> points,
    Size size,
  ) {
    if (camera.tilt.abs() >= 0.5 || camera.bearing.abs() >= 0.5) return;
    final double theoretical = 512.0 * math.pow(2.0, camera.zoom);
    if (theoretical <= 0) return;
    final double centerX = _mercatorX(camera.target.longitude);
    final double centerY = _mercatorY(camera.target.latitude);
    final List<double> ratios = <double>[];
    for (int i = 0; i < specs.length && i < points.length; i += 1) {
      final double px = points[i].x.toDouble() - size.width / 2;
      final double py = points[i].y.toDouble() - size.height / 2;
      final double mdx = _mercatorX(specs[i].point.lng) - centerX;
      final double mdy = _mercatorY(specs[i].point.lat) - centerY;
      if (mdx.abs() > 1e-6 && px.abs() > 40) {
        ratios.add((px / mdx) / theoretical);
      }
      if (mdy.abs() > 1e-6 && py.abs() > 40) {
        ratios.add((py / mdy) / theoretical);
      }
    }
    if (ratios.length < 2) return;
    ratios.sort();
    _projectionScale = ratios[ratios.length ~/ 2];
  }

  void _applyProjected(List<_ProjectedMarker> markers) {
    _projectedNotifier.value = markers;
  }

  Future<void> _refreshLabels() async {
    final MapLibreMapController? controller = _controller;
    if (controller == null || !_styleLoaded) return;
    final List<TrailMarkerSpec> specs = <TrailMarkerSpec>[];
    switch (widget.mode) {
      case TrailMapMode.explore:
        final bool pinMode =
            widget.pinMinZoom != null && _zoom >= widget.pinMinZoom!;
        // 地图优先：低缩放只保留聚合点，≥8 才出现地标与路线标签。
        if (_zoom >= 8) {
          final Set<String> visible = visibleRouteIds(
            routes: widget.routes,
            bounds: _bounds,
          ).toSet();
          specs.addAll(
            buildLandmarkMarkers(
              widget.landmarks
                  .where(
                    (TrailLandmark lm) =>
                        visible.contains(lm.routeId) &&
                        _bounds.containsLatLng(lm.lat, lm.lng),
                  )
                  .toList(growable: false),
            ),
          );
          // Pin 卡自带短名，不再叠加路线标签徽标（避免同屏双名）。
          if (!pinMode) {
            specs.addAll(
              buildRouteLabelMarkers(
                routes: widget.routes,
                shortLabels: widget.shortPlaceLabels,
                selectedRouteId: widget.selectedRouteId,
              ),
            );
          }
        }
        if (pinMode) {
          // Pin 卡出现后隐藏端点圆点/终点旗，避免与卡片重叠。
          specs.addAll(
            buildRoutePinMarkers(
              routes: widget.routes,
              pinLabels: widget.pinLabels,
              selectedRouteId: widget.selectedRouteId,
            ),
          );
        } else if (_zoom < 5) {
          specs.addAll(buildRegionCapsuleMarkers(routes: widget.routes));
        } else {
          specs.addAll(
            buildRouteEndpointMarkers(
              routes: widget.routes,
              completedRouteIds: widget.completedRouteIds,
              selectedRouteId: widget.selectedRouteId,
              includeEnd: _zoom >= 8,
            ),
          );
        }
        if (widget.roamPlaces.isNotEmpty) {
          specs.addAll(
            buildRoamPlaceMarkers(
              places: widget.roamPlaces,
              labels: widget.roamPlaceLabels,
              selectedRoamPlaceId: widget.selectedRoamPlaceId,
              clustered: _zoom < kRoamPlaceNameMinZoom,
            ),
          );
        }
      case TrailMapMode.footprint:
        specs.addAll(
          buildRouteStartMarkers(
            routes: widget.routes,
            completedRouteIds: widget.completedRouteIds,
          ),
        );
        specs.addAll(
          buildRouteLabelMarkers(
            routes: widget.routes,
            shortLabels: widget.shortPlaceLabels,
            completedRouteIds: widget.completedRouteIds,
            completedOnly: true,
          ),
        );
      case TrailMapMode.preview:
      case TrailMapMode.focus:
      case TrailMapMode.replay:
        final Route? route = widget.route;
        final CumulativeTrack? track = _track;
        if (route != null && track != null) {
          specs.addAll(
            buildLandmarkMarkers(
              widget.landmarks
                  .where((TrailLandmark lm) => lm.routeId == route.id)
                  .toList(growable: false),
            ),
          );
          if (widget.teammates.isNotEmpty) {
            specs.addAll(
              buildTeammateMarkers(teammates: widget.teammates, track: track),
            );
          } else {
            // 化身朝向取后方 80m / 前方 380m 连线的稳定方位角（拐点不突跳）。
            final double bearing = computeForwardBearing(
              track,
              widget.walkedMeters,
            );
            specs.add(
              buildHikerMarker(
                getPositionAtMeters(track, widget.walkedMeters),
                bearing: bearing,
              ),
            );
          }
        }
    }

    final List<TrailMarkerSpec> inView = specs
        .where(
          (TrailMarkerSpec spec) =>
              spec.kind == TrailMarkerKind.hiker ||
              spec.kind == TrailMarkerKind.regionCapsule ||
              _bounds.contains(spec.point),
        )
        .toList(growable: false);

    final int generation = ++_labelGeneration;
    try {
      final List<math.Point<num>> screenPoints = await controller
          .toScreenLocationBatch(
            inView.map(
              (TrailMarkerSpec spec) => LatLng(spec.point.lat, spec.point.lng),
            ),
          );
      if (!mounted ||
          generation != _labelGeneration ||
          _controller != controller) {
        return;
      }
      _lastInViewSpecs = inView;
      final CameraPosition? camera = controller.cameraPosition;
      if (camera != null) {
        _calibrateProjection(camera, inView, screenPoints, _mapSize);
      }
      final List<_ProjectedMarker> projected = <_ProjectedMarker>[];
      for (int i = 0; i < inView.length && i < screenPoints.length; i += 1) {
        final math.Point<num> point = screenPoints[i];
        final double dx = point.x.toDouble();
        final double dy = point.y.toDouble();
        if (dx < -80 ||
            dy < -80 ||
            dx > _mapSize.width + 80 ||
            dy > _mapSize.height + 80) {
          continue;
        }
        projected.add(
          _ProjectedMarker(spec: inView[i], offset: Offset(dx, dy)),
        );
      }
      _applyProjected(
        _dedupeProjected(_clusterPinMarkers(_clusterRoamMarkers(projected))),
      );
      widget.onSelectedRouteAnchor?.call(_selectedRouteAnchor(projected));
    } catch (error) {
      // i18n-ignore: 调试日志
      debugPrint('[trail-map] 标签投影失败: $error');
    }
  }

  /// 文本标签碰撞剔除：保留 zIndex 高者（选中 > 地标 > 普通标签）。
  List<_ProjectedMarker> _dedupeProjected(List<_ProjectedMarker> markers) {
    final List<_ProjectedMarker> sorted = List<_ProjectedMarker>.of(markers)
      ..sort(
        (_ProjectedMarker a, _ProjectedMarker b) =>
            b.spec.zIndex.compareTo(a.spec.zIndex),
      );
    final List<Rect> textRects = <Rect>[];
    final List<_ProjectedMarker> kept = <_ProjectedMarker>[];
    for (final _ProjectedMarker marker in sorted) {
      final TrailMarkerSpec spec = marker.spec;
      final bool isText =
          spec.kind == TrailMarkerKind.routeLabel ||
          spec.kind == TrailMarkerKind.landmark;
      if (!isText) {
        kept.add(marker);
        continue;
      }
      final double width = ((spec.label?.length ?? 2) * 11.0 + 26)
          .clamp(42.0, 190.0)
          .toDouble();
      final Rect rect = spec.kind == TrailMarkerKind.routeLabel
          ? Rect.fromLTWH(
              marker.offset.dx + 12,
              marker.offset.dy - 14,
              width,
              28,
            )
          : Rect.fromLTWH(
              marker.offset.dx - width / 2,
              marker.offset.dy - 28,
              width,
              28,
            );
      if (textRects.any((Rect other) => rect.inflate(4).overlaps(other))) {
        continue;
      }
      textRects.add(rect);
      kept.add(marker);
    }
    return kept;
  }

  Offset? _selectedRouteAnchor(List<_ProjectedMarker> markers) {
    final String? selectedId = widget.selectedRouteId;
    if (selectedId == null) return null;
    for (final _ProjectedMarker marker in markers) {
      if (marker.spec.kind == TrailMarkerKind.routePin &&
          marker.spec.routeId == selectedId) {
        return marker.offset;
      }
      if (marker.spec.kind == TrailMarkerKind.pinCard &&
          marker.spec.routeId == selectedId) {
        return marker.offset;
      }
    }
    return null;
  }

  /// 漫游地点远缩放聚合：屏幕距离 ≤ 120px 的地点合并为一个“漫游地点”胶囊。
  List<_ProjectedMarker> _clusterRoamMarkers(List<_ProjectedMarker> markers) {
    final List<_ProjectedMarker> clusters = markers
        .where(
          (_ProjectedMarker m) => m.spec.kind == TrailMarkerKind.roamCluster,
        )
        .toList(growable: false);
    if (clusters.length < 2) return markers;
    final List<List<_ProjectedMarker>> groups = <List<_ProjectedMarker>>[];
    for (final _ProjectedMarker marker in clusters) {
      List<_ProjectedMarker>? target;
      for (final List<_ProjectedMarker> group in groups) {
        if (group.any(
          (_ProjectedMarker other) =>
              (other.offset - marker.offset).distance <= 120,
        )) {
          target = group;
          break;
        }
      }
      if (target != null) {
        target.add(marker);
      } else {
        groups.add(<_ProjectedMarker>[marker]);
      }
    }
    if (groups.length == clusters.length) return markers;
    final List<_ProjectedMarker> result = markers
        .where(
          (_ProjectedMarker m) => m.spec.kind != TrailMarkerKind.roamCluster,
        )
        .toList();
    for (final List<_ProjectedMarker> group in groups) {
      if (group.length == 1) {
        result.add(group.first);
        continue;
      }
      double sumX = 0;
      double sumY = 0;
      double minLat = 90;
      double maxLat = -90;
      double minLng = 180;
      double maxLng = -180;
      bool highlighted = false;
      for (final _ProjectedMarker marker in group) {
        sumX += marker.offset.dx;
        sumY += marker.offset.dy;
        highlighted = highlighted || marker.spec.highlighted;
        final TrailMarkerSpec spec = marker.spec;
        minLat = math.min(minLat, spec.boundsMinLat ?? spec.point.lat);
        maxLat = math.max(maxLat, spec.boundsMaxLat ?? spec.point.lat);
        minLng = math.min(minLng, spec.boundsMinLng ?? spec.point.lng);
        maxLng = math.max(maxLng, spec.boundsMaxLng ?? spec.point.lng);
      }
      final _ProjectedMarker lead = group.first;
      result.add(
        _ProjectedMarker(
          spec: TrailMarkerSpec(
            id: 'roam-cluster-${lead.spec.roamPlaceId ?? lead.spec.id}',
            point: lead.spec.point,
            kind: TrailMarkerKind.roamCluster,
            zIndex: highlighted ? 520 : 350,
            label: lead.spec.label,
            highlighted: highlighted,
            roamPlaceId: lead.spec.roamPlaceId,
            clusterCount: group.length,
            boundsMinLat: minLat,
            boundsMinLng: minLng,
            boundsMaxLat: maxLat,
            boundsMaxLng: maxLng,
          ),
          offset: Offset(sumX / group.length, sumY / group.length),
        ),
      );
    }
    return result;
  }

  /// Pin 卡屏幕空间聚类：簇卡显示叠卡 + `N 条`，替代端点圆点。
  ///
  /// 只有发生聚合时才替换原 marker（未聚合时保留原生投影结果，减少重建）。
  List<_ProjectedMarker> _clusterPinMarkers(List<_ProjectedMarker> markers) {
    final List<_ProjectedMarker> pins = markers
        .where((_ProjectedMarker m) => m.spec.kind == TrailMarkerKind.pinCard)
        .toList(growable: false);
    if (pins.length < 2) return markers;
    final List<MapPinItem> items = <MapPinItem>[
      for (final _ProjectedMarker pin in pins)
        MapPinItem(
          routeId: pin.spec.routeId ?? pin.spec.id,
          position: pin.offset,
          selected: pin.spec.highlighted,
        ),
    ];
    final List<MapPinCluster> clusters = clusterMapPins(
      items,
      viewport: _mapSize,
      maxVisible: kMapPin2DMaxVisible,
    );
    if (clusters.length == pins.length) return markers;
    final List<_ProjectedMarker> result = markers
        .where((_ProjectedMarker m) => m.spec.kind != TrailMarkerKind.pinCard)
        .toList();
    for (final MapPinCluster cluster in clusters) {
      final _ProjectedMarker lead = pins.firstWhere(
        (_ProjectedMarker m) => m.spec.routeId == cluster.leadId,
        orElse: () => pins.first,
      );
      if (cluster.count == 1) {
        result.add(lead);
        continue;
      }
      result.add(
        _ProjectedMarker(
          spec: TrailMarkerSpec(
            id: 'pin-cluster-${cluster.leadId}',
            point: lead.spec.point,
            kind: TrailMarkerKind.pinCard,
            zIndex: cluster.hasSelected ? 950 : 320,
            label: lead.spec.label,
            highlighted: cluster.hasSelected,
            routeId: lead.spec.routeId,
            imageAsset: lead.spec.imageAsset,
            distanceKm: lead.spec.distanceKm,
            clusterCount: cluster.count,
          ),
          offset: cluster.position,
        ),
      );
    }
    return result;
  }
}

double _mercatorX(double lng) => (lng + 180.0) / 360.0;
double _mercatorY(double lat) {
  final double clamped = lat.clamp(-85.05112878, 85.05112878).toDouble();
  final double s = math.sin(clamped * math.pi / 180.0);
  return 0.5 - math.log((1.0 + s) / (1.0 - s)) / (4.0 * math.pi);
}

/// 用原生返回的真实屏幕坐标反推缩放系数，吸收 tileSize / 像素密度差异。
/// 经度、纬度两个方向都参与，挑偏离屏幕中心足够远的点以保信噪比。
