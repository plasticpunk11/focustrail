import 'package:flutter/widgets.dart';

import 'globe_controller.dart';
import 'globe_projection.dart';
import 'globe_timeline.dart';

/// 大洲 / 大洋标签锚点（A5 默认视野信息层）。
///
/// 只做默认全球态的轻量文字标注，不引入气泡、锚点或卡片；
/// 文案由调用方按当前语言传入（`lib/l10n`），本层不写死语言。
@immutable
class GlobeLabelAnchor {
  const GlobeLabelAnchor({
    required this.id,
    required this.lat,
    required this.lon,
    this.major = true,
  });

  final String id;
  final double lat;
  final double lon;

  /// 大洲为 true（字重更大），大洋为 false。
  final bool major;
}

/// 默认视野可见的锚点：亚洲/欧洲/非洲/南北美/大洋洲/南极 + 三大洋。
const List<GlobeLabelAnchor> kGlobeLabelAnchors = <GlobeLabelAnchor>[
  GlobeLabelAnchor(id: 'asia', lat: 33.0, lon: 96.0),
  GlobeLabelAnchor(id: 'europe', lat: 53.0, lon: 20.0),
  GlobeLabelAnchor(id: 'africa', lat: 3.0, lon: 20.0),
  GlobeLabelAnchor(id: 'northAmerica', lat: 45.0, lon: -100.0),
  GlobeLabelAnchor(id: 'southAmerica', lat: -16.0, lon: -60.0),
  GlobeLabelAnchor(id: 'oceania', lat: -25.0, lon: 134.0),
  GlobeLabelAnchor(id: 'antarctica', lat: -78.0, lon: 30.0),
  GlobeLabelAnchor(id: 'pacific', lat: 2.0, lon: -158.0, major: false),
  GlobeLabelAnchor(id: 'atlantic', lat: 18.0, lon: -35.0, major: false),
  GlobeLabelAnchor(id: 'indian', lat: -18.0, lon: 80.0, major: false),
];

/// 球面文字标签层：背面/球缘外自动隐藏，随地球一起淡出。
class GlobeLabelsPainter extends CustomPainter {
  GlobeLabelsPainter({
    required this.camera,
    required this.labels,
    this.opacity = 1.0,
    this.textScaler = 1.0,
  });

  final GlobeCamera camera;

  /// id → 当前语言文案；缺失的 id 不绘制。
  final Map<String, String> labels;
  final double opacity;
  final double textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.labels');
    try {
      if (opacity <= 0.01 || labels.isEmpty) return;
      final projection = GlobeProjection(camera: camera, size: size);
      final Vec3 forward = projection.forward;
      final double base = size.width < 600 ? 10.0 : 11.0;
      // 标签必须落在球盘内（球缘附近经度压缩，投影点会跑到轮廓外）。
      final double discRadius = camera.screenRadius(size) * 0.96;
      final Offset center = projection.center;
      for (final GlobeLabelAnchor anchor in kGlobeLabelAnchors) {
        final String? text = labels[anchor.id];
        if (text == null || text.isEmpty) continue;
        final Vec3 dir = GlobeCamera.latLonToVec3(anchor.lat, anchor.lon);
        final double facing = dir.dot(forward);
        if (facing <= 0.18) continue;
        final Offset? point = projection.project(dir);
        if (point == null) continue;
        if ((point - center).distance > discRadius) continue;
        if (point.dx < 8 ||
            point.dy < 8 ||
            point.dx > size.width - 8 ||
            point.dy > size.height - 8) {
          continue;
        }
        final double edgeFade = smoothstep(0.12, 0.32, facing);
        final double alpha = opacity * edgeFade * (anchor.major ? 0.72 : 0.52);
        if (alpha <= 0.01) continue;
        final TextPainter painter = GlobeLabelTextCache.obtain(
          text: text,
          fontSize: base * textScaler,
          major: anchor.major,
          alpha: alpha,
        );
        painter.paint(
          canvas,
          Offset(point.dx - painter.width / 2, point.dy - painter.height / 2),
        );
      }
    } finally {
      globeTimelineFinish();
    }
  }

  @override
  bool shouldRepaint(GlobeLabelsPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.opacity != opacity ||
      oldDelegate.textScaler != textScaler ||
      oldDelegate.labels != labels;
}

/// 标签排版缓存（1.2）：同一段文案 + 字号 + 字重 + 透明度分档只 layout 一次，
/// 之后每帧直接 `paint` 已排好的 [TextPainter]。
///
/// 透明度按 1/32 量化：球盘内正对的标签 `edgeFade` 恒为 1，命中同一缓存项；
/// 只在球缘淡出带 (facing 0.18–0.32) 才会换档，肉眼不可分辨。
class GlobeLabelTextCache {
  GlobeLabelTextCache._();

  static final Map<(String, double, bool, int), TextPainter> _painters =
      <(String, double, bool, int), TextPainter>{};
  static const int _maxEntries = 320;

  static TextPainter obtain({
    required String text,
    required double fontSize,
    required bool major,
    required double alpha,
  }) {
    final int alphaQ = (alpha.clamp(0.0, 1.0) * 32).round();
    final (String, double, bool, int) key = (text, fontSize, major, alphaQ);
    final TextPainter? cached = _painters[key];
    if (cached != null) return cached;
    if (_painters.length >= _maxEntries) {
      for (final TextPainter painter in _painters.values) {
        painter.dispose();
      }
      _painters.clear();
    }
    final double quantized = alphaQ / 32;
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: major ? FontWeight.w600 : FontWeight.w500,
          letterSpacing: major ? 2.6 : 2.2,
          color: const Color(0xFFFFFFFF).withValues(alpha: quantized),
          shadows: <Shadow>[
            Shadow(
              color: const Color(
                0xFF000000,
              ).withValues(alpha: quantized * 0.85),
              blurRadius: 8,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    _painters[key] = painter;
    return painter;
  }

  /// 清空缓存（测试/语言切换时可主动释放）。
  @visibleForTesting
  static void clear() {
    for (final TextPainter painter in _painters.values) {
      painter.dispose();
    }
    _painters.clear();
  }
}

/// 供状态机/测试复用的球面朝向判定。
bool globeLabelFacing(GlobeCamera camera, GlobeLabelAnchor anchor) =>
    GlobeCamera.latLonToVec3(anchor.lat, anchor.lon).dot(camera.forward) > 0.18;

/// 大洲/大洋标签的 Flutter 覆盖层。
///
/// 3D 引擎只负责球面/星空；标签始终在图元之上、Pin 卡之下，跟随相机
/// 重投影。`flutter_scene` 路径由 `GlobeSceneEngineView` 叠在 `SceneView`
/// 上方。
class GlobeLabelLayer extends StatelessWidget {
  const GlobeLabelLayer({
    super.key,
    required this.controller,
    required this.labels,
    this.opacity = 1.0,
    this.textScaler = 1.0,
  });

  final GlobeController controller;

  /// id → 当前语言文案；缺失的 id 不绘制。
  final Map<String, String> labels;
  final double opacity;
  final double textScaler;

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty || opacity <= 0.01) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: ValueListenableBuilder<GlobeCamera>(
          valueListenable: controller.pose,
          builder: (BuildContext context, GlobeCamera camera, Widget? child) =>
              CustomPaint(
                painter: GlobeLabelsPainter(
                  camera: camera,
                  labels: labels,
                  opacity: opacity,
                  textScaler: textScaler,
                ),
                size: Size.infinite,
              ),
        ),
      ),
    );
  }
}
