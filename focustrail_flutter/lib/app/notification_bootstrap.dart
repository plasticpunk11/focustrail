import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/navigation/app_tab.dart';
import '../core/overlay/overlay_controller.dart';
import '../core/services/notification_providers.dart';
import '../core/services/pending_schedule_departure.dart';
import '../data/providers.dart';
import '../domain/models/plan_block.dart';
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
  static const String _prefix = 'schedule:';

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
    if (!payload.startsWith(_prefix)) return;
    final String blockId = payload.substring(_prefix.length);

    // 冷启动时课表流可能尚未就绪：等待首帧数据再匹配，避免静默丢弃点击。
    final List<PlanBlock> blocks = await ref.read(planBlocksProvider.future);
    PlanBlock? block;
    for (final PlanBlock b in blocks) {
      if (b.id == blockId) {
        block = b;
        break;
      }
    }
    if (block == null || !block.isPlan) return;

    final DateTime now = ref.read(clockProvider)();
    ref.read(pendingScheduleDepartureProvider.notifier).state =
        PendingScheduleDeparture(
          blockId: block.id,
          durationMinutes: block.durationMinutes,
          tagId: block.tagId,
          createdAt: now,
        );
    unawaited(
      ref
          .read(focusStoreProvider)
          .markPlanBlockStarted(block.id, now: now),
    );
    ref.read(overlayControllerProvider.notifier).closeAll();
    ref.read(routerProvider).go(AppTab.explore.path);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}