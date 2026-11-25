import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'notification_service_base.dart';

/// 移动端系统通知（目标达成）。
///
/// 权限在 Onboarding 通过 `permission_handler` 请求；此处仅保证通道就绪后发送。
/// 插件缺失 / 权限未授予时静默降级，不影响专注流程。
class IoNotificationService implements NotificationService {
  IoNotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      const AndroidInitializationSettings android =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: darwin),
      );
    } on Object {
      // 桌面 / 测试环境无插件实现：静默降级。
    }
  }

  @override
  Future<void> showTargetReached({
    required String routeName,
    required int minutes,
  }) async {
    await initialize();
    try {
      await _plugin.show(
        DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF,
        'FocusTrail · 本程目标已达成',
        '已完成 $minutes 分钟专注，点击结算或继续前行。',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'focus_target',
            '专注目标',
            channelDescription: '倒计时达成目标时的提醒',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    } on Object {
      // 未授权 / 无实现：静默降级。
    }
  }
}

NotificationService createNotificationService() => IoNotificationService();
