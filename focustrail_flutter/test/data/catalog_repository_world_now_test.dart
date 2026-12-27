import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/content/content_overlay.dart';
import 'package:focustrail_flutter/data/content/content_schema.dart';
import 'package:focustrail_flutter/data/repositories/catalog_repository.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('world_now 覆盖层合并：英文地点 / 事件 / 模板 / 寄语', () {
    final Object base =
        jsonDecode(_read('assets/data/world_now.json')) as Object;
    final Object overlay =
        jsonDecode(_read('assets/data/l10n/en/world_now.json')) as Object;
    final Object? merged = mergeDoc(ContentSchema.worldNow, base, overlay);
    expect(merged, isNotNull);
    final Map<String, dynamic> root = merged! as Map<String, dynamic>;
    final List<dynamic> places = root['places']! as List<dynamic>;
    final Map<String, dynamic> alaska = places.first as Map<String, dynamic>;
    expect(alaska['id'], 'alaska');
    expect(alaska['name'], 'Alaska');
    expect(alaska['scope'], 'world');
    final Map<String, dynamic> templates =
        root['templates']! as Map<String, dynamic>;
    expect(templates['postcardEntry'], 'World postcard');
    final List<dynamic> encouragements =
        root['encouragements']! as List<dynamic>;
    expect(
      (encouragements.first as Map<String, dynamic>)['text'],
      'Every step you take counts.',
    );
  });

  test('CatalogRepository.parse 加载 worldNow；缺省为空目录', () {
    final Object base =
        jsonDecode(_read('assets/data/world_now.json')) as Object;
    final Object overlay =
        jsonDecode(_read('assets/data/l10n/en/world_now.json')) as Object;
    final Object merged = mergeDoc(ContentSchema.worldNow, base, overlay)!;
    final TrailCatalog catalog = CatalogRepository.parse(
      routesRaw: _read('assets/data/routes.json'),
      focusTagsRaw: _read('assets/data/focus_tags.json'),
      narrativesRaw: _read('assets/data/narrative_segments.json'),
      landmarksRaw: _read('assets/data/trail_landmarks.json'),
      daypartsRaw: _read('assets/data/dayparts.json'),
      genericRaw: _read('assets/data/narrative_generic.json'),
      worldNowRaw: jsonEncode(merged),
    );
    expect(catalog.worldNow.isEmpty, isFalse);
    expect(catalog.worldNow.worldPlaces.length, greaterThanOrEqualTo(8));
    expect(catalog.worldNow.placeById('alaska')!.name, 'Alaska');
    expect(catalog.worldNow.routePlacesFor('wugongshan-classic'), isNotEmpty);
    expect(catalog.worldNow.template('postcardEntry'), 'World postcard');

    final TrailCatalog withoutWorld = CatalogRepository.parse(
      routesRaw: _read('assets/data/routes.json'),
      focusTagsRaw: _read('assets/data/focus_tags.json'),
      narrativesRaw: _read('assets/data/narrative_segments.json'),
      landmarksRaw: _read('assets/data/trail_landmarks.json'),
    );
    expect(withoutWorld.worldNow.isEmpty, isTrue);
  });

  test('覆盖层缺失时回退中文基线', () {
    final Object base =
        jsonDecode(_read('assets/data/world_now.json')) as Object;
    final Object? merged = mergeDoc(
      ContentSchema.worldNow,
      base,
      <String, dynamic>{},
    );
    expect(merged, isNotNull);
    final Map<String, dynamic> root = merged! as Map<String, dynamic>;
    final Map<String, dynamic> alaska =
        (root['places']! as List<dynamic>).first as Map<String, dynamic>;
    expect(alaska['name'], '阿拉斯加');
  });
}
