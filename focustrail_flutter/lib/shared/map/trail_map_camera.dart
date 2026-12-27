// `trail_map.dart` 的相机 part：flyTo/follow/聚焦相机与可见路线调度。
part of 'trail_map.dart';

extension _TrailMapCamera on _TrailMapState {
  /// 专注页相机位姿。
  ///
  /// - 徒步（默认）：顶视，center 锁当前位置，tilt/bearing 恒为 0；
  /// - 漫游（`roamMode`）：追尾相机，`target = 角色位置`、`bearing = 前进方向`、
  ///   `tilt 50`；转弯时用最短角插值平滑旋转（`easeCamera` 260ms）。
  CameraPosition _focusCameraPosition(CumulativeTrack track) {
    if (_isRoam) {
      final double targetBearing = computeForwardBearing(
        track,
        widget.walkedMeters,
      );
      final double bearing = resolveRoamBearing(_roamBearing, targetBearing);
      _roamBearing = bearing;
      return FocusCamera.roamPositionFor(
        track: track,
        walkedMeters: widget.walkedMeters,
        zoom: _debugZoomOverride ?? _focusZoom,
        tiltOverride: _debugTiltOverride,
        bearingOverride: bearing,
      );
    }
    final TrackPosition position = getPositionAtMeters(
      track,
      widget.walkedMeters,
    );
    return CameraPosition(
      target: LatLng(position.lat, position.lng),
      zoom: _debugZoomOverride ?? _focusZoom,
      tilt: _debugTiltOverride ?? 0,
      bearing: 0,
    );
  }

