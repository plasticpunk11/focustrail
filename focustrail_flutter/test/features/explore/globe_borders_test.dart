import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/border_layer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('borders asset', () {
    test('真实资产可解码，且线段贴在地表半径上', () async {
      final BorderGeometry geometry = await BorderGeometry.load();
      expect(geometry.borders.length, greaterThan(100));
      expect(geometry.coastlines.length, greaterThan(500));

      int points = 0;
      for (final Float32List line in <Float32List>[
        ...geometry.borders,
        ...geometry.coastlines,
      ]) {
        expect(line.length % 3, 0);
        for (var i = 0; i < line.length; i += 3) {
          final double r = math.sqrt(
            line[i] * line[i] +
                line[i + 1] * line[i + 1] +
                line[i + 2] * line[i + 2],
          );
          expect(r, closeTo(BorderGeometry.radius, 1e-4));
          points++;
        }
      }
      expect(points, greaterThan(40000));
    });

    test('量化解码保持经度范围', () async {
      final BorderGeometry geometry = await BorderGeometry.load();
      // 西经 -180 与东经 180 只差一个量化步长（360/65535 ≈ 0.0055°）。
      for (final Float32List line in geometry.borders) {
        for (var i = 0; i < line.length; i += 3) {
          final double lon = math.atan2(-line[i + 2], -line[i]) * 180 / math.pi;
          expect(lon, inInclusiveRange(-180.01, 180.01));
        }
      }
    });

    test('坏 magic 抛 FormatException', () {
      final Uint8List bytes = Uint8List(16);
      bytes.setAll(0, 'XXXX'.codeUnits);
      expect(
        () => BorderGeometry.decode(ByteData.sublistView(bytes)),
        throwsFormatException,
      );
    });
  });
}
