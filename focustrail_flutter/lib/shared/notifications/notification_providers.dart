import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notification_service.dart';
import 'notification_service_base.dart';

/// 系统通知单例（IO 为 flutter_local_notifications，Web 为静默实现）。
final Provider<NotificationService> notificationServiceProvider =
    Provider<NotificationService>((ref) {
      final NotificationService service = createNotificationService();
      return service;
    });
