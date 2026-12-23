import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'globe_controller.dart';

/// 透视投影工具：把世界坐标（球半径 1 为地表）投到屏幕，并给出球体遮挡判定。
///
/// 相机位于 `forward * distance` 看向原点，与参考 Three.js PerspectiveCamera
/// （FOV 为垂直 FOV）一致：焦点 `focal = height/2 / tan(fov/2)`。
class GlobeProjection {
  GlobeProjection({required this.camera, required this.size});

  final GlobeCamera camera;
  final Size size;

  late final Vec3 forward = camera.forward;
  late final Vec3 right = camera.right;
  late final Vec3 up = camera.up;

  Offset get center => Offset(size.width * 0.5, size.height * 0.5);

  /// 像素焦距（垂直方向）。
  double get focal =>
      size.height * 0.5 / math.tan(camera.fov * math.pi / 360.0);

  Vec3 get eye => forward * camera.distance;

  /// 透视屏幕坐标；点在相机背后返回 null。
  Offset? project(Vec3 p) {
    final v = p - eye;
    final depth = -v.dot(forward);
    if (depth <= 0.02) return null;
    final k = focal / depth;
    return Offset(
      size.width * 0.5 + v.dot(right) * k,
      size.height * 0.5 - v.dot(up) * k,
    );
  }

  /// 点所在深度的像素缩放（1 球半径 ≈ 该值像素）。
  double scaleAt(Vec3 p) {
    final depth = camera.distance - p.dot(forward);
    return depth <= 0.02 ? 0.0 : focal / depth;
  }

  /// 相机到点方向与到球心方向的夹角余弦（用于屏幕外剔除）。
  double facing(Vec3 dir) => dir.normalized().dot(forward);

  /// 射线是否在到达 [p] 之前穿过单位球（被地球遮挡）。
  ///
  /// 点在地表以上（如极光、行星带）也可用；返回 true 表示应被球体挡住。
  bool occludedByEarth(Vec3 p) {
    final v = p - eye;
    final a = v.dot(v);
    if (a < 1e-9) return false;
    final b = 2 * v.dot(eye); // |eye + t*v|^2 = 1
    final c = eye.dot(eye) - 1.0;
    final disc = b * b - 4 * a * c;
    if (disc <= 0) return false;
    final sq = math.sqrt(disc);
    final tNear = (-b - sq) / (2 * a);
    final tFar = (-b + sq) / (2 * a);
    // 点在球外时，t∈(0,1) 穿过球体即被遮挡；点在球内（理论上不出现）不遮挡。
    return tNear > 1e-4 && tFar < 1.0 - 1e-4;
  }

  /// 透视射线与单位球求交；与 `earth_cinematic.frag` 的 A1 求交完全同式。
  ///
  /// 返回射线方向、交点与球面法线（= 单位化交点）。点在球盘外返回 null。
  ({Vec3 dir, Vec3 point, Vec3 normal})? rayForPixel(Offset pixel) {
    final double f = focal;
    final double x = (pixel.dx - center.dx) / f;
    final double y = -(pixel.dy - center.dy) / f;
    final Vec3 dir = (right * x + up * y - forward).normalized();
    final double d = camera.distance;
    final double cosA = -dir.dot(forward);
    final double disc = d * d * cosA * cosA - (d * d - 1.0);
    if (disc < 0) return null;
    final double t = d * cosA - math.sqrt(disc);
    if (t <= 0) return null;
    final Vec3 hit = eye + dir * t;
    return (dir: dir, point: hit, normal: hit.normalized());
  }

  /// 参考 `computeEarthShadow`：返回 (shadowFactor, penumbraRefraction)。
  static ({double shadow, double refract}) earthShadow(
    Vec3 world,
    Vec3 sunDir, {
    double planetRadius = 1.0,
  }) {
    final l = sunDir.normalized();
    final proj = world.dot(l);
    if (proj >= 0) return (shadow: 1.0, refract: 0.0);
    final distToAxis = (world - l * proj).length;
    final coneExpand = (-proj) * 0.018;
    final umbraEdge = planetRadius * 0.965 + coneExpand * 0.4;
    final penumbraEdge = planetRadius * 1.075 + coneExpand;
    final shadow = smoothstep(umbraEdge, penumbraEdge, distToAxis);
    final lip = math.exp(
      -math
          .pow(
            (distToAxis - (umbraEdge + penumbraEdge) * 0.5) /
                (planetRadius * 0.045),
            2,
          )
          .toDouble(),
    );
    return (shadow: shadow, refract: lip * (1.0 - shadow * 0.65));
  }
}

double clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

double smoothstep(double edge0, double edge1, double x) {
  if (edge0 == edge1) return x < edge0 ? 0 : 1;
  final t = clamp01((x - edge0) / (edge1 - edge0));
  return t * t * (3 - 2 * t);
}

double mix(double a, double b, double t) => a + (b - a) * t;

/// 确定性整数哈希（不依赖 Random，便于多帧稳定）。
double hash01(int n) {
  var x = n & 0x7fffffff;
  x = (x ^ 61) ^ (x >> 16);
  x = x + (x << 3);
  x = x ^ (x >> 4);
  x = x * 0x27d4eb2d;
  x = x ^ (x >> 15);
  return (x & 0xffffff) / 0xffffff;
}

/// 1D 平滑值噪声，`x` 可为任意实数，周期由 caller 控制。
double valueNoise1D(double x, int seed) {
  final i = x.floor();
  final f = x - i;
  final u = f * f * (3 - 2 * f);
  final a = hash01(i * 374761 + seed * 668265);
  final b = hash01((i + 1) * 374761 + seed * 668265);
  return mix(a, b, u);
}

/// 2D 平滑值噪声（域扭曲、帘幕细射线用）。
double valueNoise2D(double x, double y, int seed) {
  final xi = x.floor();
  final yi = y.floor();
  final fx = x - xi;
  final fy = y - yi;
  final ux = fx * fx * (3 - 2 * fx);
  final uy = fy * fy * (3 - 2 * fy);
  double h(int i, int j) => hash01(i * 374761 + j * 668265 + seed * 2654435);
  final a = h(xi, yi);
  final b = h(xi + 1, yi);
  final c = h(xi, yi + 1);
  final d = h(xi + 1, yi + 1);
  return mix(mix(a, b, ux), mix(c, d, ux), uy);
}
