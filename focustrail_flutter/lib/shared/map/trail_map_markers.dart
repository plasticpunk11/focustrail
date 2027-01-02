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
      case TrailMarkerKind.pinCard:
        final int count = spec.clusterCount ?? 1;
        final String name = spec.label ?? '';
        // 卡片宽度随字号放宽（B9）：贴边时按实际最大半宽推进锚点。
        final double halfWidth =
            MapPinCard.maxCardWidthFor(
                  MediaQuery.maybeTextScalerOf(context)?.scale(1) ?? 1,
                ) /
                2 +
            2;
        final double maxX = math.max(halfWidth, _mapSize.width - halfWidth);
        return Positioned(
          left: offset.dx.clamp(halfWidth, maxX),
          top: offset.dy,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -1),
            child: MapPinCard(
              label: name,
              // 簇卡的「N 条」由右上徽标承担，行内 meta 留空，避免重复。
              meta: count > 1
                  ? ''
                  : l10n.mapPinDistance(formatPinKm(spec.distanceKm ?? 0)),
              countLabel: l10n.mapPinCount(count),
              count: count,
              selected: spec.highlighted,
              imageAsset: spec.imageAsset ?? '',
              semanticsLabel: l10n.mapPinSemantics(name, count),
              onTap: spec.routeId == null
                  ? null
                  : () => (widget.onSelectPin ?? widget.onSelectRoute)?.call(
                      spec.routeId!,
                    ),
            ),
          ),
        );
      case TrailMarkerKind.teammate:
        return Positioned(
          left: offset.dx - 20,
          top: offset.dy - 20,
          child: _TeammateMarker(spec: spec, tokens: tokens),
        );
      case TrailMarkerKind.roamPlace:
        return Positioned(
          left: offset.dx - 9,
          top: offset.dy - 9,
          child: GestureDetector(
            key: Key('roam-marker-${spec.roamPlaceId ?? spec.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: spec.roamPlaceId == null
                ? null
                : () => widget.onSelectRoamPlace?.call(spec.roamPlaceId!),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _RoamGlowDot(highlighted: spec.highlighted),
                const SizedBox(width: 6),
                _RoamLabel(
                  label: spec.label ?? '',
                  highlighted: spec.highlighted,
                ),
              ],
            ),
          ),
        );
      case TrailMarkerKind.roamCluster:
        return Positioned(
          left: offset.dx,
          top: offset.dy,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -0.5),
            child: GestureDetector(
              key: Key('roam-cluster-${spec.roamPlaceId ?? spec.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _flyToRoamCluster(spec),
              child: _RoamClusterCapsule(
                label: l10n.roamPlacesSection,
                count: spec.clusterCount ?? 1,
                highlighted: spec.highlighted,
              ),
            ),
          ),
        );
    }
  }

  void _flyToRoamCluster(TrailMarkerSpec spec) {
    final MapLibreMapController? controller = _controller;
    if (controller == null || !_styleLoaded) return;
    final int count = spec.clusterCount ?? 1;
    if (count <= 1) {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(spec.point.lat, spec.point.lng),
          12.5,
        ),
        duration: const Duration(milliseconds: 700),
      );
      return;
    }
    _flyToRegion(spec);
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
    // 地图内控件跟随底图表面（Storybook 亮面 / gomap 深色回退）。
    final MapSurfaceTokens surface = MapSurfaceTokens.forSpec(
      MapStyleRegistry.resolve(theme: widget.theme),
    );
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
                  surface: surface,
                  icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.globe),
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
                surface: surface,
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
