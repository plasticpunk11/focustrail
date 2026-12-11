import '../../domain/models/plan_reminder_request.dart';

/// 系统通知抽象；Web 预览与测试环境为静默实现。
abstract interface class NotificationService {
  /// 初始化通道；[onTap] 为通知点击回调（payload 原样透传）。
  Future<void> initialize({void Function(String payload)? onTap});

  Future<void> showTargetReached({
    required String routeName,
    required int minutes,
    required String title,
    required String body,
  });

  /// 重排课表提醒：先取消旧的课表提醒，再按请求逐条调度。
  Future<void> schedulePlanReminders(List<PlanReminderRequest> requests);

  /// 取消所有已排程的课表提醒。
  Future<void> cancelPlanReminders();

  /// 冷启动时取一次「由通知点击启动」的 payload（无则 null）。
  Future<String?> takeLaunchPayload();
}

class NoopNotificationService implements NotificationService {
  const NoopNotificationService();

  @override
  Future<void> initialize({void Function(String payload)? onTap}) async {}

  @override
  Future<void> showTargetReached({
    required String routeName,
    required int minutes,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> schedulePlanReminders(
    List<PlanReminderRequest> requests,
  ) async {}

  @override
  Future<void> cancelPlanReminders() async {}

  @override
  Future<String?> takeLaunchPayload() async => null;
}
