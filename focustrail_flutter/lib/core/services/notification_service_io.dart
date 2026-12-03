import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/models/plan_reminder_request.dart';
import 'notification_service_base.dart';

/// 移动端系统通知（目标达成 + 课表到点提醒）。
///
/// 课表提醒采用「未来若干天逐次调度」：数据/开关变化时先取消旧提醒再重排，
/// 从而支持「专注中不提醒」「当天该块已出发不再提醒」。
class IoNotificationService implements NotificationService {
  IoNotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _tzReady = false;

  static const String schedulePrefix = 'schedule:';

  static const AndroidInitializationSettings _android =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  static const DarwinInitializationSettings _darwin = DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );
  static const InitializationSettings _settings = InitializationSettings(
    android: _android,
    iOS: _darwin,
  );

  void _ensureTimezone() {
    if (_tzReady) return;
    _tzReady = true;
    tzdata.initializeTimeZones();
    // 本 App 主要面向中文用户，默认使用中国时区；后续可接设备时区插件。
    tz.setLocalLocation(tz.getLocation('Asia/Shanghai'));
  }

  @override
  Future<void> initialize({void Function(String payload)? onTap}) async {
    try {
      _ensureTimezone();
      if (onTap != null) {
        // 带点击回调时总是重新注册，确保回调生效（允许先排程后注册回调）。
        await _plugin.initialize(
          _settings,
          onDidReceiveNotificationResponse: (NotificationResponse response) {
            final String? payload = response.payload;
            if (payload != null && payload.isNotEmpty) onTap(payload);
          },
        );
        _initialized = true;
        return;
      }
      if (_initialized) return;
      _initialized = true;
      await _plugin.initialize(_settings);
    } on Object {
      // 桌面 / 测试环境缺少插件实现：静默降级。
      _initialized = true;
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

  @override
  Future<void> schedulePlanReminders(List<PlanReminderRequest> requests) async {
    await initialize();
    try {
      await _cancelScheduled();
      final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
      for (final PlanReminderRequest request in requests) {
        final tz.TZDateTime when = tz.TZDateTime.from(
          request.triggerAt,
          tz.local,
        );
        if (!when.isAfter(now)) continue;
        await _plugin.zonedSchedule(
          request.id,
          request.title,
          request.body,
          when,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'focus_plan',
              '课表提醒',
              channelDescription: '课表计划条目的到点提醒',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: '$schedulePrefix${request.blockId}',
        );
      }
    } on Object {
      // 未授权 / 无实现：静默降级。
    }
  }

  @override
  Future<void> cancelPlanReminders() async {
    await initialize();
    try {
      await _cancelScheduled();
    } on Object {
      // 静默降级。
    }
  }

  Future<void> _cancelScheduled() async {
    final List<PendingNotificationRequest> pending =
        await _plugin.pendingNotificationRequests();
    for (final PendingNotificationRequest item in pending) {
      if ((item.payload ?? '').startsWith(schedulePrefix)) {
        await _plugin.cancel(item.id);
      }
    }
  }
@override
  Future<String?> takeLaunchPayload() async {
    await initialize();
    try {
      final NotificationAppLaunchDetails? details =
          await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp != true) return null;
      return details?.notificationResponse?.payload;
    } on Object {
      return null;
    }
  }
}

NotificationService createNotificationService() => IoNotificationService();