/// 一次「日程到点提醒」调度请求（纯数据，跨平台）。
class PlanReminderRequest {
  const PlanReminderRequest({
    required this.id,
    required this.itemId,
    required this.occurrenceId,
    required this.triggerAt,
    required this.durationMinutes,
    required this.tagId,
    required this.title,
    required this.body,
  });

  /// 稳定可复现的通知 id（itemId + 日期派生）。
  final int id;
  final String itemId;

  /// 具体实例 ID（itemId@原日期），用于通知直达与单次抑制。
  final String occurrenceId;

  /// 本地触发时刻。
  final DateTime triggerAt;
  final int durationMinutes;
  final String? tagId;
  final String title;
  final String body;
}
