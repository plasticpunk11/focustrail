import 'package:characters/characters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/services/focus_tag_naming.dart';
import 'package:focustrail_flutter/domain/services/occurrence_key.dart';
import 'package:focustrail_flutter/domain/services/plan_text.dart';

void main() {
  group('标签名截断（按可见字符）', () {
    test('emoji 组合不被切成孤立代理项', () {
      // 9 个中文字 + 📚（UTF-16 占 2 code unit）+ 打卡，旧 substring(0,10) 会切断代理对。
      const String raw = '读书读书读书读书读📚打卡';
      final String name = normalizeFocusTagName(raw);
      expect(name.characters.length, kFocusTagNameMaxLength);
      expect(name.contains('\uFFFD'), isFalse);
      expect(name.endsWith('📚'), isTrue);
    });

    test('短名只 trim', () {
      expect(normalizeFocusTagName('  写作  '), '写作');
    });
  });

  group('日程例外 key', () {
    test('round-trip 且保留 @ 前缀', () {
      final String key = occurrenceKey(itemId: 'item@x', date: '2026-12-11');
      final parsed = parseOccurrenceKey(key);
      expect(parsed?.itemId, 'item@x');
      expect(parsed?.date, '2026-12-11');
    });

    test('非法 key 返回 null', () {
      expect(parseOccurrenceKey('no-separator'), isNull);
      expect(parseOccurrenceKey('@2026-12-11'), isNull);
      expect(parseOccurrenceKey('item@'), isNull);
    });
  });

  group('计划标题回落', () {
    test('title → tagName → fallback', () {
      expect(
        resolvePlanTitle(title: '读书', tagName: '学习', fallback: '未命名'),
        '读书',
      );
      expect(
        resolvePlanTitle(title: '  ', tagName: '学习', fallback: '未命名'),
        '学习',
      );
      expect(
        resolvePlanTitle(title: null, tagName: '', fallback: '未命名'),
        '未命名',
      );
    });
  });
}
