import 'occurrence_key.dart';

/// 课表提醒通知 payload 的 wire 契约（单一事实源）。
///
/// 过去 `schedule:` 前缀在通知服务与 app 引导层各定义一次，
/// `itemId@date` 的解析分散在 IO store / Web store / 引导层三处（A4-01）。
const String reminderPayloadPrefix = 'schedule:';

/// 构造 payload：`schedule:itemId@yyyy-MM-dd`。
String buildReminderPayload(String occurrenceId) =>
    '$reminderPayloadPrefix$occurrenceId';

/// 解析 payload；非课表提醒或格式非法返回 null。
///
/// `date` 为 null 表示 payload 只带条目 id（历史格式：整条日程跳转）。
({String itemId, String? date})? parseReminderPayload(String payload) {
  if (!payload.startsWith(reminderPayloadPrefix)) return null;
  final String reference = payload.substring(reminderPayloadPrefix.length);
  if (reference.isEmpty) return null;
  final ({String itemId, String date})? parsed = parseOccurrenceKey(reference);
  if (parsed == null) {
    // 含分隔符但任一侧为空 → 非法；不含分隔符 → 仅条目 id。
    if (reference.contains(occurrenceKeySeparator)) return null;
    return (itemId: reference, date: null);
  }
  return (itemId: parsed.itemId, date: parsed.date);
}
