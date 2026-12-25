import 'dart:math' as math;

/// 3D 地球 → 2D Storybook 平面的「预演溶解」纯状态（参考 `GlobeViewport.tsx:1185-1350`）。
///
/// 目标值由当前 zoom 决定（[GlobeTransitionModel.spaceKeepFor]），状态值逐帧
/// 时间平滑：`value += (target − value) · (1 − exp(−k·dt))`。这样：
/// - 反向缩放（退出 2D）时先把状态置 0，再按目标渐显，星空/空间不会瞬间弹出；
/// - 2D 期间壳层停止推进，回来时从冻结值继续；
/// - `disableAnimations` 下直接映射目标值（不启 ticker）。
///
/// 图层按「空间装饰先退 → 极光/环/尘粒 → 大气外晕与云 → 球面 → 光晕」排序：
/// 同一个 `spaceKeep` 经不同区间映射，保证外晕在球面消失前基本退完，
/// 避免蓝色加色光晕残留在奶油色 2D 上。
class GlobeDissolveState {
  GlobeDissolveState({double value = 1.0}) : _value = value.clamp(0.0, 1.0);

  double _value;

  /// 空间保留系数：1 = 完整深空，0 = 已融成海色/平面态。
  double get value => _value;

  /// 平涂度（0..1），供地球着色器把高光/夜面/浮雕逐步压平。
  double get handoffFlat => 1.0 - _value;

  /// 是否已收敛到目标（壳层据此停掉溶解 ticker）。
  bool settled(double target, {double epsilon = 0.002}) =>
      (target - _value).abs() <= epsilon;

  void reset(double next) => _value = next.clamp(0.0, 1.0);

  /// 推进一帧并返回新的空间保留系数。
  ///
  /// - [target]：由 zoom 算出的目标值；
  /// - [dt]：帧间隔（秒），调用方需 clamp 到合理范围（如 0.1）；
  /// - [reduceMotion]：`disableAnimations` 时直接映射目标值。
  double advance({
    required double target,
    required double dt,
    bool reduceMotion = false,
    double k = 6.5,
  }) {
    final double goal = target.clamp(0.0, 1.0);
    if (reduceMotion || dt <= 0) {
      _value = goal;
      return _value;
    }
    final double factor = 1.0 - math.exp(-k * dt.clamp(0.0, 0.1));
    _value += (goal - _value) * factor;
    if ((goal - _value).abs() < 1e-4) _value = goal;
    return _value;
  }

  /// 深空穹顶/星场/银河/太阳辉光：最早退完。
  double get spaceBackdropKeep => _window(0.50, 1.00);

  /// 远/近行星带、发丝轨道、尘粒。
  double get orbitKeep => _window(0.40, 0.90);

  /// 极光壳层（另乘用户偏好）。
  double get auroraKeep => _window(0.32, 0.86);

  /// 云 shader 与云壳层。
  double get cloudKeep => _window(0.26, 0.80);

  /// 大气外晕/内缘：必须在球面消失前基本退完。
  double get atmosphereKeep => _window(0.20, 0.72);

  /// 球体本身（含晨昏线/夜面/城市灯的权重）。
  double get globeKeep => _value;

  /// 国界/海岸叠加层与洲/洋标签。
  double get borderKeep => _window(0.45, 0.95);

  /// Bloom 与暗角：最后退。
  double get bloomKeep => _window(0.0, 0.45);

  /// 把 `spaceKeep` 映射到某个图层的「保留度」：`lo` 以下为 0、`hi` 以上为 1。
  ///
  /// `lo` 越大 = 越早退完（空间装饰 lo=0.50；大气 lo=0.20；bloom lo=0）。
  double _window(double lo, double hi) {
    final double t = ((_value - lo) / (hi - lo)).clamp(0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
  }
}
