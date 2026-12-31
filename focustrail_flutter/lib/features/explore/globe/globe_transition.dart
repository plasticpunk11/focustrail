import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'globe_controller.dart';
import 'globe_projection.dart';

/// 探索页表面阶段（A7 收敛版）。
///
/// - [globe]：3D 地球（含 `preHandoff` 预演带：缩放已进入溶解区但仍是地球）；
/// - [flat]：2D Storybook 平面；
/// - [paused]：应用不可见/切 Tab，冻结 ticker；
/// - [failed]：地球着色器/纹理不可用，退化为平面或离线示意。
///
/// 旧版 `transition`/`fallback` 已移除：淡入淡出只由 [GlobeDissolveState]
/// 与壳层 `_fade` 表达，不再按 zoom 直接算整层透明度。
enum GlobeStage { globe, flat, paused, failed }

/// 地球相机距离 ↔ MapLibre zoom 的尺度匹配（参考 `mapPalette.ts:147-175`）。
///
/// 参考以**相机处地表中心分辨率**换算：
/// `z = log2(2π·cosφ·h / (1024·(d−1)·tan(fov/2)))`，
/// 与之互逆的 `d = 1 + 2π·cosφ·h / (1024·2^z·tan(fov/2))`。
/// 全部按**逻辑像素**计算，因此尺度匹配与设备 DPR 无关；DPR 只影响
/// [`clarityDistance`] 的贴图 1:1 采样距离。
class GlobeTransitionModel {
  const GlobeTransitionModel({
    required this.viewportHeight,
    required this.lat,
    this.viewportWidth = 0,
    this.fov = 40,
    this.devicePixelRatio = 1.0,
    this.dayTextureWidth = 4096,
    this.globalDistance = 3.68,
    this.minDistance = 1.11,
    this.maxDistance = 6.2,
  });

  /// 视口逻辑高度（px），尺度匹配公式的 `h`。
  final double viewportHeight;

  /// 相机中心纬度（度）。交接时必须传**实时相机 lat**，构造时缓存会偏差。
  final double lat;

  /// 视口逻辑宽度（px）；`0` 表示按高度取方形，仅供纯几何测试。
  final double viewportWidth;

  final double fov;

  /// 设备像素比：只参与 [`clarityDistance`] 的物理像素计算。
  final double devicePixelRatio;

  /// 当前档位 day 贴图的像素宽度（high 4096 / medium 2048 / low 1024）。
  ///
  /// 只有 day 是最高分辨率；night/normal 等辅助纹理在 high 档仍是 2K，
  /// 不要把 day 的清晰度当成全材质。
  final int dayTextureWidth;

  /// 参考默认全球距离（也是 A6 基线）。
  final double globalDistance;
  final double minDistance;
  final double maxDistance;

  /// 单侧回滞（zoom）：进 2D 在 `handoffZoom`，回 3D 在 `handoffZoom − band`。
  static const double band = 0.35;

  /// 至少给用户的 3D 滑行段（zoom）。
  static const double minGlide = 0.35;

  /// 3D 滑行段上限（zoom）：超出清晰度就接受软一点。
  static const double maxGlide = 0.85;

  /// 交接时刻中心 ±5° 的投影残差预算（px），计划 §1.2。
  ///
  /// gnomonic（3D 透视）与 Web Mercator（2D）只在中心一阶相等；
  /// 残差随纬度升高按 `tanφ` 项放大，因此高纬必须更早交接（见 [residualBoundZoom]）。
  static const double centerResidualBudget = 3.0;

  /// 地球相机 lat 与 2D Mercator 统一夹在 ±82，避免极点附近中心跳变。
  static const double maxLat = 82.0;

  double get _h => math.max(1.0, viewportHeight);
  double get _w => viewportWidth > 0 ? viewportWidth : _h;
  double get safeLat => lat.clamp(-maxLat, maxLat);
  double get cosLat => math.cos(safeLat * math.pi / 180);
  double get _halfFovTan => math.tan(fov * math.pi / 360.0);

  /// 球体在屏幕上的半径（px），与 `GlobeCamera.screenRadius` 同式。
  double radiusForDistance(double distance) {
    final double d = math.max(1.001, distance);
    final double alpha = math.asin(1.0 / d);
    return (_h * 0.5) * math.tan(alpha) / _halfFovTan;
  }

  /// 指定屏幕半径 → 相机距离（整球适配 / 回到全球）。
  double distanceForRadius(double radius) {
    final double s = radius * _halfFovTan / (_h * 0.5);
    final double d = 1.0 / math.sin(math.atan(s));
    return d.clamp(minDistance, maxDistance);
  }

