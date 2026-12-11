/// 单次日程例外的复合 key：`itemId@yyyy-MM-dd`。
///
/// 解析规则只保留一份：过去 IO / Web 两个 store 各写了一遍 `lastIndexOf('@')`。
const String occurrenceKeySeparator = '@';

String occurrenceKey({required String itemId, required String date}) =>
    '$itemId$occurrenceKeySeparator$date';

/// 解析复合 key；格式非法（无分隔符 / 任一侧为空）返回 null。
({String itemId, String date})? parseOccurrenceKey(String key) {
  final int separator = key.lastIndexOf(occurrenceKeySeparator);
  if (separator <= 0 || separator == key.length - 1) return null;
  return (
    itemId: key.substring(0, separator),
    date: key.substring(separator + 1),
  );
}
