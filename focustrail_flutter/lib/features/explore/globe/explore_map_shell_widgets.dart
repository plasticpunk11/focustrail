part of 'explore_map_shell.dart';

class _GlobeResetButton extends StatelessWidget {
  const _GlobeResetButton({
    required this.tokens,
    required this.label,
    required this.onTap,
  });

  final DesignTokens tokens;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        key: const Key('explore-globe-reset'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: tokens.bgSurface.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            border: Border.all(color: tokens.hairline),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.12),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: KubaiDuotoneIcon(
            KubaiDuotoneIcons.globe,
            size: 17,
            color: tokens.inkPrimary,
          ),
        ),
      ),
    );
  }
}

/// 3D 地球上的 Polaroid Pin 层（与 2D 共用版式、短名与聚类规则）。
///
/// - 投影：`GlobeProjection.project(latLonToVec3(中点))`；
/// - 可见性：全球态即显示（参考项目同款），靠 [clusterMapPins] 的 8 张上限控密度；
/// - 淡出：`smoothstep(facing, 0.16, 0.36)` + `occludedByEarth` 剔除；
/// - 聚类：屏幕空间 68px 贪心，上限 [kMapPin3DMaxVisible]（含选中）；
/// - 未选中卡片在有选中项时透明度 0.26（参考值）。
///
/// 1.2：每帧只重算聚类与几何（位置/透明度），卡片子树按 (routeId, 版式键)
/// 缓存复用同一 widget 实例——Flutter 对 `identical` 子树直接跳过重建，
/// 因此 `MapPinCard` 不再每帧重建、也不再重复 `TextPainter` 测量。
class _GlobePinLayer extends StatefulWidget {
  const _GlobePinLayer({
    required this.controller,
    required this.routes,
    required this.pinLabels,
    required this.selectedRouteId,
    required this.l10n,
    required this.onTap,
  });

  final GlobeController controller;
  final List<Route> routes;
  final Map<String, String> pinLabels;
  final String? selectedRouteId;
  final AppLocalizations l10n;
  final ValueChanged<String> onTap;

  @override
  State<_GlobePinLayer> createState() => _GlobePinLayerState();
}

class _GlobePinLayerState extends State<_GlobePinLayer> {
  /// routeId → 当前版式下已构建的卡片 widget（含 onTap 闭包，闭包读
  /// `_GlobePinLayerState.widget`，因此回调始终是最新的）。
  final Map<String, Widget> _cards = <String, Widget>{};
  List<Route>? _midRoutes;
  List<Vec3>? _midPoints;

  @override
  void didUpdateWidget(_GlobePinLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 路线集合/选择/文案/语言变化时丢弃旧卡片（版式键本身已含这些字段，
    // 这里只做容量治理，避免无限增长）。
    if (oldWidget.routes != widget.routes && _cards.length > 96) {
      _cards.clear();
    }
  }

  void _ensureMidpoints() {
    if (identical(_midRoutes, widget.routes) && _midPoints != null) return;
    _midRoutes = widget.routes;
    _midPoints = <Vec3>[
      for (final Route route in widget.routes)
        if (route.coordinates.isEmpty)
          const Vec3(0, 0, 0)
        else
          GlobeCamera.latLonToVec3(
            route.coordinates[route.coordinates.length ~/ 2].lat,
            route.coordinates[route.coordinates.length ~/ 2].lng,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    _ensureMidpoints();
    final double dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final TextScaler scaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final String styleKey = '$dpr|${scaler.scale(10)}';
    final double halfWidth =
        MapPinCard.maxCardWidthFor(scaler.scale(1)) / 2 + 2;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = Size(
          math.max(1, constraints.maxWidth),
          math.max(1, constraints.maxHeight),
        );
        return ValueListenableBuilder<GlobeCamera>(
          valueListenable: widget.controller.pose,
          builder: (BuildContext context, GlobeCamera camera, Widget? child) =>
              _buildClusters(camera, size, styleKey, halfWidth),
        );
      },
    );
  }

