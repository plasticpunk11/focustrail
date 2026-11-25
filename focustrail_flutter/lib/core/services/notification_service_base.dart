/// 系统通知抽象；Web 预览与测试环境为静默实现。
abstract interface class NotificationService {
  Future<void> initialize();

  Future<void> showTargetReached({
    required String routeName,
    required int minutes,
  });
}

class NoopNotificationService implements NotificationService {
  const NoopNotificationService();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> showTargetReached({
    required String routeName,
    required int minutes,
  }) async {}
}
