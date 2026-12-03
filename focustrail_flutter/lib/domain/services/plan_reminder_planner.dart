import '../models/plan_block.dart';
import '../models/plan_reminder_request.dart';

/// 课表到点提醒的纯规划逻辑（无 Flutter / 无 IO，便于单测）。
///
/// 规则：
/// - 仅对 `kind=plan` 且启用、有开始时刻的条目排程；
/// - 滚动未来 [days] 天，跳过早于当前时刻的触发点；
/// - 当天该条目「已出发」（`startedByBlock[blockId] == 当天`）则跳过；
/// - 正在专注（[inFocus]）或总开关关闭时不排任何提醒。
class PlanReminderPlanner {
  const PlanReminderPlanner({this.days = 7});

  final int days;

  List<PlanReminderRequest> build({
    required List<PlanBlock> blocks,
    required bool enabled,
    required DateTime now,
    required Map<String, String> startedByBlock,
    required bool inFocus,
    required String Function(String? tagId) tagNameOf,
  }) {
    if (!enabled || inFocus) return const <PlanReminderRequest>[];

    final DateTime base = DateTime(now.year, now.month, now.day);
    final List<PlanReminderRequest> result = <PlanReminderRequest>[];
    for (int offset = 0; offset < days; offset++) {
      final DateTime date = base.add(Duration(days: offset));
      final String dateK = _dateKey(date);
      for (final PlanBlock block in blocks) {
        if (!block.enabled || !block.isPlan || block.startMinute == null) {
          continue;
        }
        if (block.weekday != date.weekday) continue;
        if (startedByBlock[block.id] == dateK) continue;
        final int start = block.startMinute!;
        final DateTime trigger = DateTime(
          date.year,
          date.month,
          date.day,
          start ~/ 60,
          start % 60,
        );
        if (!trigger.isAfter(now)) continue;
        final String tag = tagNameOf(block.tagId);
        result.add(
          PlanReminderRequest(
            id: _idFor(block.id, dateK),
            blockId: block.id,
            triggerAt: trigger,
            durationMinutes: block.durationMinutes,
            tagId: block.tagId,
            title: '🌿 该出发了 · $tag',
            body: '$tag · ${block.durationMinutes} 分钟，点按开始专注。',
          ),
        );
      }
    }
    result.sort(
      (PlanReminderRequest a, PlanReminderRequest b) =>
          a.triggerAt.compareTo(b.triggerAt),
    );
    return result;
  }

  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static int _idFor(String blockId, String dateKey) {
    final int raw = (blockId.hashCode * 31 + dateKey.hashCode) & 0x7fffffff;
    return raw == 0 ? 1 : raw;
  }
}