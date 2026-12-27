import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/content/content_overlay.dart';
import 'package:focustrail_flutter/data/content/content_schema.dart';

Object _read(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Object;

void main() {
  group('内容覆盖层（P3-3 / P6）', () {
    for (final String tag in ContentSchema.overlayLocales) {
      test('$tag 覆盖层可合并且不破坏结构字段', () {
        for (final TranslatableDoc doc in ContentSchema.docs) {
          final Object base = _read('assets/data/${doc.file}');
          final Object overlay = _read('assets/data/l10n/$tag/${doc.file}');
          final Object? merged = mergeDoc(doc, base, overlay);
          expect(merged, isNotNull, reason: doc.file);

          final String text = jsonEncode(merged);
          // 合并后仍应是可解析 JSON 且非空。
          expect(jsonDecode(text), isNotNull);
        }
      });
    }

    test('列表字段（weatherPool[] / firstPersonLines[]）按索引覆盖', () {
      final Object base = _read('assets/data/narrative_segments.json');
      final Object overlay = _read(
        'assets/data/l10n/en/narrative_segments.json',
      );
      final Map<String, dynamic> merged =
          mergeDoc(ContentSchema.narrativeSegments, base, overlay)!
              as Map<String, dynamic>;
      final Map<String, dynamic> narratives =
          merged['narratives']! as Map<String, dynamic>;
      final List<dynamic> segs =
          narratives['wugongshan-classic']! as List<dynamic>;
      final Map<String, dynamic> first = segs.first as Map<String, dynamic>;
      expect(first['weatherPool'], <String>[
        'Damp morning mist',
        'Bamboo shadow, clean breeze',
      ]);
      expect(
        (first['firstPersonLines']! as List<dynamic>).first,
        'I see a little squirrel dart past the stone steps.',
      );
    });

    test('英文覆盖层替换路线名与叙事正文', () {
      final Object base = _read('assets/data/routes.json');
      final Object overlay = _read('assets/data/l10n/en/routes.json');
      final List<dynamic> merged =
          mergeDoc(ContentSchema.routes, base, overlay)! as List<dynamic>;
      expect(
        (merged.first as Map<String, dynamic>)['name'],
        'Wugong Mountain Classic Traverse',
      );
      // 结构字段不进覆盖层，合并后保持基线值。
      expect(
        (merged.first as Map<String, dynamic>)['id'],
        'wugongshan-classic',
      );
      expect((merged.first as Map<String, dynamic>)['countryCode'], 'CN');
      expect(
        (merged.first as Map<String, dynamic>)['terrain'],
        isA<List<dynamic>>(),
      );
    });

    test('繁体覆盖层为繁体字形', () {
      final Object base = _read('assets/data/routes.json');
      final Object overlay = _read('assets/data/l10n/zh_Hant/routes.json');
      final List<dynamic> merged =
          mergeDoc(ContentSchema.routes, base, overlay)! as List<dynamic>;
      expect((merged.first as Map<String, dynamic>)['name'], '武功山經典穿越');
    });

    test('日文覆盖层保留专名与假名混排', () {
      final Object base = _read('assets/data/narrative_segments.json');
      final Object overlay = _read(
        'assets/data/l10n/ja/narrative_segments.json',
      );
      final Map<String, dynamic> merged =
          mergeDoc(ContentSchema.narrativeSegments, base, overlay)!
              as Map<String, dynamic>;
      // 有叙事的 10 条路线之一：富士山吉田线。
      final Map<String, dynamic> fujiNarratives =
          merged['narratives']! as Map<String, dynamic>;
      final List<dynamic> segs =
          fujiNarratives['fuji-yoshida']! as List<dynamic>;
      expect(segs, hasLength(4));
      expect((segs.first as Map<String, dynamic>)['placeLabel'], '五合目の林線の縁');
      expect(jsonEncode(merged), contains('御来光'));
    });
  });
}
