import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/json_utils.dart';

void main() {
  group('json_utils 错误路径', () {
    test('类型不符统一抛 FormatException', () {
      expect(() => jsonMap(<Object>[], 'p'), throwsFormatException);
      expect(() => jsonList(<String, dynamic>{}, 'p'), throwsFormatException);
      expect(() => jsonString(1, 'p'), throwsFormatException);
      expect(() => jsonStringOrNull(1, 'p'), throwsFormatException);
      expect(() => jsonDouble('1', 'p'), throwsFormatException);
      expect(() => jsonInt('1', 'p'), throwsFormatException);
      expect(() => jsonIntOrNull('1', 'p'), throwsFormatException);
      expect(() => jsonBool('true', 'p'), throwsFormatException);
    });

    test('合法输入正常解析', () {
      expect(jsonMap(<String, Object>{'a': 1}, 'p')['a'], 1);
      expect(jsonList(<Object>[1], 'p'), <Object>[1]);
      expect(jsonDouble(1, 'p'), 1.0);
      expect(jsonInt(1.9, 'p'), 1);
      expect(jsonBool(true, 'p'), isTrue);
      expect(
        jsonNullableString(const <String, dynamic>{'a': null}, 'a'),
        isNull,
      );
    });
  });
}
