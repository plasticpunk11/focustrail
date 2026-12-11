import '../models/focus_session.dart';
import '../models/plan_item.dart';
import '../models/plan_occurrence.dart';
import '../models/plan_occurrence_override.dart';
import '../models/plan_reminder_request.dart';
import '../models/schedule_date.dart';
import 'plan_occurrence_expander.dart';

/// 通知文案回调：由 app 层注入（D7——领域层只产出结构化请求，
/// 展示文案在 app 层用 ARB 拼，保证语言随 UI）。
typedef PlanReminderCopyBuilder = ({String title, String body}) Function(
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
  }) {
    if (!enabled || inFocus) return const <PlanReminderRequest>[];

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

      final DateTime trigger = DateTime(
        occurrence.date.year,
        occurrence.date.month,
        occurrence.date.day,
        start ~/ 60,
        start % 60,
      ).subtract(Duration(minutes: reminderBefore));
      if (!trigger.isAfter(now)) continue;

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
        ),
      );
    }
    result.sort(
      (PlanReminderRequest a, PlanReminderRequest b) =>
          a.triggerAt.compareTo(b.triggerAt),
    );
    return result;
  }

  static int _idFor(String occurrenceId) {
    final int raw = occurrenceId.hashCode & 0x7fffffff;
    return raw == 0 ? 1 : raw;
  }
}
