import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/models/plan_reminder_request.dart';
import '../../domain/services/reminder_payload.dart';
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
  String? _localTzId;

  /// 系统 pending 通知上限（iOS 64 条，含目标达成通知），留出余量。
  static const int _maxScheduledReminders = 60;

  /// 达成通知的进程内自增 id（与日程提醒 id 分区间）。
  int _targetNotificationSeq = 0;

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
      _localTzId = info.identifier;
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
    required String title,
    required String body,
  }) async {
    await initialize();
    try {
      // 达成通知与日程提醒共用 32 位 id 空间：提醒占 1..0x3FFFFFFF，
      // 达成通知从 0x40000000 起自增，避免互相覆盖。
      _targetNotificationSeq = (_targetNotificationSeq + 1) & 0x3FFFFFFF;
      await _plugin.show(
        0x40000000 + _targetNotificationSeq,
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

  /// 设备时区变化（用户改时区 / 旅行）后重新对齐本地时区。
  ///
  /// 只在时区标识真正变化时才 `setLocalLocation`，避免每次重排都重建 location。
  Future<void> _syncTimezone() async {
    try {
      final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
      if (info.identifier == _localTzId) return;
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation(info.identifier));
      _localTzId = info.identifier;
    } on Object {
      // 插件不可用：保留 `_ensureTimezone` 的兜底。
    }
  }

  static const NotificationDetails _scheduleDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'focus_plan',
      'Schedule reminders',
      channelDescription: 'Reminders for scheduled plan items',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  @override
  Future<void> schedulePlanReminders(List<PlanReminderRequest> requests) async {
    await initialize();
    try {
      await _syncTimezone();
      await _cancelScheduled();
      final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
      int scheduled = 0;
      for (final PlanReminderRequest request in requests) {
        // 触发点已过但在 planner 的宽限窗口内：立刻补发，不排程。
        // 先取消再补发，保证「重排」不会把正要响的提醒吞掉（A3-schedule-11）。
        if (request.deliverNow) {
          await _plugin.show(
            request.id,
            request.title,
            request.body,
            _scheduleDetails,
            payload: buildReminderPayload(request.occurrenceId),
          );
          continue;
        }
        if (scheduled >= _maxScheduledReminders) break;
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
          _scheduleDetails,
          // 现状：inexact（系统可批处理/延后）。产品尚未拍板「准点 / 大致」，
          // 也没有 SCHEDULE_EXACT_ALARM 权限与 requestExactAlarmsPermission 流程；
          // 若改为准点需同时补 manifest 权限、拒绝降级与设置页提示（A2-16）。
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: buildReminderPayload(request.occurrenceId),
        );
        scheduled += 1;
      }
    } on Object catch (error, stack) {
      // 未授权 / 无实现：降级但不静默——「提醒时好时坏」必须留痕（A3-schedule-01）。
      // i18n-ignore: 内部日志
      debugPrint('IoNotificationService: 排程日程提醒失败 $error $stack');
    }
  }

  @override
  Future<void> cancelPlanReminders() async {
    await initialize();
    try {
      await _cancelScheduled();
    } on Object catch (error, stack) {
      // i18n-ignore: 内部日志
      debugPrint('IoNotificationService: 取消日程提醒失败 $error $stack');
    }
  }

  Future<void> _cancelScheduled() async {
    final List<PendingNotificationRequest> pending = await _plugin
        .pendingNotificationRequests();
    for (final PendingNotificationRequest item in pending) {
      if ((item.payload ?? '').startsWith(reminderPayloadPrefix)) {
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
