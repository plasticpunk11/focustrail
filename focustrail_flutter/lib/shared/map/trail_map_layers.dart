// `trail_map.dart` 的图层装配 part：GeoJSON 轨迹三层与符号层的安装与同步。
part of 'trail_map.dart';

extension _TrailMapLayers on _TrailMapState {
  Future<void> _installLayers() async {
    final MapLibreMapController? controller = _controller;
    if (controller == null || _installing) return;
    _installing = true;
    final bool focusSoft =
        _isFocus && focusUsesFlatBasemap(widget.animationQuality);
    final bool detailedFocus = _isFocus && !focusSoft;
    final MapStyleSpec spec = MapStyleRegistry.resolve(
      theme: widget.theme,
      focusMode: detailedFocus,
    );
    final TrailPalette palette = _isFocus
        ? TrailPalette.forFocus(dark: spec.isDarkSurface)
        : TrailPalette.forSpec(spec);
    final String primary = maplibreColor(palette.strokePrimary);
    final String casing = maplibreColor(palette.routeCasing);
    final String muted = maplibreColor(palette.strokeMuted);
    final String surface = maplibreColor(palette.surface);
    final bool halo =
        detailedFocus && focusHaloEnabled(widget.animationQuality);

    try {
      await _installSources(controller);
      await _installRouteLayers(
        controller,
        primary: primary,
        casing: casing,
        muted: muted,
        halo: halo,
        palette: palette,
      );
      await _installMilestoneLayer(
        controller,
        primary: primary,
        surface: surface,
      );
    } catch (error) {
      // i18n-ignore: 调试日志
      debugPrint('[trail-map] 图层安装失败: $error');
      if (mounted) updateState(() => _styleFailed = true);
    } finally {
      _installing = false;
    }

    if (_isFocus) {
      await _installFocusExtras(
        controller,
        spec: spec,
        detailedFocus: detailedFocus,
      );
    }
  }

  Future<void> _installSources(MapLibreMapController controller) async {
    for (final String source in <String>[
      TrailLayerIds.routesSource,
      TrailLayerIds.routeBaseSource,
      TrailLayerIds.remainingSource,
      TrailLayerIds.walkedSource,
      TrailLayerIds.milestonesSource,
    ]) {
      await controller.addGeoJsonSource(source, emptyFeatureCollection());
    }
  }

  Future<void> _installRouteLayers(
    MapLibreMapController controller, {
    required String primary,
    required String casing,
    required String muted,
    required bool halo,
    required TrailPalette palette,
  }) async {
    final double? exploreMinZoom = widget.mode == TrailMapMode.explore
        ? 5.0
        : null;
    await controller.addLineLayer(
      TrailLayerIds.routesSource,
      TrailLayerIds.routeCasing,
      LineLayerProperties(
        lineColor: casing,
        lineOpacity: 0.85,
        lineWidth: <Object?>[
          'case',
          <Object?>['get', 'selected'],
          7.5,
          <Object?>['get', 'completed'],
          6.0,
          4.5,
        ],
        lineCap: 'round',
        lineJoin: 'round',
      ),
      minzoom: exploreMinZoom,
    );
    await controller.addLineLayer(
      TrailLayerIds.routesSource,
      TrailLayerIds.routeRemaining,
      LineLayerProperties(
        lineColor: muted,
        lineWidth: 2.6,
        lineDasharray: const <double>[0.05, 1.8],
        lineCap: 'round',
        lineJoin: 'round',
      ),
      filter: <Object?>[
        'all',
        <Object?>[
          '!=',
          <Object?>['get', 'selected'],
          true,
        ],
        <Object?>[
          '!=',
          <Object?>['get', 'completed'],
          true,
        ],
      ],
      minzoom: exploreMinZoom,
    );
    await controller.addLineLayer(
      TrailLayerIds.routesSource,
      TrailLayerIds.routeProgress,
      LineLayerProperties(
        lineColor: primary,
        lineWidth: <Object?>[
          'case',
          <Object?>['get', 'selected'],
          4.2,
          3.0,
        ],
        lineCap: 'round',
        lineJoin: 'round',
      ),
      filter: <Object?>[
        'any',
        <Object?>['get', 'selected'],
        <Object?>['get', 'completed'],
      ],
      minzoom: exploreMinZoom,
    );
    await controller.addLineLayer(
      TrailLayerIds.routeBaseSource,
      TrailLayerIds.baseLine,
      LineLayerProperties(
        lineColor: halo ? maplibreColor(focusHaloColor(palette)) : casing,
        lineWidth: halo ? FocusTrailMetrics.haloWidth : 7.0,
        lineOpacity: halo ? 1.0 : 0.75,
        lineBlur: halo ? FocusTrailMetrics.haloBlur : 0,
        lineCap: 'round',
        lineJoin: 'round',
      ),
    );
    await controller.addLineLayer(
      TrailLayerIds.remainingSource,
      TrailLayerIds.remainingLine,
      LineLayerProperties(
        lineColor: muted,
        lineWidth: _isFocus ? FocusTrailMetrics.remainingWidth : 3.0,
        lineDasharray: _isFocus
            ? FocusTrailMetrics.remainingDash
            : TrailLineStyle.remainingDash,
        lineCap: 'round',
        lineJoin: 'round',
      ),
    );
    if (_isFocus) {
      await controller.addLineLayer(
        TrailLayerIds.walkedSource,
        TrailLayerIds.walkedCasing,
        LineLayerProperties(
          lineColor: casing,
          lineWidth: FocusTrailMetrics.walkedCasingWidth,
          lineOpacity: 0.9,
          lineCap: 'round',
          lineJoin: 'round',
        ),
      );
    }
    await controller.addLineLayer(
      TrailLayerIds.walkedSource,
      TrailLayerIds.walkedLine,
      LineLayerProperties(
        lineColor: primary,
        lineWidth: _isFocus ? FocusTrailMetrics.walkedWidth : 4.0,
        lineCap: 'round',
        lineJoin: 'round',
      ),
    );
  }

