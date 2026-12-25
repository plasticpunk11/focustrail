import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../data/providers.dart';
import '../domain/models/active_focus_snapshot.dart';
import '../domain/models/app_state_data.dart';
import '../domain/models/enums.dart';
import '../domain/models/focus_session.dart';
import '../domain/models/focus_tag.dart';
import '../domain/models/plan_item.dart';
import '../domain/models/plan_occurrence_override.dart';
import '../domain/models/plan_reminder_request.dart';
import '../domain/models/user_settings.dart';
import '../domain/services/plan_reminder_planner.dart';
import '../l10n/generated/app_localizations.dart';
import '../shared/l10n/focus_tag_label.dart';
import '../shared/notifications/notification_providers.dart';

/// 监听课表 / 开关 / 会话 / 标签变化，重排课表提醒。
///
/// 由 `AppShell` 常驻 watch 以保持存活；数据变化时按最新状态重排。
///
/// 纯副作用协调器：Riverpod 2.x 没有「无状态可存活监听器」的一等表达，
/// 过去借 `Notifier<int>` 的壳、state 恒为 0 且无人消费；这里用普通类承载，
/// 监听在构造时注册（A4-05）。
class PlanReminderCoordinator {
  PlanReminderCoordinator(this._ref) {
    _ref.listen(planItemsProvider, (_, _) => _reschedule());
    _ref.listen(planOccurrenceOverridesProvider, (_, _) => _reschedule());
    _ref.listen(sessionsProvider, (_, _) => _reschedule());
    _ref.listen(settingsProvider, (_, _) => _reschedule());
    // 只关心两类低频语义字段；快照每 5 s 写一次，整行监听会造成重排风暴。
    _ref.listen(
      appStateProvider.select(
        (AsyncValue<AppStateData> v) => v.valueOrNull?.planStartedSignature,
      ),
      (_, _) => _reschedule(),
    );
    _ref.listen(
      appStateProvider.select(
        (AsyncValue<AppStateData> v) =>
            v.valueOrNull?.activeFocusSnapshot != null,
      ),
      (_, _) => _reschedule(),
    );
    _ref.listen(focusTagsProvider, (_, _) => _reschedule());
    Future<void>.microtask(_reschedule);
  }

  final Ref _ref;

  /// 串行化重排，避免启动时多次并发「先取消再排」交错留下幽灵提醒。
  Future<void> _tail = Future<void>.value();

  void _reschedule() {
    // 串行链必须自带错误兜底：任一环抛出都会让 `_tail` 变成 rejected，
    // 之后所有 `.then` 静默跳过（提醒从此不再重排，A3-schedule-01）。
    _tail = _tail.then((_) => _doReschedule()).catchError((
      Object error,
      StackTrace stack,
    ) {
      // i18n-ignore: 内部日志
      debugPrint('PlanReminderCoordinator: 重排提醒失败 $error');
    });
  }

  Future<void> _doReschedule() async {
    final List<PlanItem> items =
        _ref.read(planItemsProvider).valueOrNull ?? const <PlanItem>[];
    final List<PlanOccurrenceOverride> overrides =
        _ref.read(planOccurrenceOverridesProvider).valueOrNull ??
        const <PlanOccurrenceOverride>[];
    final UserSettings settings =
        _ref.read(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final AppStateData? state = _ref.read(appStateProvider).valueOrNull;
    final List<FocusTag> tags =
        _ref.read(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    final List<FocusSession> sessions =
        _ref.read(sessionsProvider).valueOrNull ?? const <FocusSession>[];
    final DateTime now = _ref.read(clockProvider)();
    final Locale locale =
        _ref.read(catalogLocaleProvider) ?? const Locale('zh');
    final AppLocalizations l10n = lookupAppLocalizations(locale);

    // 倒计时专注：把提醒顺延到「预计结束时刻」，避免专注期间到点的提醒被
    // 整体取消后不再补发（A3-schedule-02）。
    DateTime? focusEndAt;
    final ActiveFocusSnapshot? snapshot = state?.activeFocusSnapshot;
    if (snapshot != null && snapshot.config.timerMode != TimerMode.countup) {
      final int plannedSeconds = snapshot.config.durationMinutes * 60;
      final int remainingSeconds = (plannedSeconds - snapshot.effectiveSeconds)
          .ceil()
          .clamp(0, plannedSeconds);
      focusEndAt = now.add(Duration(seconds: remainingSeconds));
    }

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
          focusEndAt: focusEndAt,
        );

    await _ref
        .read(notificationServiceProvider)
        .schedulePlanReminders(requests);
  }
}

final Provider<PlanReminderCoordinator> planReminderCoordinatorProvider =
    Provider<PlanReminderCoordinator>(PlanReminderCoordinator.new);
