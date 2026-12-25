import 'dart:ui' show Offset, Rect, Size;

/// 探索页 Pin 卡的屏幕空间布局（2D 与 3D 共用纯函数）。
///
/// 参考 `DestinationPinCard` 的可见性与聚类口径：
/// - 3D：`horizonFade = smoothstep(facing, 0.16, 0.36)`，背向/被地球遮挡剔除；
/// - 2D/3D 同一屏幕像素阈值（64–72px）贪心聚合，簇卡用叠卡 + `N 条`；
/// - 上限：2D 12（簇计 1）、3D 8（含选中），超出按「选中 → 距中心近 → 有封面」
///   保留，其余并入最近的簇。
const double kMapPinClusterRadius = 68;

/// 2D 视口内最多显示的 Pin（簇计 1）。
const int kMapPin2DMaxVisible = 12;

/// 3D 视口内最多显示的 Pin（含选中）。
const int kMapPin3DMaxVisible = 8;

/// 地平线淡出起点/终点（与参考 `smoothstep(facing, 0.16, 0.36)` 一致）。
const double kMapPinHorizonFadeStart = 0.16;
const double kMapPinHorizonFadeEnd = 0.36;

/// 未选中卡片在有选中项时的透明度（2D 0.34 / 3D 0.26）。
const double kMapPinDim2D = 0.34;
const double kMapPinDim3D = 0.26;

/// 单个 Pin 的输入：位置由调用方投影得到。
class MapPinItem {
  const MapPinItem({
    required this.routeId,
    required this.position,
    this.selected = false,
    this.hasCover = true,
    this.facing = 1.0,
    this.occluded = false,
  });

  final String routeId;
  final Offset position;
  final bool selected;
  final bool hasCover;

  /// 相机到点的朝向余弦（仅 3D 有意义；2D 恒 1）。
  final double facing;

  /// 是否被地球遮挡（仅 3D）。
  final bool occluded;

  /// 地平线淡出系数：背向 0、正对 1。
  double get horizonOpacity => mapPinHorizonOpacity(facing, occluded: occluded);
}

/// 一组屏幕位置合并后的 Pin（1 个 = 单卡，>1 = 叠卡簇）。
class MapPinCluster {
  const MapPinCluster({required this.items, required this.position});

  final List<MapPinItem> items;

  /// 簇的屏幕位置：选中项优先，否则取成员中心。
  final Offset position;

  int get count => items.length;

  /// 叠卡代表（首个高优先级成员）。
  MapPinItem get lead => items.first;

  String get leadId => items.first.routeId;

  bool get hasSelected => items.any((MapPinItem item) => item.selected);

  /// 簇内成员数（用于 `N 条`）。
  int get routeCount => items.length;
}

