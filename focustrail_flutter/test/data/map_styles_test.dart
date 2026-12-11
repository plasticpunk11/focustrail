import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('地图样式资产', () {
    const List<String> variants = <String>[
      'soft_dark',
      'soft_light',
      'nav_dark',
      'nav_light',
      'gomap_light',
      'gomap_dark',
    ];

    test('4 份样式均可解析且引用完整', () async {
      for (final String variant in variants) {
        final String raw = await rootBundle.loadString(
          'assets/mapstyles/$variant.json',
        );
        final Map<String, dynamic> style =
            jsonDecode(raw) as Map<String, dynamic>;
        expect(style['version'], 8, reason: variant);
        expect(style['sprite'], isNotEmpty, reason: variant);
        expect(style['glyphs'], isNotEmpty, reason: variant);

        final Map<String, dynamic> sources =
            style['sources'] as Map<String, dynamic>;
        final List<dynamic> layers = style['layers'] as List<dynamic>;
        final Set<String> layerIds = <String>{};
        for (final dynamic item in layers) {
          final Map<String, dynamic> layer = item as Map<String, dynamic>;
          final String id = layer['id'] as String;
          layerIds.add(id);
          if (layer['type'] != 'background') {
            expect(
              sources.containsKey(layer['source']),
              isTrue,
              reason: '$variant/$id source',
            );
          }
        }
        expect(
          layerIds,
          containsAll(<String>['water', 'park', 'building', 'label_city']),
          reason: variant,
        );

        final bool nav = variant.startsWith('nav_');
        expect(
          layerIds.contains('building-3d'),
          nav,
          reason: '$variant building-3d',
        );
        expect(
          layerIds.any((String id) => id.startsWith('poi_')),
          nav,
          reason: '$variant poi layers',
        );

        for (final dynamic item in layers) {
          final Map<String, dynamic> layer = item as Map<String, dynamic>;
          if (layer['source-layer'] == 'transportation' &&
              layer['type'] == 'line') {
            final Map<String, dynamic> layout =
                (layer['layout'] as Map<String, dynamic>?) ??
                const <String, dynamic>{};
            expect(
              layout['line-cap'],
              'round',
              reason: '$variant/${layer['id']} cap',
            );
            expect(
              layout['line-join'],
              'round',
              reason: '$variant/${layer['id']} join',
            );
          }
        }
      }
    });

    test('soft 样式无 POI / 无道路名，nav 样式保留', () async {
      final String softRaw = await rootBundle.loadString(
        'assets/mapstyles/soft_dark.json',
      );
      final Map<String, dynamic> soft =
          jsonDecode(softRaw) as Map<String, dynamic>;
      final List<String> softIds = (soft['layers'] as List<dynamic>)
          .map((dynamic item) => (item as Map<String, dynamic>)['id'] as String)
          .toList();
      expect(softIds.where((String id) => id.startsWith('poi_')), isEmpty);
      expect(
        softIds.where((String id) => id.startsWith('highway-name')),
        isEmpty,
      );

      final String navRaw = await rootBundle.loadString(
        'assets/mapstyles/nav_dark.json',
      );
      final Map<String, dynamic> nav =
          jsonDecode(navRaw) as Map<String, dynamic>;
      final List<String> navIds = (nav['layers'] as List<dynamic>)
          .map((dynamic item) => (item as Map<String, dynamic>)['id'] as String)
          .toList();
      expect(navIds.where((String id) => id.startsWith('poi_')), isNotEmpty);
      expect(navIds, contains('highway-name-major'));
    });

    test('样式 metadata 记录变体与来源', () async {
      final String raw = await rootBundle.loadString(
        'assets/mapstyles/nav_dark.json',
      );
      final Map<String, dynamic> style =
          jsonDecode(raw) as Map<String, dynamic>;
      final Map<String, dynamic> metadata =
          style['metadata'] as Map<String, dynamic>;
      expect(metadata['focustrail:variant'], 'nav');
      expect(metadata['focustrail:source'], contains('OpenFreeMap'));
    });
  });
}
