import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// 解码 `assets/globe/borders_ne50m.bin`（格式见 `tools/bake_globe_borders.py`）。
(List<Float32List>, List<Float32List>) _decode(
  ByteData data, {
  double radius = 1.0046,
}) {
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
  final (List<Float32List> coasts, _) = readPolylines(coastCount, afterBorders);
  return (borders, coasts);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const double radius = 1.0046;

  group('borders asset', () {
    test('真实资产可解码，且线段贴在地表半径上', () async {
      final ByteData data = await rootBundle.load(
        'assets/globe/borders_ne50m.bin',
      );
      final (List<Float32List> borders, List<Float32List> coastlines) = _decode(
        data,
      );
      expect(borders.length, greaterThan(100));
      expect(coastlines.length, greaterThan(500));

      int points = 0;
      for (final Float32List line in <Float32List>[...borders, ...coastlines]) {
        expect(line.length % 3, 0);
        for (var i = 0; i < line.length; i += 3) {
          final double r = math.sqrt(
            line[i] * line[i] +
                line[i + 1] * line[i + 1] +
                line[i + 2] * line[i + 2],
          );
          expect(r, closeTo(radius, 1e-4));
          points++;
        }
      }
      expect(points, greaterThan(40000));
    });

    test('量化解码保持经度范围', () async {
      final ByteData data = await rootBundle.load(
        'assets/globe/borders_ne50m.bin',
      );
      final (List<Float32List> borders, _) = _decode(data);
      // 西经 -180 与东经 180 只差一个量化步长（360/65535 ≈ 0.0055°）。
      for (final Float32List line in borders) {
        for (var i = 0; i < line.length; i += 3) {
          final double lon = math.atan2(-line[i + 2], -line[i]) * 180 / math.pi;
          expect(lon, inInclusiveRange(-180.01, 180.01));
        }
      }
    });

    test('坏 magic 抛 FormatException', () {
      final Uint8List bytes = Uint8List(16);
      bytes.setAll(0, 'XXXX'.codeUnits);
      expect(() => _decode(ByteData.sublistView(bytes)), throwsFormatException);
    });
  });
}
