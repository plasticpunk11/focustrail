import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/notification_bootstrap.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/plan_reminder_request.dart';
import 'package:focustrail_flutter/domain/services/reminder_payload.dart';
import 'package:focustrail_flutter/shared/notifications/notification_providers.dart';
import 'package:focustrail_flutter/shared/notifications/notification_service_base.dart';

/// 记录调用的通知服务替身：只关心「冷启动 payload 是否被取走」。
class _FakeNotificationService implements NotificationService {
  _FakeNotificationService(this.launchPayload);

  final String? launchPayload;
  int initializeCalls = 0;
  int takeLaunchPayloadCalls = 0;

  @override
  Future<void> initialize({void Function(String payload)? onTap}) async {
    initializeCalls += 1;
  }

  @override
  Future<void> showTargetReached({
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
  Future<String?> takeLaunchPayload() async {
    takeLaunchPayloadCalls += 1;
    return launchPayload;
  }
}

Widget _host({
  required NotificationService service,
  List<Override> overrides = const <Override>[],
}) {
  return ProviderScope(
    overrides: <Override>[
      notificationServiceProvider.overrideWithValue(service),
      ...overrides,
    ],
    child: const Directionality(
      textDirection: TextDirection.ltr,
      child: NotificationBootstrap(child: SizedBox.shrink()),
    ),
  );
}

void main() {
  group('reminder payload codec（A4-01 单一事实源）', () {
    test('构造与解析往返', () {
      expect(
        buildReminderPayload('item-a@2026-12-12'),
        'schedule:item-a@2026-12-12',
      );
      expect(parseReminderPayload('schedule:item-a@2026-12-12'), (
        itemId: 'item-a',
        date: '2026-12-12',
      ));
    });

    test('只带条目 id 的旧格式：date 为 null', () {
      expect(parseReminderPayload('schedule:item-a'), (
        itemId: 'item-a',
        date: null,
      ));
    });

    test('分隔符在 id 内时按最后一个 @ 切分', () {
      expect(parseReminderPayload('schedule:a@b@2026-12-12'), (
        itemId: 'a@b',
        date: '2026-12-12',
      ));
    });

    test('非课表提醒 / 空引用 / 非法格式全部返回 null', () {
      expect(parseReminderPayload('target:1'), isNull);
      expect(parseReminderPayload('schedule:'), isNull);
      expect(parseReminderPayload('schedule:@2026-12-12'), isNull);
      expect(parseReminderPayload('schedule:item-a@'), isNull);
    });
  });

  group('NotificationBootstrap 冷启动 payload', () {
    testWidgets('非课表 payload 被忽略，不触发跳转链路', (WidgetTester tester) async {
      final _FakeNotificationService service = _FakeNotificationService(
        'target-reached',
      );
      await tester.pumpWidget(_host(service: service));
      await tester.pumpAndSettle();

      expect(service.initializeCalls, 1);
      expect(service.takeLaunchPayloadCalls, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('payload 指向不存在的条目时静默返回', (WidgetTester tester) async {
      final _FakeNotificationService service = _FakeNotificationService(
        buildReminderPayload('missing-item@2026-12-12'),
      );
      await tester.pumpWidget(
        _host(
          service: service,
          overrides: <Override>[
            planItemsProvider.overrideWith(
              (Ref ref) => Stream<List<PlanItem>>.value(const <PlanItem>[]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(service.takeLaunchPayloadCalls, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('payload 命中条目但无跳转路由时不抛出', (WidgetTester tester) async {
      // 只验证解析→匹配前半段；命中后会写 pendingScheduleDeparture 并跳转，
      // 那部分由 features 集成测试覆盖（navigation_test / onboarding_flow_test）。
      final _FakeNotificationService service = _FakeNotificationService(
        buildReminderPayload('item-a@2026-12-12'),
      );
      await tester.pumpWidget(
        _host(
          service: service,
          overrides: <Override>[
            planItemsProvider.overrideWith(
              (Ref ref) => Stream<List<PlanItem>>.value(const <PlanItem>[]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
