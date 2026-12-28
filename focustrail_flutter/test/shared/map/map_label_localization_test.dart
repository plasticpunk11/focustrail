import 'dart:convert';
import 'dart:io' show File;
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/shared/map/map_label_localization.dart';
import 'package:focustrail_flutter/shared/map/style_registry.dart';

/// 求值样式资产中的 MapLibre 表达式子集，用于端到端验证真实落盘标签文本。
String? _eval(Object? expr, Map<String, Object?> props) {
  if (expr is String) return expr;
  if (expr is num) return expr.toString();
  if (expr is! List) return null;
  final String op = expr.first as String;
  switch (op) {
    case 'get':
      return props[expr[1] as String]?.toString();
    case 'has':
      return props.containsKey(expr[1] as String) &&
              props[expr[1] as String] != null
          ? 'true'
          : null;
    case 'coalesce':
      for (int i = 1; i < expr.length; i += 1) {
        final String? value = _eval(expr[i], props);
        if (value != null && value.isNotEmpty) return value;
      }
      return null;
    case 'case':
      for (int i = 1; i + 1 < expr.length; i += 2) {
        if (_eval(expr[i], props) != null) return _eval(expr[i + 1], props);
      }
      return expr.length.isEven ? _eval(expr.last, props) : null;
    case '==':
      return _eval(expr[1], props) == _eval(expr[2], props) ? 'true' : null;
    case 'index-of':
      final String? haystack = _eval(expr[2], props);
      final String? needle = _eval(expr[1], props);
      if (haystack == null || needle == null) return null;
      final int index = haystack.indexOf(needle);
      return index < 0 ? '-1' : '$index';
    case 'slice':
      final String? input = _eval(expr[1], props);
      if (input == null) return null;
      final int start = int.parse(_eval(expr[2], props)!);
      final int end = int.parse(_eval(expr[3], props)!);
      return input.substring(start, end.clamp(0, input.length));
    case 'concat':
      return expr
          .skip(1)
          .map((Object? part) => _eval(part, props) ?? '')
          .join();
    case 'to-string':
      return _eval(expr[1], props);
    default:
      throw UnsupportedError('unsupported operator: $op');
  }
}

Map<String, Object?> _loadStyle(String locale) {
  final String name = locale == 'zh'
      ? 'storybook_light.json'
      : 'storybook_light_$locale.json';
  return jsonDecode(File('assets/mapstyles/$name').readAsStringSync())
      as Map<String, Object?>;
}

List<Object?> _textFieldOf(String locale, String layerId) {
  final List<Object?> layers = List<Object?>.from(
    _loadStyle(locale)['layers'] as List,
  );
  final Map<String, Object?> layer =
      layers.firstWhere(
            (Object? item) => (item! as Map<String, Object?>)['id'] == layerId,
          )
          as Map<String, Object?>;
  final Map<String, Object?> layout = layer['layout'] as Map<String, Object?>;
  return List<Object?>.from(layout['text-field'] as List);
}

