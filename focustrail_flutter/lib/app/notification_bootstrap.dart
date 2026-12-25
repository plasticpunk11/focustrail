import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/navigation/app_tab.dart';
import '../core/services/pending_schedule_departure.dart';
import '../data/providers.dart';
import '../domain/models/plan_item.dart';
import '../domain/models/plan_occurrence.dart';
import '../domain/models/plan_occurrence_override.dart';
import '../domain/models/schedule_date.dart';
import '../domain/services/occurrence_key.dart';
import '../domain/services/plan_occurrence_expander.dart';
import '../domain/services/reminder_payload.dart';
import '../shared/notifications/notification_providers.dart';
import '../shared/overlay/overlay_controller.dart';
import 'router.dart';

/// 应用级通知引导：初始化通道、注册点击回调、处理冷启动点击。
///
/// 点击课表提醒 → 预填「时长 + 标签」并跳到探索页选路线。
class NotificationBootstrap extends ConsumerStatefulWidget {
  const NotificationBootstrap({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NotificationBootstrap> createState() =>
      _NotificationBootstrapState();
}

class _NotificationBootstrapState extends ConsumerState<NotificationBootstrap> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_initialize());
    });
  }

  Future<void> _initialize() async {
    final service = ref.read(notificationServiceProvider);
    await service.initialize(
      onTap: (String payload) => unawaited(_handlePayload(payload)),
    );
    final String? launchPayload = await service.takeLaunchPayload();
    if (launchPayload != null) await _handlePayload(launchPayload);
  }

  Future<void> _handlePayload(String payload) async {
    final ({String itemId, String? date})? tap = parseReminderPayload(payload);
    if (tap == null) return;
    final String itemId = tap.itemId;
    final String? date = tap.date;
    final String reference = date == null
        ? itemId
        : occurrenceKey(itemId: itemId, date: date);

    // 冷启动时日程流可能尚未就绪：等待首帧数据再匹配，避免静默丢弃点击。
    final List<PlanItem> items = await ref.read(planItemsProvider.future);
    PlanItem? item;
    for (final PlanItem candidate in items) {
      if (candidate.id == itemId) {
        item = candidate;
        break;
      }
    }
    if (item == null || !mounted) return;

    PlanOccurrence? occurrence;
    if (date != null) {
      final List<PlanOccurrenceOverride> overrides = await ref.read(
        planOccurrenceOverridesProvider.future,
      );
      final DateTime? original = tryParseDateKey(date);
      if (original != null && mounted) {
        occurrence = const PlanOccurrenceExpander()
            .forDate(
              items: <PlanItem>[item],
              overrides: overrides,
              date: original,
            )
            .where((PlanOccurrence o) => o.occurrenceId == reference)
            .firstOrNull;
      }
    }

    final DateTime now = ref.read(clockProvider)();
    ref
        .read(pendingScheduleDepartureProvider.notifier)
        .state = PendingScheduleDeparture(
      itemId: item.id,
      planOccurrenceId: occurrence?.occurrenceId,
      durationMinutes: occurrence?.durationMinutes ?? item.durationMinutes,
      tagId: occurrence?.tagId ?? item.tagId,
      createdAt: now,
    );
    unawaited(
      ref.read(focusStoreProvider).markPlanItemStarted(item.id, now: now),
    );
    ref.read(overlayControllerProvider.notifier).closeAll();
    ref.read(routerProvider).go(AppTab.explore.path);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
