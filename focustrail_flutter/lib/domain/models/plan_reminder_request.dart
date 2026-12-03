/// 一次「课表到点提醒」调度请求（纯数据，跨平台）。
class PlanReminderRequest {
  const PlanReminderRequest({
    required this.id,
    required this.blockId,
    required this.triggerAt,
    required this.durationMinutes,
    required this.tagId,
    required this.title,
    required this.body,
  });

  /// 稳定可复现的通知 id（blockId + 日期派生）。
  final int id;
  final String blockId;

  /// 本地触发时刻。
  final DateTime triggerAt;
  final int durationMinutes;
  final String? tagId;
  final String title;
  final String body;
}