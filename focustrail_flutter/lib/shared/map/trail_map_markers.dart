// `trail_map.dart` 的覆盖层装配 part：点击处理、提示、marker 组装与飞行。
part of 'trail_map.dart';

extension _TrailMapMarkers on _TrailMapState {
  Future<void> _handleMapClick(
    math.Point<double> point,
    LatLng coordinates,
  ) async {
    final MapLibreMapController? controller = _controller;
    if (controller == null) return;
    try {
      final List<dynamic> routeFeatures = await controller
          .queryRenderedFeatures(point, TrailLayerIds.hitLayers, null);
      for (final dynamic feature in routeFeatures) {
        final String? routeId = _routeIdOf(feature);
        if (routeId != null) {
          widget.onSelectRoute?.call(routeId);
          return;
        }
      }
      final List<dynamic> milestoneFeatures = await controller
          .queryRenderedFeatures(point, <String>[
            TrailLayerIds.milestoneDots,
          ], null);
      if (milestoneFeatures.isNotEmpty) {
        final Map<Object?, Object?> properties = _propertiesOf(
          milestoneFeatures.first,
        );
        final Object? name = properties['name'];
        final Object? km = properties['km'];
        if (name is String) {
          final String label = km is num
              ? '$name (${km.toStringAsFixed(1)} km)'
              : name;
          _showHint(label);
          return;
        }
      }
      widget.onMapBackgroundTap?.call();
    } catch (error) {
      // i18n-ignore: 调试日志
      debugPrint('[trail-map] 点击查询失败: $error');
    }
  }

  Map<Object?, Object?> _propertiesOf(dynamic feature) {
    if (feature is Map) {
      final Object? properties = feature['properties'];
      if (properties is Map) return properties;
    }
    return <Object?, Object?>{};
  }

  String? _routeIdOf(dynamic feature) {
    final Object? routeId = _propertiesOf(feature)['routeId'];
    return routeId is String ? routeId : null;
  }

