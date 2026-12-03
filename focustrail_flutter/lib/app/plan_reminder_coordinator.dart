import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/services/notification_providers.dart';
import '../data/providers.dart';
import '../domain/models/app_state_data.dart';
import '../domain/models/focus_tag.dart';
import '../domain/models/plan_block.dart';
import '../domain/models/plan_reminder_request.dart';
import '../domain/models/user_settings.dart';
import '../domain/services/plan_reminder_planner.dart';

/// 监听课表 / 开关 / 会话 / 标签变化，重排课表提醒。
///
/// 由 `AppShell` 常驻 watch 以保持存活；数据变化时按最新状态重排。
class PlanReminderCoordinator extends Notifier<int> {
  /// 串行化重排，避免启动时多次并发「先取消再排」交错留下幽灵提醒。
  Future<void> _tail = Future<void>.value();

  @override
  int build() {
    ref.listen(planBlocksProvider, (_, _) => _reschedule());
    ref.listen(settingsProvider, (_, _) => _reschedule());
    ref.listen(appStateProvider, (_, _) => _reschedule());
    ref.listen(focusTagsProvider, (_, _) => _reschedule());
    Future<void>.microtask(_reschedule);
    return 0;
  }

  void _reschedule() {
    _tail = _tail.then((_) => _doReschedule());
  }

  Future<void> _doReschedule() async {
    final List<PlanBlock> blocks =
        ref.read(planBlocksProvider).valueOrNull ?? const <PlanBlock>[];
    final UserSettings settings =
        ref.read(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final AppStateData? state = ref.read(appStateProvider).valueOrNull;
    final List<FocusTag> tags =
        ref.read(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    final DateTime now = ref.read(clockProvider)();
    final Map<String, String> tagNames = <String, String>{
      for (final FocusTag tag in tags) tag.id: tag.name,
    };

    final List<PlanReminderRequest> requests = const PlanReminderPlanner()
        .build(
          blocks: blocks,
          enabled: settings.scheduleEnabled,
          now: now,
          startedByBlock: state?.planStarted ?? const <String, String>{},
          inFocus: state?.activeFocusSnapshot != null,
          tagNameOf: (String? tagId) => tagNames[tagId] ?? '专注',
        );

    await ref.read(notificationServiceProvider).schedulePlanReminders(requests);
  }
}

final NotifierProvider<PlanReminderCoordinator, int>
planReminderCoordinatorProvider =
    NotifierProvider<PlanReminderCoordinator, int>(PlanReminderCoordinator.new);