/// `smoothstep(facing, 0.16, 0.36)`：背向地平线的 Pin 淡出。
double mapPinHorizonOpacity(double facing, {bool occluded = false}) {
  if (occluded) return 0;
  final double t =
      ((facing - kMapPinHorizonFadeStart) /
              (kMapPinHorizonFadeEnd - kMapPinHorizonFadeStart))
          .clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// 未选中卡片在有选中项时的降低透明度（参考 2D 0.34 / 3D 0.26）。
double mapPinDimOpacity({
  required bool selected,
  required bool hasSelection,
  required bool threeD,
}) {
  if (selected || !hasSelection) return 1.0;
  return threeD ? kMapPinDim3D : kMapPinDim2D;
}

/// 屏幕空间贪心聚类。
///
/// - 先按「选中 > 距视口中心近 > 有封面」排序；
/// - 依次并入 68px 内的已有簇（用簇当前位置判定），否则新建；
/// - 超出 [maxVisible] 的簇并入最近的保留簇（不丢路线）；
/// - 输出按优先级排序，供上层按 z 序叠放（选中永远置顶）。
List<MapPinCluster> clusterMapPins(
  List<MapPinItem> items, {
  required Size viewport,
  int maxVisible = kMapPin2DMaxVisible,
  double radius = kMapPinClusterRadius,
}) {
  final Offset center = Offset(viewport.width / 2, viewport.height / 2);
  final Rect frame = Offset.zero & viewport;
  final List<MapPinItem> visible =
      items
          .where(
            (MapPinItem item) =>
                item.horizonOpacity > 0.01 &&
                frame.inflate(60).contains(item.position),
          )
          .toList()
        ..sort(
          (MapPinItem a, MapPinItem b) =>
              _priority(b, center).compareTo(_priority(a, center)),
        );
  if (visible.isEmpty) return const <MapPinCluster>[];

  final List<List<MapPinItem>> groups = <List<MapPinItem>>[];
  final List<Offset> anchors = <Offset>[];
  for (final MapPinItem item in visible) {
    int target = -1;
    double best = radius;
    for (int i = 0; i < groups.length; i += 1) {
      final double d = (item.position - anchors[i]).distance;
      if (d <= best) {
        best = d;
        target = i;
      }
    }
    if (target < 0) {
      groups.add(<MapPinItem>[item]);
      anchors.add(item.position);
    } else {
      groups[target].add(item);
      final Offset sum = groups[target].fold(
        Offset.zero,
        (Offset acc, MapPinItem m) => acc + m.position,
      );
      anchors[target] = sum / groups[target].length.toDouble();
    }
  }

  // 超出上限：并入最近的保留簇，避免路线凭空消失。
  if (groups.length > maxVisible) {
    final List<int> kept = List<int>.generate(groups.length, (int i) => i)
      ..sort(
        (int a, int b) => _groupPriority(
          groups[b],
          center,
        ).compareTo(_groupPriority(groups[a], center)),
      );
    final List<int> keep = kept.take(maxVisible).toList();
    for (final int index in kept.skip(maxVisible)) {
      int nearest = keep.first;
      double best = double.infinity;
      for (final int k in keep) {
        final double d = (anchors[index] - anchors[k]).distance;
        if (d < best) {
          best = d;
          nearest = k;
        }
      }
      groups[nearest].addAll(groups[index]);
    }
    for (final int index in kept.skip(maxVisible).toList().reversed) {
      groups.removeAt(index);
      anchors.removeAt(index);
    }
  }

  final List<MapPinCluster> clusters = <MapPinCluster>[];
  for (final List<MapPinItem> group in groups) {
    final MapPinItem? selected = group
        .where((MapPinItem item) => item.selected)
        .firstOrNull;
    final Offset sum = group.fold(
      Offset.zero,
      (Offset acc, MapPinItem m) => acc + m.position,
    );
    clusters.add(
      MapPinCluster(
        items: group,
        position: selected?.position ?? sum / group.length.toDouble(),
      ),
    );
  }
  clusters.sort(
    (MapPinCluster a, MapPinCluster b) => _groupPriority(
      b.items,
      center,
    ).compareTo(_groupPriority(a.items, center)),
  );
  return clusters;
}

/// 排序权重：选中（1e6）> 有封面（1e4）> 距中心越近越大。
double _priority(MapPinItem item, Offset center) =>
    (item.selected ? 1000000 : 0) +
    (item.hasCover ? 10000 : 0) +
    (10000 - (item.position - center).distance).clamp(0.0, 10000.0);

double _groupPriority(List<MapPinItem> group, Offset center) {
  double best = 0;
  for (final MapPinItem item in group) {
    final double p = _priority(item, center);
    if (p > best) best = p;
  }
  return best;
}

/// Pin 短名：优先取内容层短地名的第一段（`武功山 · 江西萍乡` → `武功山`），
/// 缺失时退回路线名前 4 个字符。
String pinLabelFor({String? placeLabel, required String routeName}) {
  final String first = placeLabel?.split('·').first.trim() ?? '';
  if (first.isNotEmpty) return first;
  final String name = routeName.trim();
  final List<int> runes = name.runes.toList();
  if (runes.length <= 4) return name;
  return String.fromCharCodes(runes.take(4));
}

/// Pin meta 的里程数字（单位由 ARB `mapPinDistance` 提供）：
/// <10 km 保留 1 位小数，否则取整。
String formatPinKm(double distanceKm) => distanceKm < 10
    ? distanceKm.toStringAsFixed(1)
    : distanceKm.round().toString();