  void _applyCameraRequests() {
    final MapLibreMapController? controller = _controller;
    if (controller == null || !_styleLoaded) return;
    final MapFocusTarget? target = widget.focusTarget;
    if (target != null && target.nonce != _appliedFocusTargetNonce) {
      _appliedFocusTargetNonce = target.nonce;
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(target.lat, target.lng), target.zoom),
        duration: const Duration(milliseconds: 750),
      );
    }
    final MapFocusBounds? bounds = widget.focusBounds;
    if (bounds != null && bounds.nonce != _appliedFocusBoundsNonce) {
      _appliedFocusBoundsNonce = bounds.nonce;
      final FitCamera fit = fitBoundsCamera(
        bounds: bounds.bounds,
        width: _mapSize.width,
        height: _mapSize.height,
        padding: 28,
        maxZoom: bounds.maxZoom,
      );
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: LatLng(fit.lat, fit.lng), zoom: fit.zoom),
        ),
        duration: const Duration(milliseconds: 750),
      );
    }
  }

  void _scheduleFollow() {
    if (!_isFocus || !widget.active) return;
    _followTimer?.cancel();
    _followTimer = Timer(const Duration(milliseconds: 60), () {
      if (!mounted) return;
      unawaited(_applyFocusCamera(jump: false));
    });
  }

  /// 专注相机跟随：`easeCamera(interpolation: linear)` 保证 60× 不抖动。
  ///
  /// B4 顶视跟随（方案 A / §3.6）：`tilt=0`、`bearing=0`（正北朝上），
  /// center 严格锁当前位置。方向由化身箭头承载，地图本身不旋转——
  /// 既规避 pitch>0 的地面点投影偏移（化身跑出屏幕），又让覆盖层标记走
  /// 同步 mercator 投影（flatView），静止/跟随时都不闪烁。
  ///
  /// - [jump] 为 true 时（样式加载完成）立即定位，不做补间；
  /// - 暂停或 `cameraFollowPaused` 时冻结相机，仅保留轨迹更新。
  Future<void> _applyFocusCamera({required bool jump}) async {
    final MapLibreMapController? controller = _controller;
    final CumulativeTrack? track = _track;
    if (controller == null || track == null || !_styleLoaded) return;
    if (!jump && widget.cameraFollowPaused) return;
    if (_followInFlight && !jump) {
      _followPending = true;
      return;
    }

    final CameraPosition camera = _focusCameraPosition(track);
    _followInFlight = true;
    try {
      if (jump) {
        await controller.moveCamera(CameraUpdate.newCameraPosition(camera));
      } else {
        await controller.easeCamera(
          CameraUpdate.newCameraPosition(camera),
          duration: FocusCamera.followDuration,
          interpolation: CameraAnimationInterpolation.linear,
        );
      }
    } catch (error) {
      // i18n-ignore: 调试日志
      debugPrint('[trail-map] 专注相机跟随失败: $error');
    } finally {
      _followInFlight = false;
      if (_followPending) {
        _followPending = false;
        unawaited(_applyFocusCamera(jump: false));
      }
    }
  }

  Future<void> _handleCameraIdle() async {
    final MapLibreMapController? controller = _controller;
    if (controller == null) return;
    try {
      final LatLngBounds region = await controller.getVisibleRegion();
      _bounds = MapViewBounds(
        south: region.southwest.latitude,
        west: region.southwest.longitude,
        north: region.northeast.latitude,
        east: region.northeast.longitude,
      );
      final CameraPosition? camera = controller.cameraPosition;
      if (camera != null) {
        _zoom = camera.zoom;
        MapSession.instance.rememberCamera(_ownerId, camera);
        _emitCamera(camera);
      }
    } catch (error) {
      // i18n-ignore: 调试日志
      debugPrint('[trail-map] 读取视野失败: $error');
    }
    if (widget.mode == TrailMapMode.explore) {
      _scheduleVisibleRoutes();
    }
    await _refreshLabels();
  }

  void _emitCamera(CameraPosition position) {
    widget.onCameraChanged?.call(
      MapCameraSnapshot(
        zoom: position.zoom,
        lat: position.target.latitude,
        lng: position.target.longitude,
      ),
    );
  }

  void _scheduleVisibleRoutes() {
    _visibleTimer?.cancel();
    _visibleTimer = Timer(const Duration(milliseconds: 160), () {
      if (!mounted) return;
      final List<String> ids = visibleRouteIds(
        routes: widget.routes,
        bounds: _bounds,
      );
      widget.onVisibleRoutesChange?.call(ids);
    });
  }

  void _scheduleLabelRefresh() {
    _labelTimer?.cancel();
    _labelTimer = Timer(
      const Duration(milliseconds: 90),
      () => unawaited(_refreshLabels()),
    );
  }

  /// 相机移动回调：平视（无俯仰/旋转）时用本地 mercator 同步投影，
  /// 让覆盖层标记逐帧跟手；带俯仰/旋转（如专注页 3D）时回退到异步精确投影。
  void _handleCameraMove(CameraPosition position) {
    if (_controller == null || !_styleLoaded) return;
    _emitCamera(position);
    final bool flatView =
        position.tilt.abs() < 0.5 && position.bearing.abs() < 0.5;
    if (!flatView || _lastInViewSpecs.isEmpty) {
      _scheduleLabelRefresh();
      return;
    }
    final List<_ProjectedMarker>? projected = _projectSpecsSync(position);
    if (projected == null) {
      _scheduleLabelRefresh();
      return;
    }
    _applyProjected(_dedupeProjected(projected));
  }

  /// 纯 Dart web-mercator 同步投影，把当前标记投到屏幕坐标（无平台往返）。
  List<_ProjectedMarker>? _projectSpecsSync(CameraPosition camera) {
    final Size size = _mapSize;
    if (size.width <= 0 || size.height <= 0) return null;
    final double worldSize = _worldSizeForZoom(camera.zoom);
    if (worldSize <= 0) return null;
    final double centerX = _mercatorX(camera.target.longitude);
    final double centerY = _mercatorY(camera.target.latitude);
    final List<_ProjectedMarker> result = <_ProjectedMarker>[];
    for (final TrailMarkerSpec spec in _lastInViewSpecs) {
      final double dx =
          (_mercatorX(spec.point.lng) - centerX) * worldSize + size.width / 2;
      final double dy =
          (_mercatorY(spec.point.lat) - centerY) * worldSize + size.height / 2;
      if (dx < -80 ||
          dy < -80 ||
          dx > size.width + 80 ||
          dy > size.height + 80) {
        continue;
      }
      result.add(_ProjectedMarker(spec: spec, offset: Offset(dx, dy)));
    }
    return result;
  }
}
