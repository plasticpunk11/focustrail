import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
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
  static const DarwinInitializationSettings _darwin =
      DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
  static const InitializationSettings _settings = InitializationSettings(
    android: _android,
    iOS: _darwin,
  );

  /// 初始化时区数据库并把 `tz.local` 指向**设备时区**（L4/D7）。
  ///
  /// 硬编码 `Asia/Shanghai` 会让日本用户整体偏移 1 小时。取不到设备时区
  /// （桌面 / 测试宿主）时按 UTC 偏移量兜底，仍优于固定中国时区。
  Future<void> _ensureTimezone() async {
    if (_tzReady) return;
    _tzReady = true;
    tzdata.initializeTimeZones();
    try {
      final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } on Object {
      // 插件不可用：用固定偏移量构造一个等效 Location。
      _useFixedOffsetFallback();
    }
  }

  void _useFixedOffsetFallback() {
    try {
      final Duration offset = DateTime.now().timeZoneOffset;
      final String name = DateTime.now().timeZoneName;
      final tz.TimeZone zone = tz.TimeZone(
        offset.inMilliseconds,
        isDst: false,
        abbreviation: name.isEmpty ? 'local' : name,
      );
      // 单区恒定偏移 Location：transitionAt 取极小值，覆盖全部时刻。
      tz.setLocalLocation(
        tz.Location(
          name.isEmpty ? 'local' : name,
          <int>[-9223372036854775808],
          <int>[0],
          <tz.TimeZone>[zone],
        ),
      );
    } on Object {
      // 最后的兜底：留用 timezone 包的默认 UTC。
    }
  }

  @override
  Future<void> initialize({void Function(String payload)? onTap}) async {
    try {
      await _ensureTimezone();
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
    required String title,
    required String body,
  }) async {
    await initialize();
    try {
      await _plugin.show(
        DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'focus_target',
            'Focus target',
            channelDescription: 'Focus target reached reminders',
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
              'Schedule reminders',
              channelDescription: 'Reminders for scheduled plan items',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: '$schedulePrefix${request.occurrenceId}',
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
    final List<PendingNotificationRequest> pending = await _plugin
        .pendingNotificationRequests();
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
      final NotificationAppLaunchDetails? details = await _plugin
          .getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp != true) return null;
      return details?.notificationResponse?.payload;
    } on Object {
      return null;
    }
  }
}

NotificationService createNotificationService() => IoNotificationService();