  /// 相机距离 → 等价 MapLibre zoom（参考中心地表公式）。
  double zoomForDistance(double distance) {
    final double d = math.max(1.001, distance);
    final double num = 2 * math.pi * cosLat * _h;
    final double den = 1024.0 * (d - 1.0) * _halfFovTan;
    if (den <= 0) return 22.0;
    return math.log(num / den) / math.ln2;
  }

  /// 等价 zoom → 相机距离（夹在球体允许范围内）。
  double distanceForZoom(double zoom) {
    final double num = 2 * math.pi * cosLat * _h;
    final double den = 1024.0 * math.pow(2.0, zoom) * _halfFovTan;
    if (den <= 0) return maxDistance;
    return (1.0 + num / den).clamp(minDistance, maxDistance);
  }

  /// 产品态整球适配距离：目标半径取短边的 45%，窄屏由 [maxDistance] 夹取。
  double get fitDistance => distanceForRadius(0.45 * math.min(_w, _h));

  /// 首屏距离：保留参考 3.68，窄屏才被 fit 拉远；不反向压缩桌面 3D 区间。
  double get initialDistance =>
      math.min(maxDistance, math.max(globalDistance, fitDistance));

  /// 首屏整球态的等价 zoom。
  double get fitZoom => zoomForDistance(initialDistance);

  /// 贴图 1:1 采样距离（物理像素）：`1 + DPR·π·h·cosφ / (texW·tan(fov/2))`。
  ///
  /// 小于此距离开始放大贴图（变软）。
  double get clarityDistance =>
      1.0 +
      devicePixelRatio *
          math.pi *
          _h *
          cosLat /
          (dayTextureWidth * _halfFovTan);

  /// 贴图 1:1 对应的等价 zoom。
  double get clarityZoom => zoomForDistance(clarityDistance);

  /// 交接 zoom（3D→2D 进入阈值）：
  /// `clamp(clarityZoom, fitZoom + 0.35, fitZoom + 0.85)`，再受相机上限夹取。
  /// 另外不越过 [residualBoundZoom]：低纬不受影响，高纬（≳50°）把交接点
  /// 前移，保证中心 ±5° 残差不超预算。
  double get handoffZoom {
    final double lower = fitZoom + minGlide;
    final double upper = fitZoom + maxGlide;
    final double clamped = clarityZoom.clamp(lower, upper);
    final double maxZoom = zoomForDistance(minDistance);
    final double clarityBound = math.min(clamped, math.max(maxZoom, lower));
    return math.min(clarityBound, math.max(residualBoundZoom, lower));
  }

  /// 中心 ±5° 处 3D↔2D 的投影残差（px），取四个方向的最坏值。
  ///
  /// 口径与 `tools/a7-handoff-metrics.py` 完全一致：
  /// - 3D：`GlobeProjection`（相机在 `forward·d`，垂直 FOV）；
  /// - 2D：512px 基准瓦片的 Web Mercator，`z` 与 [`zoomForDistance`] 互逆。
  double residualPxAt(double zoom, {double dLat = 5, double dLon = 5}) {
    final Size size = Size(_w, _h);
    final GlobeProjection projection = GlobeProjection(
      camera: GlobeCamera(
        lat: safeLat,
        lon: 0,
        distance: distanceForZoom(zoom),
        fov: fov,
      ),
      size: size,
    );
    final double world = 512.0 * math.pow(2.0, zoom);
    double worst = 0;
    for (final double signLat in const <double>[1, -1]) {
      for (final double signLon in const <double>[1, -1]) {
        final double lat = safeLat + signLat * dLat;
        final double lon = signLon * dLon;
        final Offset? p3 = projection.project(
          GlobeCamera.latLonToVec3(lat, lon),
        );
        if (p3 == null) return double.infinity;
        final double x2 = size.width * 0.5 + lon / 360.0 * world;
        final double y2 =
            size.height * 0.5 + (_mercatorY(lat) - _mercatorY(safeLat)) * world;
        worst = math.max(
          worst,
          math.sqrt(math.pow(x2 - p3.dx, 2) + math.pow(y2 - p3.dy, 2)),
        );
      }
    }
    return worst;
  }

