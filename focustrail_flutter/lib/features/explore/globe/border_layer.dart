import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'globe_controller.dart';
import 'globe_projection.dart';
import 'globe_timeline.dart';

/// NE 50m 国界 / 海岸线几何（`assets/globe/borders_ne50m.bin`，A5 烘焙）。
///
/// 加载时把量化的经纬度转成球面单位向量（半径 [radius]），逐帧只做投影与遮挡判定。
/// 数据来源与合规处理（台湾并入中国）见 `tools/bake_globe_borders.py`。
class BorderGeometry {
  BorderGeometry._(this.borders, this.coastlines);

  /// 单位球上的点（已乘 [radius]）。每个 polyline 是一条连续折线。
  final List<Float32List> borders;
  final List<Float32List> coastlines;

  /// 参考 `vectorBorders.ts`：线贴在 1.0046R 的球壳上，避免与地表 z-fighting。
  static const double radius = 1.0046;

  static BorderGeometry? _cache;

  static Future<BorderGeometry> load() async {
    final cached = _cache;
    if (cached != null) return cached;
    final ByteData data = await rootBundle.load(
      'assets/globe/borders_ne50m.bin',
    );
    final geometry = BorderGeometry.decode(data);
    _cache = geometry;
    return geometry;
  }

  /// 解析二进制资产（格式见 `tools/bake_globe_borders.py` 头注释）。
  static BorderGeometry decode(ByteData data) {
    final Uint8List bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final ByteData view = ByteData.sublistView(bytes);
    var offset = 0;
    final magic = String.fromCharCodes(bytes.sublist(0, 4));
    if (magic != 'FTB1') {
      throw const FormatException('borders asset: bad magic');
    }
    offset += 4;
    final int version = view.getUint16(offset, Endian.little);
    if (version != 1) {
      throw FormatException('borders asset: unsupported version $version');
    }
    offset += 4; // version + reserved
    final int borderCount = view.getUint32(offset, Endian.little);
    offset += 4;
    final int coastCount = view.getUint32(offset, Endian.little);
    offset += 4;

    (List<Float32List>, int) readPolylines(int count, int start) {
      final List<Float32List> result = <Float32List>[];
      var cursor = start;
      for (var i = 0; i < count; i++) {
        final int points = view.getUint32(cursor, Endian.little);
        cursor += 4;
        final Float32List xyz = Float32List(points * 3);
        for (var p = 0; p < points; p++) {
          final int lonQ = view.getUint16(cursor, Endian.little);
          final int latQ = view.getUint16(cursor + 2, Endian.little);
          cursor += 4;
          final double lon = lonQ / 65535.0 * 360.0 - 180.0;
          final double lat = latQ / 65535.0 * 180.0 - 90.0;
          final double phi = (90.0 - lat) * math.pi / 180.0;
          final double theta = (lon + 180.0) * math.pi / 180.0;
          final int base = p * 3;
          xyz[base] = -radius * math.sin(phi) * math.cos(theta);
          xyz[base + 1] = radius * math.cos(phi);
          xyz[base + 2] = radius * math.sin(phi) * math.sin(theta);
        }
        result.add(xyz);
      }
      return (result, cursor);
    }

    final (List<Float32List> borders, int afterBorders) = readPolylines(
      borderCount,
      offset,
    );
    final (List<Float32List> coasts, _) = readPolylines(
      coastCount,
      afterBorders,
    );
    return BorderGeometry._(borders, coasts);
  }

  /// 参考 `LineBasicMaterial`：国界白 0.34、海岸白 0.24。
  static const Color borderColor = Color(0x57FFFFFF);
  static const Color coastColor = Color(0x3DFFFFFF);
}

/// 球面国界 / 海岸线绘制：贴地折线 + 背半球剔除。
class BorderShellPainter extends CustomPainter {
  BorderShellPainter({
    required this.geometry,
    required this.camera,
    this.opacity = 1.0,
  });

  final BorderGeometry geometry;
  final GlobeCamera camera;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    globeTimelineStart('globe.paint.borders');
    try {
      if (opacity <= 0.01) return;
      final projection = GlobeProjection(camera: camera, size: size);
      final Vec3 forward = projection.forward;
      _paintLines(
        canvas,
        projection,
        forward,
        geometry.coastlines,
        BorderGeometry.coastColor,
      );
      _paintLines(
        canvas,
        projection,
        forward,
        geometry.borders,
        BorderGeometry.borderColor,
      );
    } finally {
      globeTimelineFinish();
    }
  }

  void _paintLines(
    Canvas canvas,
    GlobeProjection projection,
    Vec3 forward,
    List<Float32List> lines,
    Color color,
  ) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true
      ..color = color.withValues(alpha: color.a * opacity);

    final Path path = Path();
    for (final Float32List xyz in lines) {
      final int count = xyz.length ~/ 3;
      var drawing = false;
      for (var i = 0; i < count; i++) {
        final int base = i * 3;
        final double x = xyz[base];
        final double y = xyz[base + 1];
        final double z = xyz[base + 2];
        // 背半球（含球缘外侧）剔除：与地表着色器的球缘判定同量级。
        final double facing = x * forward.x + y * forward.y + z * forward.z;
        if (facing <= 0.02) {
          drawing = false;
          continue;
        }
        // 透视投影：用向量差而不是单轴缩放，避免极点拉伸。
        final Offset? projected = projection.project(Vec3(x, y, z));
        if (projected == null) {
          drawing = false;
          continue;
        }
        if (!drawing) {
          path.moveTo(projected.dx, projected.dy);
          drawing = true;
        } else {
          path.lineTo(projected.dx, projected.dy);
        }
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(BorderShellPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.opacity != opacity ||
      oldDelegate.geometry != geometry;
}
