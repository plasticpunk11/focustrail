import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:flutter/foundation.dart';

import 'cinematic_tokens.dart';

/// 球面三维向量（纯值类型，避免依赖 vector_math 引入新包）。
class Vec3 {
  const Vec3(this.x, this.y, this.z);
  final double x, y, z;

  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);
  Vec3 operator *(double s) => Vec3(x * s, y * s, z * s);

  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;

  double get length => math.sqrt(x * x + y * y + z * z);

  /// Three.js `Euler(x, y, z, 'XYZ')` 的旋转矩阵（列主序 te[0..10]），
  /// 与 `Matrix4.makeRotationFromEuler` 逐项一致，供极光/行星带组朝向复用。
  static Vec3 applyEulerXyz(Vec3 v, double rx, double ry, double rz) {
    final a = math.cos(rx), b = math.sin(rx);
    final c = math.cos(ry), d = math.sin(ry);
    final e = math.cos(rz), f = math.sin(rz);
    final m00 = c * e, m01 = -c * f, m02 = d;
    final m10 = a * f + b * e * d, m11 = a * e - b * f * d, m12 = -b * c;
    final m20 = b * f - a * e * d, m21 = b * e + a * f * d, m22 = a * c;
    return Vec3(
      m00 * v.x + m01 * v.y + m02 * v.z,
      m10 * v.x + m11 * v.y + m12 * v.z,
      m20 * v.x + m21 * v.y + m22 * v.z,
    );
  }

  Vec3 normalized() {
    final l = length;
    return l > 1e-8 ? Vec3(x / l, y / l, z / l) : const Vec3(0, 0, 1);
  }

  static Vec3 cross(Vec3 a, Vec3 b) =>
      Vec3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x);
}

/// 参考项目 `lightingMode`：day 无晨昏线、fusion 昼夜融合（默认）、night 全夜。
enum GlobeLightingMode { day, fusion, night }

/// 相机与球面几何（与参考 textureBuilder.ts:263-277、GlobeViewport.tsx:376 同坐标系）。
class GlobeCamera {
  const GlobeCamera({
    this.lat = CinematicGlobeTokens.cameraLat,
    this.lon = CinematicGlobeTokens.cameraLon,
    this.distance = CinematicGlobeTokens.cameraDistance,
    this.fov = CinematicGlobeTokens.cameraFov,
    this.sunLat = CinematicGlobeTokens.sunLat,
    this.sunAngle = CinematicGlobeTokens.sunAngle,
  });

  final double lat;
  final double lon;
  final double distance;
  final double fov;
  final double sunLat;
  final double sunAngle;

  static const Vec3 worldUp = Vec3(0, 1, 0);

  /// 与参考 latLonToVec3 完全一致：phi=90-lat, theta=lon+180。
  static Vec3 latLonToVec3(double lat, double lon, [double radius = 1.0]) {
    final phi = (90.0 - lat) * math.pi / 180.0;
    final theta = (lon + 180.0) * math.pi / 180.0;
    return Vec3(
      -radius * math.sin(phi) * math.cos(theta),
      radius * math.cos(phi),
      radius * math.sin(phi) * math.sin(theta),
    );
  }

  /// 相机位置方向（球心 → 相机），即 view-space +Z。
  Vec3 get forward => latLonToVec3(lat, lon).normalized();

  /// 屏幕右方向（东向），与 Three.js OrbitControls 的 right 一致。
  Vec3 get right => Vec3.cross(worldUp, forward).normalized();

  /// 屏幕上方向（北向）。
  Vec3 get up => Vec3.cross(forward, right).normalized();

  Vec3 get sunDirection => latLonToVec3(sunLat, sunAngle).normalized();

  /// 透视投影下的球半径（px）：R = (h/2) * tan(asin(1/d)) / tan(fov/2)。
  double screenRadius(Size size) {
    final d = math.max(1.001, distance);
    final alpha = math.asin(1.0 / d);
    return (size.height * 0.5) *
        math.tan(alpha) /
        math.tan(fov * math.pi / 360.0);
  }

  /// 屏幕点 → 球面经纬度（用于 B4 点位命中与 tooltip）。
  ///
  /// A1：与片元着色器一致，按透视射线-球求交反算，不再把屏幕 p 当球面法线。
  ({double lat, double lon})? unproject(
    Offset point,
    Size size, {
    Offset? center,
    double? radius,
  }) {
    final c = center ?? Offset(size.width * 0.5, size.height * 0.5);
    final r = radius ?? screenRadius(size);
    final d = math.max(1.001, distance);
    if (r <= 0) return null;
    // R = focal * tan(asin(1/d)) = focal / sqrt(d²-1)
    final focal = r * math.sqrt(d * d - 1.0);
    final x = (point.dx - c.dx) / focal;
    final y = -(point.dy - c.dy) / focal;
    final dir = (right * x + up * y - forward).normalized();
    final cosA = -dir.dot(forward);
    final disc = d * d * cosA * cosA - (d * d - 1.0);
    if (disc < 0) return null;
    final t = d * cosA - math.sqrt(disc);
    if (t <= 0) return null;
    final n = (forward * d + dir * t).normalized();
    return (
      lat: math.asin(n.y.clamp(-1.0, 1.0)) * 180.0 / math.pi,
      lon: math.atan2(-n.z, n.x) * 180.0 / math.pi,
    );
  }

  GlobeCamera copyWith({
    double? lat,
    double? lon,
    double? distance,
    double? fov,
    double? sunLat,
    double? sunAngle,
  }) {
    return GlobeCamera(
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      distance: distance ?? this.distance,
      fov: fov ?? this.fov,
      sunLat: sunLat ?? this.sunLat,
      sunAngle: sunAngle ?? this.sunAngle,
    );
  }
}