  /// 让中心 ±5° 残差不超过 [centerResidualBudget] 的最大 zoom。
  ///
  /// 搜索区间是 `[fitZoom + minGlide, fitZoom + maxGlide]`：低纬直接返回上限，
  /// 高纬二分下压；若连最短滑行段都超预算（lat ≳ 62），返回下限并把该纬度
  /// 的理论残差上界交给报告（数学必然，选择更早交接会牺牲 3D 滑行段）。
  double get residualBoundZoom {
    final double lower = fitZoom + minGlide;
    final double upper = math.min(
      fitZoom + maxGlide,
      math.max(zoomForDistance(minDistance), lower),
    );
    if (upper <= lower) return lower;
    if (residualPxAt(lower) > centerResidualBudget) return lower;
    if (residualPxAt(upper) <= centerResidualBudget) return upper;
    double lo = lower;
    double hi = upper;
    for (int i = 0; i < 24; i += 1) {
      final double mid = (lo + hi) * 0.5;
      if (residualPxAt(mid) <= centerResidualBudget) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  /// 交接点（[handoffZoom]）处的中心 ±5° 残差（px）。
  double get handoffResidualPx => residualPxAt(handoffZoom);

  /// 交接距离（进入 2D 时球体所在距离，用于 2D 相机同步与 Pin 可见性）。
  double get handoffDistance => distanceForZoom(handoffZoom);

  /// 2D→3D 退出阈值（单侧回滞 0.35）。
  double get globeEnterZoom => handoffZoom - band;

  /// 3D→2D 进入阈值（与 [handoffZoom] 相同）。
  double get flatEnterZoom => handoffZoom;

  /// 空间保留系数：1 = 完整深空，0 = 已融成海色/平面态。
  double spaceKeepFor(double zoom) {
    final double t = ((zoom - globeEnterZoom) / band).clamp(0.0, 1.0);
    return 1.0 - t * t * (3.0 - 2.0 * t);
  }

  /// 当前 zoom 所处的表面阶段（不含 paused/failed，由调用方覆盖）。
  GlobeStage stageFor(double zoom) {
    if (zoom >= flatEnterZoom) return GlobeStage.flat;
    return GlobeStage.globe;
  }

  /// 当前 zoom 下球体层的目标不透明度（globeEnter → 1，flatEnter → 0）。
  ///
  /// 仅作淡入淡出曲线的参考值；实际透明度由壳层 `_fade` + 溶解状态驱动。
  double globeOpacityFor(double zoom) => spaceKeepFor(zoom);

  /// 换成实时相机纬度（交接判定必须用当前 lat，而不是 build 时缓存值）。
  GlobeTransitionModel copyWithLat(double value) => GlobeTransitionModel(
    viewportHeight: viewportHeight,
    lat: value,
    viewportWidth: viewportWidth,
    fov: fov,
    devicePixelRatio: devicePixelRatio,
    dayTextureWidth: dayTextureWidth,
    globalDistance: globalDistance,
    minDistance: minDistance,
    maxDistance: maxDistance,
  );
}

/// 平面态 → 地球态：zoom 退到 `globeEnterZoom` 才切换（带 0.35 滞后）。
bool shouldEnterGlobe({
  required GlobeStage current,
  required double zoom,
  required GlobeTransitionModel model,
}) => current == GlobeStage.flat && zoom <= model.globeEnterZoom;

/// 3D 场景是否应继续逐帧渲染（B5 生命周期门控）。
///
/// 只剩「可见性」一个条件：应用在后台、不可见、资源未就绪、整层已淡出
/// 都停 ticker（0 fps，不空转）。**不再**额外要求 `stage == globe`——交接
/// 淡出期间 stage 已切到 flat，但整层仍可见，停渲染会冻住最后一帧，
/// 淡出看起来像“定格再消失”。
bool globeShouldTick({
  required bool active,
  required bool paused,
  required bool ready,
  required double opacity,
}) => active && !paused && ready && opacity > 0.001;

/// Web Mercator 归一化 y（0..1），与 MapLibre 512px 基准瓦片一致。
double _mercatorY(double latDeg) {
  final double s = math.sin(
    latDeg.clamp(-85.05112878, 85.05112878) * math.pi / 180.0,
  );
  return 0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi);
}

/// 地球态 → 平面态：zoom 进到 `flatEnterZoom` 才切换（带 0.35 滞后）。
bool shouldReturnToFlat({
  required GlobeStage current,
  required double zoom,
  required GlobeTransitionModel model,
}) => current == GlobeStage.globe && zoom >= model.flatEnterZoom;

/// 地球态相机距离对应的 MapLibre zoom（夹在 MapLibre 可表达范围内）。
double mapZoomForGlobe({
  required double distance,
  required GlobeTransitionModel model,
}) => model.zoomForDistance(distance).clamp(-2.0, 22.0);

/// 由地图 zoom 反推地球相机（进入地球态时的入场位姿，仅改距离）。
GlobeCamera cameraForZoom({
  required GlobeCamera base,
  required double zoom,
  required GlobeTransitionModel model,
}) => base.copyWith(distance: model.distanceForZoom(zoom));