  void _showHint(String text) {
    _hintTimer?.cancel();
    updateState(() => _hint = text);
    _hintTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      updateState(() => _hint = null);
    });
  }

  Widget _buildMarker(
    _ProjectedMarker marker,
    TrailPalette palette,
    DesignTokens tokens,
    AppLocalizations l10n,
  ) {
    final TrailMarkerSpec spec = marker.spec;
    final Offset offset = marker.offset;
    switch (spec.kind) {
      case TrailMarkerKind.routePin:
        final VoidCallback? select = spec.routeId == null
            ? null
            : () => widget.onSelectRoute?.call(spec.routeId!);
        if (spec.loop) {
          final double s = spec.highlighted ? 26 : 22;
          return Positioned(
            left: offset.dx - s / 2,
            top: offset.dy - s / 2,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: select,
              child: _LoopMarker(size: s, palette: palette),
            ),
          );
        }
        if (spec.isEnd) {
          final double s = spec.highlighted ? 22 : 18;
          return Positioned(
            left: offset.dx - s / 2,
            top: offset.dy - s + 2,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: select,
              child: _FinishFlag(size: s, palette: palette),
            ),
          );
        }
        final double dot = spec.highlighted ? 18 : 14;
        return Positioned(
          left: offset.dx - dot / 2,
          top: offset.dy - dot / 2,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: select,
            child: _StartDot(
              size: dot,
              completed: spec.completed,
              palette: palette,
            ),
          ),
        );
      case TrailMarkerKind.routeLabel:
        return Positioned(
          left: offset.dx + 12,
          top: offset.dy,
          child: FractionalTranslation(
            translation: const Offset(0, -0.5),
            child: GestureDetector(
              onTap: () {
                if (spec.routeId != null) {
                  widget.onSelectRoute?.call(spec.routeId!);
                }
              },
              child: _LabelBadge(
                label: spec.label ?? '',
                palette: palette,
                highlighted: spec.highlighted,
              ),
            ),
          ),
        );
      case TrailMarkerKind.landmark:
        // 方案 A：专注页地标去彩色贴纸感，统一用墨色；探索页保留语义色。
        final Color accent = _isFocus
            ? palette.strokePrimary
            : (TrailPalette.landmarkAccents[spec.landmarkKind?.wire] ??
                  palette.strokePrimary);
        return Positioned(
          left: offset.dx,
          top: offset.dy,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -1),
            child: _LabelBadge(
              label: spec.label ?? '',
              meta: spec.meta,
              glyph: spec.glyph,
              glyphColor: accent,
              palette: palette,
            ),
          ),
        );
      case TrailMarkerKind.regionCapsule:
        return Positioned(
          left: offset.dx,
          top: offset.dy,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -0.5),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _flyToRegion(spec),
              child: _RegionCapsule(
                name: _regionCapsuleLabel(l10n, spec),
                count: spec.clusterCount ?? 0,
                palette: palette,
              ),
            ),
          ),
        );
      case TrailMarkerKind.cluster:
        return Positioned(
          left: offset.dx - 15,
          top: offset.dy - 15,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _controller?.animateCamera(
                CameraUpdate.newLatLngZoom(
                  LatLng(spec.point.lat, spec.point.lng),
                  (_zoom + 2).clamp(2.0, 18.0),
                ),
                duration: const Duration(milliseconds: 600),
              );
            },
            child: _ClusterMarker(label: spec.label ?? '', palette: palette),
          ),
        );
      case TrailMarkerKind.hiker:
        final double bearing = spec.bearing ?? 0;
        return Positioned(
          left: offset.dx - 14,
          top: offset.dy - 14,
          child: _HikerMarker(
            pulse: _pulse,
            palette: palette,
            bearing: bearing,
          ),
        );
      case TrailMarkerKind.teammate:
        return Positioned(
          left: offset.dx - 20,
          top: offset.dy - 20,
          child: _TeammateMarker(spec: spec, tokens: tokens),
        );
    }
  }

  void _flyToRegion(TrailMarkerSpec spec) {
    final MapLibreMapController? controller = _controller;
    final double? minLat = spec.boundsMinLat;
    final double? minLng = spec.boundsMinLng;
    final double? maxLat = spec.boundsMaxLat;
    final double? maxLng = spec.boundsMaxLng;
    if (controller == null || !_styleLoaded) return;
    if (minLat == null || minLng == null || maxLat == null || maxLng == null) {
      return;
    }
    final FitCamera fit = fitBoundsCamera(
      bounds: GeoBounds(
        south: minLat,
        west: minLng,
        north: maxLat,
        east: maxLng,
      ),
      width: _mapSize.width,
      height: _mapSize.height,
      padding: 32,
      maxZoom: 10,
    );
    final double z = fit.zoom < 6.0 ? 6.0 : fit.zoom;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(fit.lat, fit.lng), zoom: z),
      ),
      duration: const Duration(milliseconds: 800),
    );
  }

  Widget _buildToolbar(DesignTokens tokens) {
    final bool showGlobe =
        widget.mode == TrailMapMode.explore && widget.onResetGlobal != null;
    if (!widget.showZoomControls && !showGlobe) {
      return const SizedBox.shrink();
    }
    final double? top = widget.controlsInsets.top > 0
        ? widget.controlsInsets.top
        : null;
    final double? bottom = widget.controlsInsets.bottom > 0
        ? widget.controlsInsets.bottom
        : null;

    // 探索页：40px 圆钮（全球全览），无 ± 缩放与文字。
    if (widget.compactControls) {
      return Positioned(
        right: widget.controlsInsets.right,
        top: top,
        bottom: bottom,
        child: _ControlsShell(
          hidden: widget.controlsHidden,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              if (showGlobe)
                _CircleToolbarButton(
                  tokens: tokens,
                  icon: LucideIcons.globe,
                  label: AppLocalizations.of(context).mapGlobalOverview,
                  onTap: () {
                    widget.onResetGlobal?.call();
                    _animateGlobalOverview();
                  },
                ),
            ],
          ),
        ),
      );
    }

    return Positioned(
      right: widget.controlsInsets.right,
      top: top,
      bottom: bottom,
      child: _ControlsShell(
        hidden: widget.controlsHidden,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            if (widget.showZoomControls) ...<Widget>[
              _ZoomControls(
                tokens: tokens,
                onZoomIn: () =>
                    _controller?.animateCamera(CameraUpdate.zoomIn()),
                onZoomOut: () =>
                    _controller?.animateCamera(CameraUpdate.zoomOut()),
                showGlobe: widget.mode == TrailMapMode.explore,
                onGlobe: () {
                  widget.onResetGlobal?.call();
                  _animateGlobalOverview();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _animateGlobalOverview() {
    final MapLibreMapController? controller = _controller;
    if (controller == null) return;
    final FitCamera fit = fitBoundsCamera(
      bounds: _allRoutesBounds(),
      width: _mapSize.width,
      height: _mapSize.height,
      padding: 28,
      maxZoom: 4,
    );
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(fit.lat, fit.lng), zoom: fit.zoom),
      ),
      duration: const Duration(milliseconds: 750),
    );
  }
}
