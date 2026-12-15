import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/notification_permission.dart';
import '../../../data/providers.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/plan_item.dart';
import '../../../domain/models/plan_occurrence_override.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/journal_store.dart';

/// 设置页持久化动作集合。
///
/// 把 `FocusStore` 调用从 view 中收口，view 只保留展示与本地瞬态状态
/// （导出中 / 恢复中），便于单测与后续复用。
final Provider<SettingsActions> settingsActionsProvider =
    Provider<SettingsActions>((ref) => SettingsActions(ref));

class SettingsActions {
  const SettingsActions(this._ref);

  final Ref _ref;

  Future<void> update(UserSettings Function(UserSettings current) transform) =>
      _ref.read(focusStoreProvider).updateSettings(transform);

  /// 主题切换（底图随主题自动切换，无需联动样式字段）。
  Future<void> setTheme(AppThemeMode theme) =>
      update((UserSettings current) => current.copyWith(theme: theme));

  /// 请求系统通知权限；设置页按返回值决定是否开启提醒并提示失败。
  Future<bool> requestNotificationPermission() async {
    final NotificationPermissionStatus status = await _ref
        .read(notificationPermissionRequesterProvider)
        .request();
    return status == NotificationPermissionStatus.granted;
  }

  Future<void> replayOnboarding() =>
      _ref.read(focusStoreProvider).setHasSeenOnboarding(false);

  Future<int> restorePurchases() =>
      _ref.read(focusStoreProvider).restorePurchases();

  Future<void> resetDemoData() => _ref.read(focusStoreProvider).resetDemoData();

  Future<void> clearAllData() async {
    final JournalStore journal = _ref.read(journalStoreProvider);
    await _ref.read(focusStoreProvider).clearAllData();
    // IO 的白名单清表已包含旅记；Web 内存实现需要显式清空。
    await journal.clearAll();
  }

  /// 云同步连接（demo 语义：写入演示账号与同步时间）。
  Future<void> connectCloudSync() => update(
    (UserSettings current) => current.copyWith(
      cloudSyncedEmail: 'walker@focustrail.app',
      lastSyncedAt: DateTime.now().toUtc().toIso8601String(),
    ),
  );

  /// 云同步断开（demo 语义：清空账号与同步时间）。
  Future<void> disconnectCloudSync() => update(
    (UserSettings current) =>
        current.copyWith(clearCloudSyncedEmail: true, clearLastSyncedAt: true),
  );

  /// 组装导出备份 payload（不依赖 BuildContext，view 只负责分享与提示）。
  ///
  /// 全部集合读取「流的最新值」而不是内存缓存：冷启动直达设置页时缓存
  /// 可能未就绪，导出空数组会产出看似成功的坏备份（A3-settings-01）。
  Future<Map<String, Object?>> buildExportPayload() async {
    final List<Trek> treks = await _ref.read(treksProvider.future);
    final List<FocusSession> sessions = await _ref.read(
      sessionsProvider.future,
    );

    final List<FocusTag> tags = await _ref.read(focusTagsProvider.future);
    final List<PlanItem> planItems = await _ref.read(planItemsProvider.future);
    final List<PlanOccurrenceOverride> planOverrides = await _ref.read(
      planOccurrenceOverridesProvider.future,
    );
    final UserSettings settings = await _ref.read(settingsProvider.future);
    final AppStateData appState = await _ref.read(appStateProvider.future);

    final Set<String> unlockedRouteIds = await _ref.read(
      unlockedRouteIdsProvider.future,
    );
    final DateTime now = DateTime.now();

    return <String, Object?>{
      // 没有版本号的导出无法判断兼容性（A3-settings-05）。
      'schemaVersion': 1,
      'appVersion': const String.fromEnvironment(
        'FLUTTER_BUILD_NAME',
        defaultValue: 'dev',
      ),
      'exportedAt': now.toUtc().toIso8601String(),
      'settings': settings.toJson(),
      'appState': <String, Object?>{
        'hasSeenOnboarding': appState.hasSeenOnboarding,
        'isPro': appState.isPro,
        'streakDays': appState.streakDays,
        'lastActiveDate': appState.lastActiveDate,
        'lastTagId': appState.lastTagId,
        'lastTimerMode': appState.lastTimerMode.wire,
      },
      'focusTags': tags.map((FocusTag tag) => tag.toJson()).toList(),
      'treks': treks.map((Trek trek) => trek.toJson()).toList(),
      'sessions': sessions.map((FocusSession s) => s.toJson()).toList(),
      'planItems': planItems.map((PlanItem item) => item.toJson()).toList(),
      'planOccurrenceOverrides': planOverrides
          .map((PlanOccurrenceOverride o) => o.toJson())
          .toList(),
      'unlockedRouteIds': unlockedRouteIds.toList(),
    };
  }
}
