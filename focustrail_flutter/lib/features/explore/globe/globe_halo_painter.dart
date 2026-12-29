import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'cinematic_tokens.dart';
import 'globe_controller.dart';
import 'globe_projection.dart';
import 'globe_timeline.dart';

/// 双层大气外晕的 Flutter 近似（球面内缘已在 earth_cinematic.frag 内完成）。
///
/// 参考 shaders.ts:852-991 的外晕是 BackSide 加色 `pow(rim,4.2)`；标准
/// FragmentProgram 无多 pass / 无 Bloom，这里用径向渐变加色在球缘外侧逼近。
class AtmosphereHaloPainter extends CustomPainter {
  AtmosphereHaloPainter({
    required this.camera,
    required this.timeSeconds,
    this.opacity = 1.0,
  });

  final GlobeCamera camera;
  final double timeSeconds;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.atmosphere_halo');
    try {
      if (opacity <= 0.01) return;
      final projection = GlobeProjection(camera: camera, size: size);
      final Offset c = projection.center;
      final double r = camera.screenRadius(size);
      final Color inner = CinematicGlobeTokens.hexColor(
        CinematicGlobeTokens.moodAtmosphereInner,
      );
      final Color outer = CinematicGlobeTokens.hexColor(
        CinematicGlobeTokens.moodAtmosphereOuter,
      );
      final Color twilight = CinematicGlobeTokens.hexColor(
        CinematicGlobeTokens.moodAtmosphereTwilight,
      );
      final double strength =
          CinematicGlobeTokens.moodAtmosphereStrength * opacity;

      // 内缘：贴合球面的一圈蓝青，模拟 Fresnel 内缘加色。
      final double rInner = r * 1.06;
      canvas.drawCircle(
        c,
        rInner,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(
            c,
            rInner,
            <Color>[
              inner.withValues(alpha: 0),
              inner.withValues(alpha: 0.10 * strength),
              inner.withValues(alpha: 0.20 * strength),
              inner.withValues(alpha: 0),
            ],
            <double>[0.0, r / rInner * 0.985, r / rInner * 1.01, 1.0],
          ),
      );

      // 外晕：更宽的钴蓝雾气，快速衰减，避免在浅色 GoMap 上残留。
      final double rOuter = r * 1.26;
      canvas.drawCircle(
        c,
        rOuter,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(
            c,
            rOuter,
            <Color>[
              outer.withValues(alpha: 0),
              outer.withValues(alpha: 0),
              outer.withValues(alpha: 0.045 * strength),
              outer.withValues(alpha: 0.02 * strength),
              outer.withValues(alpha: 0),
            ],
            <double>[
              0.0,
              r / rOuter,
              r / rOuter * 1.10,
              r / rOuter * 1.35 > 1 ? 1.0 : r / rOuter * 1.35,
              1.0,
            ],
          ),
      );

      // 晨昏侧暖边：在太阳方向一侧叠一层极淡金橙。
      final Vec3 sun = camera.sunDirection;
      final Offset? sunP = projection.project(sun * 1.02);
      if (sunP != null) {
        final double rimW = r * 0.09;
        canvas.drawCircle(
          sunP,
          rimW,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = ui.Gradient.radial(sunP, rimW, <Color>[
              twilight.withValues(alpha: 0.10 * strength),
              twilight.withValues(alpha: 0),
            ]),
        );
      }
    } finally {
      globeTimelineFinish();
    }
  }

  @override
  bool shouldRepaint(AtmosphereHaloPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.timeSeconds != timeSeconds ||
      oldDelegate.opacity != opacity;
}

/// 暗角（对应参考 VignettePostShader，darkness 0.18）。
class VignettePainter extends CustomPainter {
  VignettePainter({this.opacity = 1.0});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.vignette');
    try {
      if (opacity <= 0.01) return;
      final double darkness =
          CinematicGlobeTokens.moodVignetteDarkness * opacity;
      final Rect rect = Offset.zero & size;
      final double radius =
          math.sqrt(size.width * size.width + size.height * size.height) * 0.5;
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(
            size.center(Offset.zero),
            radius,
            <Color>[
              const Color(0x00000000),
              const Color(0x00000000),
              Color.fromRGBO(0, 0, 0, darkness),
            ],
            <double>[0.0, 0.62, 1.0],
          ),
      );
    } finally {
      globeTimelineFinish();
    }
  }

  @override
  bool shouldRepaint(VignettePainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}
