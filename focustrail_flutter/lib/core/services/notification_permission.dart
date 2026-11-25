import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// 专注结束通知的权限状态（与 Web 的 `Notification.permission` 对齐）。
enum NotificationPermissionStatus { granted, denied, unsupported }

/// 系统通知权限请求抽象：便于 Widget 测试注入 Fake。
abstract interface class NotificationPermissionRequester {
  Future<NotificationPermissionStatus> request();
}

/// 真实实现：Android 13+/iOS 走 `permission_handler`；
/// 桌面/测试环境缺少插件实现时静默降级为 `unsupported`。
class PlatformNotificationPermissionRequester
    implements NotificationPermissionRequester {
  const PlatformNotificationPermissionRequester();

  @override
  Future<NotificationPermissionStatus> request() async {
    if (kIsWeb) {
      return NotificationPermissionStatus.unsupported;
    }
    try {
      final PermissionStatus status = await Permission.notification.request();
      if (status.isGranted || status.isLimited || status.isProvisional) {
        return NotificationPermissionStatus.granted;
      }
      return NotificationPermissionStatus.denied;
    } on Object {
      return NotificationPermissionStatus.unsupported;
    }
  }
}

final Provider<NotificationPermissionRequester>
notificationPermissionRequesterProvider =
    Provider<NotificationPermissionRequester>(
      (ref) => const PlatformNotificationPermissionRequester(),
    );
