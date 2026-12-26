part of 'explore_map_shell.dart';

class _LightingToggle extends StatelessWidget {
  const _LightingToggle({
    required this.tokens,
    required this.value,
    required this.onChanged,
  });

  final DesignTokens tokens;
  final GlobeLightingMode value;
  final ValueChanged<GlobeLightingMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(GlobeLightingMode, String)> items =
        <(GlobeLightingMode, String)>[
          (GlobeLightingMode.day, l10n.exploreGlobeLightingDay),
          (GlobeLightingMode.fusion, l10n.exploreGlobeLightingFusion),
          (GlobeLightingMode.night, l10n.exploreGlobeLightingNight),
        ];
    return Semantics(
      label: l10n.exploreGlobeLightingLabel,
      container: true,
      child: Container(
        height: 32,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: tokens.bgSurface.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tokens.hairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final (GlobeLightingMode mode, String label) in items)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(mode),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: mode == value
                        ? tokens.inkPrimary.withValues(alpha: 0.10)
                        : const Color(0x00000000),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    label,
                    style: AppTextStyles.sans(
                      size: 11,
                      weight: mode == value ? FontWeight.w600 : FontWeight.w500,
                      color: mode == value
                          ? tokens.inkPrimary
                          : tokens.inkMuted,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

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
          child: Icon(LucideIcons.globe, size: 17, color: tokens.inkPrimary),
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
class _GlobePinLayer extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = Size(
          math.max(1, constraints.maxWidth),
          math.max(1, constraints.maxHeight),
        );
        return AnimatedBuilder(
          animation: controller,
          builder: (BuildContext context, Widget? child) {
            final GlobeCamera camera = controller.camera;
            final GlobeProjection projection = GlobeProjection(
              camera: camera,
              size: size,
            );
            final Map<String, Route> byId = <String, Route>{};
            final List<MapPinItem> items = <MapPinItem>[];
            for (final Route route in routes) {
              if (route.coordinates.isEmpty) continue;
              final LatLngPoint mid =
                  route.coordinates[route.coordinates.length ~/ 2];
              final Vec3 point = GlobeCamera.latLonToVec3(mid.lat, mid.lng);
              final bool selected = route.id == selectedRouteId;
              final Offset? offset = projection.project(point);
              if (offset == null) continue;
              // 顶部 92px 是昼夜切换/搜索等控件带，非选中卡不叠上去。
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
                  _buildCluster(cluster, byId, hasSelection, size),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildCluster(
    MapPinCluster cluster,
    Map<String, Route> byId,
    bool hasSelection,
    Size size,
  ) {
    final MapPinItem lead = cluster.lead;
    final Route? route = byId[lead.routeId];
    if (route == null) return const SizedBox.shrink();
    final bool selected = cluster.hasSelected;
    final String name = pinLabelFor(
      placeLabel: pinLabels[route.id],
      routeName: route.name,
    );
    final double opacity =
        lead.horizonOpacity *
        mapPinDimOpacity(
          selected: selected,
          hasSelection: hasSelection,
          threeD: true,
        );
    // 卡片最宽 104（半宽 52）：贴边时推进视口，避免被裁掉一半。
    final double maxX = math.max(54.0, size.width - 54.0);
    return Positioned(
      left: cluster.position.dx.clamp(54.0, maxX),
      top: cluster.position.dy - (selected ? 10 : 7),
      child: FractionalTranslation(
        translation: const Offset(-0.5, -1),
        child: Transform.scale(
          scale: selected ? 1.08 : 1.0,
          alignment: Alignment.bottomCenter,
          child: RepaintBoundary(
            child: MapPinCard(
              label: name,
              // 簇卡的「N 条」由右上徽标承担，行内 meta 留空，避免同一张卡出现两次。
              meta: cluster.count > 1
                  ? ''
                  : l10n.mapPinDistance(formatPinKm(route.distanceKm)),
              countLabel: l10n.mapPinCount(cluster.count),
              count: cluster.count,
              selected: selected,
              opacity: opacity,
              imageAsset: route.coverImage,
              semanticsLabel: l10n.mapPinSemantics(name, cluster.count),
              onTap: () => onTap(lead.routeId),
            ),
          ),
        ),
      ),
    );
  }
}