  Future<void> _installMilestoneLayer(
    MapLibreMapController controller, {
    required String primary,
    required String surface,
  }) async {
    await controller.addCircleLayer(
      TrailLayerIds.milestonesSource,
      TrailLayerIds.milestoneDots,
      CircleLayerProperties(
        circleRadius: <Object?>[
          'case',
          <Object?>['get', 'reached'],
          5.0,
          4.2,
        ],
        circleColor: <Object?>[
          'case',
          <Object?>['get', 'reached'],
          primary,
          surface,
        ],
        circleStrokeColor: primary,
        circleStrokeWidth: 2.0,
      ),
      // 探索页：全球视角下途经点过密，放大后才显示小圆圈。
      minzoom: widget.mode == TrailMapMode.explore ? 6.0 : null,
    );
  }

  Future<void> _installFocusExtras(
    MapLibreMapController controller, {
    required MapStyleSpec spec,
    required bool detailedFocus,
  }) async {
    final FocusExtrasResult extras = await installFocusExtras(
      controller,
      dark: spec.isDarkSurface,
      detailed: detailedFocus,
      belowLayerId: TrailLayerIds.routeCasing,
    );
    if (!extras.any && !_focusExtrasLogged) {
      // i18n-ignore: 调试日志
      debugPrint('[trail-map] 专注页 3D 增强不可用，仅保留轨迹与俯仰');
    }
    _focusExtrasLogged = true;
  }

  Future<void> _syncLayers() async {
    final MapLibreMapController? controller = _controller;
    if (controller == null || !_styleLoaded) return;
    final bool multiRoute =
        widget.mode == TrailMapMode.explore ||
        widget.mode == TrailMapMode.footprint;
    try {
      if (multiRoute) {
        await controller.setGeoJsonSource(
          TrailLayerIds.routesSource,
          buildRoutesGeoJson(
            routes: widget.routes,
            completedRouteIds: widget.completedRouteIds,
            selectedRouteId: widget.selectedRouteId,
          ),
        );
        for (final String empty in <String>[
          TrailLayerIds.routeBaseSource,
          TrailLayerIds.remainingSource,
          TrailLayerIds.walkedSource,
        ]) {
          await controller.setGeoJsonSource(empty, emptyFeatureCollection());
        }
        await controller.setGeoJsonSource(
          TrailLayerIds.milestonesSource,
          buildExploreMilestonesGeoJson(routes: widget.routes),
        );
        return;
      }

      final Route? route = widget.route;
      final CumulativeTrack? track = _track;
      if (route == null || track == null) {
        for (final String empty in <String>[
          TrailLayerIds.routesSource,
          TrailLayerIds.routeBaseSource,
          TrailLayerIds.remainingSource,
          TrailLayerIds.walkedSource,
          TrailLayerIds.milestonesSource,
        ]) {
          await controller.setGeoJsonSource(empty, emptyFeatureCollection());
        }
        return;
      }

      await controller.setGeoJsonSource(
        TrailLayerIds.routesSource,
        emptyFeatureCollection(),
      );
      if (_isRoam) {
        // 漫游：只渲染已走轨迹 + 头像，不渲染底图路线 / 剩余虚线 / 里程碑。
        final RoamLayerPayloads payloads = buildRoamLayerPayloads(
          track: track,
          walkedMeters: widget.walkedMeters,
        );
        await controller.setGeoJsonSource(
          TrailLayerIds.routeBaseSource,
          payloads.routeBase,
        );
        await controller.setGeoJsonSource(
          TrailLayerIds.remainingSource,
          payloads.remaining,
        );
        await controller.setGeoJsonSource(
          TrailLayerIds.walkedSource,
          payloads.walked,
        );
        await controller.setGeoJsonSource(
          TrailLayerIds.milestonesSource,
          payloads.milestones,
        );
        return;
      }
      final SplitTrack split = splitTrackAtMeters(track, widget.walkedMeters);
      await controller.setGeoJsonSource(
        TrailLayerIds.routeBaseSource,
        buildRouteBaseGeoJson(route, densifiedPoints: track.points),
      );
      await controller.setGeoJsonSource(
        TrailLayerIds.remainingSource,
        buildSegmentGeoJson(split.remaining),
      );
      await controller.setGeoJsonSource(
        TrailLayerIds.walkedSource,
        buildSegmentGeoJson(split.walked),
      );
      await controller.setGeoJsonSource(
        TrailLayerIds.milestonesSource,
        buildMilestonesGeoJson(
          route: route,
          track: track,
          walkedMeters: widget.walkedMeters,
        ),
      );
    } catch (error) {
      // i18n-ignore: 调试日志
      debugPrint('[trail-map] 同步轨迹失败: $error');
    }
  }
}
