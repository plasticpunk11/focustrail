import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/l10n/focus_tag_label.dart';
import '../core/services/notification_providers.dart';
import '../data/providers.dart';
import '../domain/models/app_state_data.dart';
import '../domain/models/focus_session.dart';
import '../domain/models/focus_tag.dart';
import '../domain/models/plan_item.dart';
import '../domain/models/plan_occurrence_override.dart';
import '../domain/models/plan_reminder_request.dart';
import '../domain/models/user_settings.dart';
import '../domain/services/plan_reminder_planner.dart';
import '../l10n/generated/app_localizations.dart';

/// 监听课表 / 开关 / 会话 / 标签变化，重排课表提醒。
///
/// 由 `AppShell` 常驻 watch 以保持存活；数据变化时按最新状态重排。
class PlanReminderCoordinator extends Notifier<int> {
  /// 串行化重排，避免启动时多次并发「先取消再排」交错留下幽灵提醒。
  Future<void> _tail = Future<void>.value();

  @override
  int build() {
    ref.listen(planItemsProvider, (_, _) => _reschedule());
    ref.listen(planOccurrenceOverridesProvider, (_, _) => _reschedule());
    ref.listen(sessionsProvider, (_, _) => _reschedule());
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
    final List<PlanItem> items =
        ref.read(planItemsProvider).valueOrNull ?? const <PlanItem>[];
    final List<PlanOccurrenceOverride> overrides =
        ref.read(planOccurrenceOverridesProvider).valueOrNull ??
        const <PlanOccurrenceOverride>[];
    final UserSettings settings =
        ref.read(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final AppStateData? state = ref.read(appStateProvider).valueOrNull;
    final List<FocusTag> tags =
        ref.read(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    final List<FocusSession> sessions =
        ref.read(sessionsProvider).valueOrNull ?? const <FocusSession>[];
    final DateTime now = ref.read(clockProvider)();
    final Locale locale = ref.read(catalogLocaleProvider) ?? const Locale('zh');
    final AppLocalizations l10n = lookupAppLocalizations(locale);

    final List<PlanReminderRequest> requests = const PlanReminderPlanner()
        .build(
          items: items,
          overrides: overrides,
          sessions: sessions,
          enabled: settings.scheduleEnabled,
          now: now,
          startedByItem: state?.planStarted ?? const <String, String>{},
          inFocus: state?.activeFocusSnapshot != null,
          // 内置标签按 id 查 ARB（D6），自定义标签用 DB name。
          tagNameOf: (String? tagId) {
            for (final FocusTag tag in tags) {
              if (tag.id == tagId) return focusTagLabel(l10n, tag);
            }
            return l10n.focusDefaultTagName;
          },
          copyOf: (String tag, int minutes) => (
            title: l10n.planReminderTitle(tag),
            body: l10n.planReminderBody(tag, minutes),
          ),
        );

    await ref.read(notificationServiceProvider).schedulePlanReminders(requests);
  }
}

final NotifierProvider<PlanReminderCoordinator, int>
planReminderCoordinatorProvider =
    NotifierProvider<PlanReminderCoordinator, int>(PlanReminderCoordinator.new);
