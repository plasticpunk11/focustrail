/// 纯 Dart 的集合相等与哈希工具（domain 层禁止 import Flutter）。
library;

/// 逐项比较两个 List。
bool deepListEquals<T>(List<T>? a, List<T>? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null) return false;
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i += 1) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// 浅层 Map 相等（值自身需正确实现 `==`）。
bool deepMapEquals<K, V>(Map<K, V>? a, Map<K, V>? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null) return false;
  if (a.length != b.length) return false;
  for (final K key in a.keys) {
    if (!b.containsKey(key) || a[key] != b[key]) return false;
  }
  return true;
}

/// 组合多个字段的哈希值（列表/映射按内容递归计算）。
int deepHash(Iterable<Object?> values) =>
    Object.hashAll(values.map(_deepValueHash));

int _deepValueHash(Object? value) {
  if (value is List) {
    return Object.hashAll(value.map(_deepValueHash));
  }
  if (value is Map) {
    int hash = 0;
    for (final MapEntry<Object?, Object?> entry in value.entries) {
      hash = Object.hash(hash, entry.key, _deepValueHash(entry.value));
    }
    return hash;
  }
  return value.hashCode;
}
