import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'passport_tilt_platform_stub.dart'
    if (dart.library.io) 'passport_tilt_platform_io.dart';

/// 归一化倾斜量：`x` 左右、`y` 前后，范围 [-1, 1]。
@immutable
class PassportTilt {
  const PassportTilt({this.x = 0, this.y = 0, this.active = false});

  static const PassportTilt zero = PassportTilt();

  final double x;
  final double y;
  final bool active;

  @override
  bool operator ==(Object other) =>
      other is PassportTilt &&
      other.x == x &&
      other.y == y &&
      other.active == active;

  @override
  int get hashCode => Object.hash(x, y, active);

  @override
  String toString() => 'PassportTilt($x, $y, active: $active)';
}

/// 单次加速度计采样（含重力分量），单位 m/s²。
@immutable
class PassportAcceleration {
  const PassportAcceleration(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;
}

/// 把加速度计重力方向换算成与源项目 `DeviceOrientationEvent` beta/gamma
/// 等价的倾角，再做基线缓慢回正与 ±22° → [-1, 1] 归一化。
///
/// - `x`：左右倾角（向右倾为正）；
/// - `y`：前后倾角（顶部远离用户为负）；
/// - 基线按 0.985 / 0.015 缓慢跟随当前姿态，保持固定姿势时贴纸不会漂移。
class PassportTiltCalculator {
  static const double maxDegrees = 22;
  static const double baselineKeep = 0.985;
  static const double baselineFollow = 0.015;
  static const double minGravity = 0.5;

  double? _baselineRoll;
  double? _baselinePitch;

  void reset() {
    _baselineRoll = null;
    _baselinePitch = null;
  }

  PassportTilt add(PassportAcceleration sample) {
    final double gravity = math.sqrt(
      sample.x * sample.x + sample.y * sample.y + sample.z * sample.z,
    );
    if (!gravity.isFinite || gravity < minGravity) {
      return PassportTilt.zero;
    }
    final double roll = _degrees(
      math.atan2(
        -sample.x,
        math.sqrt(sample.y * sample.y + sample.z * sample.z),
      ),
    );
    final double pitch = _degrees(math.atan2(-sample.z, sample.y));
    final double? baseRoll = _baselineRoll;
    final double? basePitch = _baselinePitch;
    if (baseRoll == null || basePitch == null) {
      _baselineRoll = roll;
      _baselinePitch = pitch;
    } else {
      _baselineRoll = baseRoll * baselineKeep + roll * baselineFollow;
      _baselinePitch = basePitch * baselineKeep + pitch * baselineFollow;
    }
    final double nx = ((roll - _baselineRoll!) / maxDegrees).clamp(-1.0, 1.0);
    final double ny = ((pitch - _baselinePitch!) / maxDegrees).clamp(-1.0, 1.0);
    return PassportTilt(x: nx, y: ny, active: true);
  }

  static double _degrees(double radians) => radians * 180 / math.pi;
}

typedef PassportAccelerationSource = Stream<PassportAcceleration> Function();

/// 成就页共享的倾斜源：所有贴纸订阅同一份加速度计流，最后一个释放时断开。
///
/// 测试可替换 [instance] 并注入 [source]；桌面平台与 `flutter test` 默认不订阅。
class PassportTiltSensor {
  PassportTiltSensor({PassportAccelerationSource? source}) : _source = source;

  static PassportTiltSensor instance = PassportTiltSensor();

  final PassportAccelerationSource? _source;
  final ValueNotifier<PassportTilt> tilt = ValueNotifier<PassportTilt>(
    PassportTilt.zero,
  );
  final PassportTiltCalculator _calculator = PassportTiltCalculator();
  StreamSubscription<PassportAcceleration>? _subscription;
  int _retainCount = 0;

  void retain() {
    _retainCount += 1;
    if (_retainCount == 1) _attach();
  }

  void release() {
    if (_retainCount <= 0) return;
    _retainCount -= 1;
    if (_retainCount == 0) _detach();
  }

  void _attach() {
    final PassportAccelerationSource? source = _source ?? _defaultSource;
    if (source == null) return;
    _calculator.reset();
    try {
      _subscription = source().listen(
        _onSample,
        onError: (Object _) {},
        cancelOnError: false,
      );
    } on Object {
      _subscription = null;
    }
  }

  void _onSample(PassportAcceleration sample) {
    tilt.value = _calculator.add(sample);
  }

  void _detach() {
    _subscription?.cancel();
    _subscription = null;
    _calculator.reset();
    tilt.value = PassportTilt.zero;
  }

  PassportAccelerationSource? get _defaultSource {
    if (isFlutterTestEnvironment) return null;
    if (!kIsWeb &&
        defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return null;
    }
    return () =>
        accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).map(
          (AccelerometerEvent event) =>
              PassportAcceleration(event.x, event.y, event.z),
        );
  }
}