/// 球体旋转、惯性、自动旋转与缩放状态。
///
/// 通知分级（P07/P08/P12，第一性原理计划 1.2）：
/// - **位姿**（拖动/惯性/自转/缩放引起的 `GlobeCamera` 变化）只发到 [pose]，
///   渲染层（`SceneView` 相机、标签层、Pin 层）直接监听它，不经过
///   `ChangeNotifier`，因此**不会**让任何 widget 重建；
/// - `ChangeNotifier` 只承载「状态性」变化（太阳预设等 QA 切换），
///   壳层等语义监听者挂在它上面。
class GlobeController extends ChangeNotifier {
  GlobeController({GlobeCamera? camera, this.autoRotate = false})
    : _pose = ValueNotifier<GlobeCamera>(camera ?? const GlobeCamera());

  final ValueNotifier<GlobeCamera> _pose;
  final ValueNotifier<int> _interaction = ValueNotifier<int>(0);
  bool autoRotate;
  double _velLat = 0;
  double _velLon = 0;
  bool _dragging = false;
  Offset? _lastPointer;

  /// 相机位姿（每帧可变）：独立 `ValueListenable`，只通知渲染层。
  ValueListenable<GlobeCamera> get pose => _pose;

  /// 3.2：交互输入信号（拖动/缩放/滚轮，每次输入 +1）。
  ///
  /// 只给「交互期动态分辨率」用：视图层据此在交互期临时降低内部渲染
  /// 比例、停手后恢复；不驱动 widget 重建（壳层不监听它）。
  ValueListenable<int> get interaction => _interaction;

  GlobeCamera get camera => _pose.value;
  bool get isDragging => _dragging;

  /// 是否仍在推进姿势（惯性未衰减或自动旋转中）。按需渲染据此保持出帧。
  bool get isAnimating =>
      _velLon.abs() > 0.01 || _velLat.abs() > 0.01 || autoRotate;

  /// 与 2D Mercator 一致：纬度夹 ±82，避免极点附近交接中心跳变。
  static const double _maxLat = 82.0;

  void startDrag(Offset point) {
    _dragging = true;
    _lastPointer = point;
    _velLat = 0;
    _velLon = 0;
    _noteInteraction();
  }

  void updateDrag(Offset point, double radiusPx) {
    if (!_dragging || _lastPointer == null || radiusPx <= 0) return;
    final dx = point.dx - _lastPointer!.dx;
    final dy = point.dy - _lastPointer!.dy;
    _lastPointer = point;
    final degPerPx = 90.0 / radiusPx;
    final dLon = -dx * degPerPx;
    final dLat = dy * degPerPx;
    _velLon = dLon;
    _velLat = dLat;
    _pose.value = camera.copyWith(
      lat: (camera.lat + dLat).clamp(-_maxLat, _maxLat),
      lon: _wrapLon(camera.lon + dLon),
    );
    _noteInteraction();
  }

  void endDrag() {
    _dragging = false;
    _lastPointer = null;
  }

  /// 外部直接设定位姿（交接状态机进入地球态时用），不触发惯性。
  void setPose({double? lat, double? lon, double? distance}) {
    _velLat = 0;
    _velLon = 0;
    _pose.value = camera.copyWith(
      lat: (lat ?? camera.lat).clamp(-_maxLat, _maxLat),
      lon: _wrapLon(lon ?? camera.lon),
      distance: (distance ?? camera.distance).clamp(
        CinematicGlobeTokens.minCameraDistance,
        CinematicGlobeTokens.maxCameraDistance,
      ),
    );
  }

  /// QA/对拍用：更新太阳方向，不触发惯性（POC 状态切换复用）。
  void setSun({double? sunAngle, double? sunLat}) {
    _pose.value = camera.copyWith(sunAngle: sunAngle, sunLat: sunLat);
    // 太阳预设是低频 QA 切换：同时走 ChangeNotifier，兼容既有监听者。
    notifyListeners();
  }

  void zoom(double factor) {
    final d = (camera.distance * factor).clamp(
      CinematicGlobeTokens.minCameraDistance,
      CinematicGlobeTokens.maxCameraDistance,
    );
    _pose.value = camera.copyWith(distance: d);
    _noteInteraction();
  }

  /// 3.2：交互输入（拖动/缩放/滚轮）→ 交互期动态分辨率信号。
  void _noteInteraction() {
    _interaction.value = _interaction.value + 1;
  }

  /// 每帧推进惯性/自动旋转；无动画时不要调用（静置 0 fps）。
  void tick(double dt) {
    if (_dragging) return;
    if (_velLon.abs() > 0.01 || _velLat.abs() > 0.01) {
      final decay = math.exp(-4.5 * dt);
      _pose.value = camera.copyWith(
        lat: (camera.lat + _velLat * dt * 60).clamp(-_maxLat, _maxLat),
        lon: _wrapLon(camera.lon + _velLon * dt * 60),
      );
      _velLat *= decay;
      _velLon *= decay;
    } else if (autoRotate) {
      // OrbitControls autoRotateSpeed=0.28 ≈ 1.68°/s
      _pose.value = camera.copyWith(lon: _wrapLon(camera.lon - 1.68 * dt));
    }
  }

  @override
  void dispose() {
    _pose.dispose();
    _interaction.dispose();
    super.dispose();
  }

  static double _wrapLon(double lon) =>
      ((lon + 180.0) % 360.0 + 360.0) % 360.0 - 180.0;
}