void main() {
  group('MapLabelLocalization.localeKey', () {
    test('识别简体/繁体/英文/日文与区域回退', () {
      expect(MapLabelLocalization.localeKey(const Locale('zh')), 'zh');
      expect(
        MapLabelLocalization.localeKey(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        'zh_Hant',
      );
      expect(
        MapLabelLocalization.localeKey(const Locale('zh', 'TW')),
        'zh_Hant',
      );
      expect(
        MapLabelLocalization.localeKey(const Locale('zh', 'HK')),
        'zh_Hant',
      );
      expect(
        MapLabelLocalization.localeKey(const Locale('zh', 'MO')),
        'zh_Hant',
      );
      expect(MapLabelLocalization.localeKey(const Locale('zh', 'CN')), 'zh');
      expect(MapLabelLocalization.localeKey(const Locale('en')), 'en');
      expect(MapLabelLocalization.localeKey(const Locale('ja')), 'ja');
      expect(MapLabelLocalization.localeKey(const Locale('ko')), 'zh');
      expect(MapLabelLocalization.localeKey(null), 'zh');
    });
  });

  group('MapStyleRegistry 按 locale 选择静态样式', () {
    test('四种语言对应不同资产与变体，未支持语言回退简体', () {
      expect(
        MapStyleRegistry.resolve(
          theme: AppThemeMode.light,
          locale: const Locale('zh'),
        ).styleString,
        MapStyleRegistry.storybookLightAsset,
      );
      for (final String locale in const <String>['zh_Hant', 'en', 'ja']) {
        final MapStyleSpec spec = MapStyleRegistry.resolve(
          theme: AppThemeMode.light,
          locale: Locale(locale),
        );
        expect(
          spec.styleString,
          'assets/mapstyles/storybook_light_$locale.json',
        );
        expect(spec.variant, 'storybook_light_$locale');
        expect(spec.isStorybook, isTrue);
      }
      final MapStyleSpec fallback = MapStyleRegistry.resolve(
        theme: AppThemeMode.light,
        locale: const Locale('ko'),
      );
      expect(fallback.styleString, MapStyleRegistry.storybookLightAsset);
      expect(fallback.variant, MapStyleRegistry.storybookLightVariant);
    });
  });

  group('四语言静态资产的地名表达式', () {
    test('四份资产元数据与 city 表达式互不相同', () {
      final Set<String> serialized = <String>{};
      for (final String locale in MapLabelLocalization.supportedLocales) {
        expect(
          (_loadStyle(locale)['metadata']! as Map<String, Object?>),
          containsPair('focustrail:locale', locale),
        );
        serialized.add(jsonEncode(_textFieldOf(locale, 'label-place-city')));
      }
      expect(serialized.length, 4);
    });

    test('简体：优先 zh-Hans，并消除 name:zh 中的简繁双名', () {
      final List<Object?> expr = _textFieldOf('zh', 'label-place-city');
      expect(
        _eval(expr, <String, Object?>{'name:zh': '北京市', 'name:zh-Hans': '北京市'}),
        '北京市',
      );
      expect(
        _eval(expr, <String, Object?>{
          'name:zh': '臺北市',
          'name:zh-Hans': '台北市',
          'name:zh-Hant': '臺北市',
        }),
        '台北市',
      );
      expect(
        _eval(expr, <String, Object?>{
          'name:zh': '横滨市 / 橫濱市',
          'name': '横滨市 / 橫濱市',
        }),
        '横滨市',
      );
      expect(_eval(expr, <String, Object?>{'name:zh': '橄榄门/橄欖門'}), '橄榄门');
    });

    test('繁体：优先 zh-Hant，避免简体字形回退', () {
      final List<Object?> expr = _textFieldOf('zh_Hant', 'label-place-city');
      expect(
        _eval(expr, <String, Object?>{
          'name:zh': '臺北市',
          'name:zh-Hans': '台北市',
          'name:zh-Hant': '臺北市',
        }),
        '臺北市',
      );
      expect(
        _eval(expr, <String, Object?>{
          'name:zh': '東京/东京',
          'name:zh-Hant': null,
        }),
        '東京',
      );
    });

    test('英文：优先 name:en，兜底多语并列时截断为单一名称', () {
      final List<Object?> expr = _textFieldOf('en', 'label-place-city');
      expect(
        _eval(expr, <String, Object?>{
          'name:en': 'A4/A5 Diramazione Ivrea-Santhià',
          'name': 'A4/A5 Diramazione Ivrea-Santhià',
        }),
        'A4/A5 Diramazione Ivrea-Santhià',
      );
      expect(
        _eval(expr, <String, Object?>{
          'name:latin': 'België / Belgique / Belgien',
          'name': 'België / Belgique / Belgien',
        }),
        'België',
      );
      expect(
        _eval(expr, <String, Object?>{'name': '北京市', 'name:en': 'Beijing'}),
        'Beijing',
      );
    });

    test('日文：优先 name:ja 并截断日英并列', () {
      final List<Object?> expr = _textFieldOf('ja', 'label-place-city');
      expect(
        _eval(expr, <String, Object?>{
          'name:ja': 'ウッドワード/Woodward',
          'name': 'Woodward',
        }),
        'ウッドワード',
      );
      expect(
        _eval(expr, <String, Object?>{'name': '富士山', 'name:en': 'Mount Fuji'}),
        '富士山',
      );
    });

    test('山峰层保留 ▲ 前缀与海拔', () {
      final List<Object?> expr = _textFieldOf('zh', 'label-mountain-peak');
      expect(
        _eval(expr, <String, Object?>{'name:zh-Hans': '雪山主峰', 'ele': 3886}),
        '▲ 雪山主峰\n3886m',
      );
    });
  });
}
