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
    this.deliverNow = false,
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

  /// 触发点已过但在宽限窗口内：应立刻补发（`show()`）而不是排程。
  ///
  /// 典型场景是 inexact 闹钟尚未投递时发生重排——若直接丢弃，这条提醒
  /// 就彻底消失（A3-schedule-11）。
  final bool deliverNow;
}
