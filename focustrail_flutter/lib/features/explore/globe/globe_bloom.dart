import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'aurora_layer.dart';
import 'cloud_layer.dart';
import 'globe_controller.dart';
import 'globe_renderer.dart';
import 'globe_timeline.dart';

/// A2 离屏 Bloom 近似：只把「自发光」通道（城市灯 / 极光地面反照 / 云顶底光）
/// 画进一个离屏层，经高斯模糊后以 `BlendMode.plus` 叠回场景。
///
/// 参考的 UnrealBloom 是全场景阈值 + 多级模糊；Flutter 无多 pass，这里采用
/// §2.1 允许的「只对发光层 bloom」降级，避免把整颗地球模糊成雾。
class GlobeBloomPainter extends CustomPainter {
  GlobeBloomPainter({
    required this.globe,
    required this.cloud,
    required this.camera,
    required this.timeSeconds,
    this.aurora,
    this.auroraEnabled = true,
    this.lightingMode = GlobeLightingMode.fusion,
    this.reducedMotion = false,
    this.sigma = 12.0,
  });

  final GlobeRenderer globe;
  final CloudRenderer cloud;

  /// A3：极光自发光通道（下缘 hot edge 触发 bloom）；为空时跳过。
  final AuroraRenderer? aurora;
  final GlobeCamera camera;
  final double timeSeconds;
  final bool auroraEnabled;
  final GlobeLightingMode lightingMode;
  final bool reducedMotion;
  final double sigma;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.bloom');
    try {
      final Rect rect = Offset.zero & size;
      final center = Offset(size.width * 0.5, size.height * 0.5);
      final layerPaint = Paint()
        ..blendMode = BlendMode.plus
        ..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
      canvas.saveLayer(rect, layerPaint);

      final globeGlow = globe.buildShader(
        size: size,
        center: center,
        camera: camera,
        timeSeconds: timeSeconds,
        auroraEnabled: auroraEnabled,
        glowOnly: true,
      );
      canvas.drawCircle(
        center,
        camera.screenRadius(size),
        Paint()..shader = globeGlow,
      );

      final cloudGlow = cloud.buildShader(
        size: size,
        center: center,
        camera: camera,
        timeSeconds: timeSeconds,
        auroraEnabled: auroraEnabled,
        glowOnly: true,
        opacity: 0.9,
        lightingMode: lightingMode,
      );
      canvas.drawRect(rect, Paint()..shader = cloudGlow);

      // A3：极光下缘 hot edge + 绿色帘幕的辉光（参考 UnrealBloom 阈值 0.90 的近似）
      final auroraGlow = aurora;
      if (auroraGlow != null && auroraEnabled) {
        final shader = auroraGlow.buildShader(
          size: size,
          center: center,
          camera: camera,
          timeSeconds: timeSeconds,
          lightingMode: lightingMode,
          glowOnly: true,
          animated: !reducedMotion,
        );
        canvas.drawRect(rect, Paint()..shader = shader);
      }

      canvas.restore();
    } finally {
      globeTimelineFinish();
    }
  }

  @override
  bool shouldRepaint(GlobeBloomPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.aurora != aurora ||
      oldDelegate.auroraEnabled != auroraEnabled ||
      oldDelegate.lightingMode != lightingMode ||
      oldDelegate.reducedMotion != reducedMotion ||
      oldDelegate.sigma != sigma;
}