  Widget _buildClusters(
    GlobeCamera camera,
    Size size,
    String styleKey,
    double halfWidth,
  ) {
    final GlobeProjection projection = GlobeProjection(
      camera: camera,
      size: size,
    );
    final Map<String, Route> byId = <String, Route>{};
    final List<MapPinItem> items = <MapPinItem>[];
    final List<Route> routes = widget.routes;
    final List<Vec3> midPoints = _midPoints!;
    final String? selectedRouteId = widget.selectedRouteId;
    for (int i = 0; i < routes.length; i++) {
      final Route route = routes[i];
      if (route.coordinates.isEmpty) continue;
      final Vec3 point = midPoints[i];
      final bool selected = route.id == selectedRouteId;
      final Offset? offset = projection.project(point);
      if (offset == null) continue;
      // 顶部 92px 是搜索等控件带，非选中卡不叠上去。
      if (!selected && offset.dy < 92) continue;
      byId[route.id] = route;
      items.add(
        MapPinItem(
          routeId: route.id,
          position: offset,
          selected: selected,
          hasCover: route.coverImage.isNotEmpty,
          facing: projection.facing(point),
          occluded: projection.occludedByEarth(point),
        ),
      );
    }
    final List<MapPinCluster> clusters = clusterMapPins(
      items,
      viewport: size,
      maxVisible: kMapPin3DMaxVisible,
      // 3D 卡片更高（叠卡 + 数量徽标），68px 会让卡片互相压住。
      radius: 92,
    );
    final bool hasSelection = selectedRouteId != null;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        // 低优先级先画，选中项最后画（置顶）。
        for (final MapPinCluster cluster in clusters.reversed)
          _buildCluster(cluster, byId, hasSelection, size, styleKey, halfWidth),
      ],
    );
  }

  Widget _buildCluster(
    MapPinCluster cluster,
    Map<String, Route> byId,
    bool hasSelection,
    Size size,
    String styleKey,
    double halfWidth,
  ) {
    final MapPinItem lead = cluster.lead;
    final Route? route = byId[lead.routeId];
    if (route == null) return const SizedBox.shrink();
    final bool selected = cluster.hasSelected;
    final String name = pinLabelFor(
      placeLabel: widget.pinLabels[route.id],
      routeName: route.name,
    );
    final String meta = cluster.count > 1
        ? ''
        : widget.l10n.mapPinDistance(formatPinKm(route.distanceKm));
    final String countLabel = widget.l10n.mapPinCount(cluster.count);
    final String semanticsLabel = widget.l10n.mapPinSemantics(
      name,
      cluster.count,
    );
    final String routeId = lead.routeId;
    // 版式键：任一字段变化才重建卡片；位姿/透明度变化不换卡。
    final String cardKey =
        '$routeId|$name|$meta|$countLabel|${cluster.count}|$selected|'
        '${route.coverImage}|$semanticsLabel|$styleKey';
    final Widget card = _cards.putIfAbsent(
      cardKey,
      () => MapPinCard(
        label: name,
        // 簇卡的「N 条」由右上徽标承担，行内 meta 留空，避免同一张卡出现两次。
        meta: meta,
        countLabel: countLabel,
        count: cluster.count,
        selected: selected,
        imageAsset: route.coverImage,
        semanticsLabel: semanticsLabel,
        onTap: () => widget.onTap(routeId),
      ),
    );
    final double opacity =
        lead.horizonOpacity *
        mapPinDimOpacity(
          selected: selected,
          hasSelection: hasSelection,
          threeD: true,
        );
    // 透明度量化到 1/64：Opacity 值不变时不重建 saveLayer（层树复用），
    // 且 Opacity 在 RepaintBoundary 之外——卡片内容层不因透明度变化重录。
    final double quantized = (opacity.clamp(0.0, 1.0) * 64).round() / 64;
    if (quantized <= 0.0) return const SizedBox.shrink();
    Widget inner = RepaintBoundary(child: card);
    if (quantized < 0.999) {
      inner = Opacity(opacity: quantized, child: inner);
    }
    // 卡片宽度随字号放宽（B9）：贴边时按实际最大半宽推进视口。
    final double maxX = math.max(halfWidth, size.width - halfWidth);
    return Positioned(
      key: ValueKey<String>('globe-pin-$routeId'),
      left: cluster.position.dx.clamp(halfWidth, maxX),
      top: cluster.position.dy - (selected ? 10 : 7),
      child: FractionalTranslation(
        translation: const Offset(-0.5, -1),
        child: Transform.scale(
          scale: selected ? 1.08 : 1.0,
          alignment: Alignment.bottomCenter,
          child: inner,
        ),
      ),
    );
  }
}
