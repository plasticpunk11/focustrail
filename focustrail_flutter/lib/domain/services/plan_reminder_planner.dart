import '../models/focus_session.dart';
import '../models/plan_item.dart';
import '../models/plan_occurrence.dart';
import '../models/plan_occurrence_override.dart';
import '../models/plan_reminder_request.dart';
import '../models/schedule_date.dart';
import 'plan_occurrence_expander.dart';

/// 通知文案回调：由 app 层注入（D7——领域层只产出结构化请求，
/// 展示文案在 app 层用 ARB 拼，保证语言随 UI）。
typedef PlanReminderCopyBuilder =
    ({String title, String body}) Function(
      String tagLabel,
      int durationMinutes,
    );

/// 日程到点提醒的纯规划逻辑（无 Flutter / 无 IO）。
///
/// 以具体实例为准：跳过、删除、改期、单次关闭和一次性安排都必须生效。
class PlanReminderPlanner {
  const PlanReminderPlanner({this.days = 7});

  final int days;

  List<PlanReminderRequest> build({
    required List<PlanItem> items,
    required bool enabled,
    required DateTime now,
    required Map<String, String> startedByItem,
    required bool inFocus,
    required String Function(String? tagId) tagNameOf,
    required PlanReminderCopyBuilder copyOf,
    List<PlanOccurrenceOverride> overrides = const <PlanOccurrenceOverride>[],
    List<FocusSession> sessions = const <FocusSession>[],
    DateTime? focusEndAt,
    Duration grace = const Duration(minutes: 10),
  }) {
    if (!enabled) return const <PlanReminderRequest>[];
    // 专注中不打断：倒计时模式能算出结束时刻，就把提醒顺延到专注结束后
    // （只「取消」不「补发」会让专注期间到点的提醒静默消失，A3-schedule-02）。
    // 正计时专注没有可预知的结束时刻，此时照常提醒而不是丢弃。
    final DateTime? postponeUntil = inFocus ? focusEndAt : null;

    final DateTime base = DateTime(now.year, now.month, now.day);
    final List<PlanOccurrence> occurrences = const PlanOccurrenceExpander()
        .expand(
          items: items,
          overrides: overrides,
          start: base,
          end: addDays(base, days),
          sessions: sessions,
        );
    final List<PlanReminderRequest> result = <PlanReminderRequest>[];
    for (final PlanOccurrence occurrence in occurrences) {
      if (occurrence.isSkipped || occurrence.isCompleted) {
        continue;
      }
      final int? start = occurrence.startMinute;
      final int? reminderBefore = occurrence.reminderMinutesBefore;
      if (start == null || reminderBefore == null || reminderBefore < 0) {
        continue;
      }
      final String scheduledKey = dateKey(occurrence.date);
      final String originalKey = occurrence.originalDateKey;
      if (startedByItem[occurrence.itemId] == scheduledKey ||
          startedByItem[occurrence.itemId] == originalKey) {
        continue;
      }

      DateTime trigger = DateTime(
        occurrence.date.year,
        occurrence.date.month,
        occurrence.date.day,
        start ~/ 60,
        start % 60,
      ).subtract(Duration(minutes: reminderBefore));
      if (postponeUntil != null && trigger.isBefore(postponeUntil)) {
        trigger = postponeUntil;
      }
      // 触发点刚过但仍在宽限内：inexact 闹钟（A2-16）可能尚未投递，
      // 此时应立刻补发而不是「取消 + 跳过」造成静默丢失（A3-schedule-11）。
      final bool deliverNow;
      if (trigger.isAfter(now)) {
        deliverNow = false;
      } else if (now.difference(trigger) <= grace) {
        deliverNow = true;
      } else {
        continue;
      }

      // 兜底展示名在这里取好；标题/正文由注入的文案回调（app 层 l10n）拼装。
      final String tag = occurrence.titleFor(
        tagNameOf(occurrence.tagId),
        fallback: '',
      );
      final ({String title, String body}) copy = copyOf(
        tag,
        occurrence.durationMinutes,
      );
      result.add(
        PlanReminderRequest(
          id: _idFor(occurrence.occurrenceId),
          itemId: occurrence.itemId,
          occurrenceId: occurrence.occurrenceId,
          triggerAt: trigger,
          durationMinutes: occurrence.durationMinutes,
          tagId: occurrence.tagId,
          title: copy.title,
          body: copy.body,
          deliverNow: deliverNow,
        ),
      );
    }
    result.sort(
      (PlanReminderRequest a, PlanReminderRequest b) =>
          a.triggerAt.compareTo(b.triggerAt),
    );
    return result;
  }

  /// 提醒 id 限定在 `1..0x3FFFFFFF`；达成通知从 `0x40000000` 起，
  /// 两类通知不共用同一段 id 空间（否则可能互相覆盖）。
  static int _idFor(String occurrenceId) {
    final int raw = occurrenceId.hashCode & 0x3fffffff;
    return raw == 0 ? 1 : raw;
  }
}
