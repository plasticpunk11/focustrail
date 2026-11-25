/// JSON 解析小工具：让 `factory fromJson` 在严格模式下保持类型安全。
library;

Map<String, dynamic> jsonMap(Object? value, String path) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.cast<String, dynamic>();
  throw FormatException('$path 应为对象');
}

List<Object?> jsonList(Object? value, String path) {
  if (value is List) return value;
  throw FormatException('$path 应为数组');
}

String jsonString(Object? value, String path) {
  if (value is String) return value;
  throw FormatException('$path 应为字符串');
}

String? jsonStringOrNull(Object? value, String path) {
  if (value == null) return null;
  return jsonString(value, path);
}

double jsonDouble(Object? value, String path) {
  if (value is num) return value.toDouble();
  throw FormatException('$path 应为数字');
}

int jsonInt(Object? value, String path) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('$path 应为整数');
}

int? jsonIntOrNull(Object? value, String path) {
  if (value == null) return null;
  return jsonInt(value, path);
}

bool jsonBool(Object? value, String path) {
  if (value is bool) return value;
  throw FormatException('$path 应为布尔值');
}

String? jsonNullableString(Map<String, dynamic> map, String key) {
  final Object? raw = map[key];
  if (raw == null) return null;
  return jsonString(raw, key);
}
