import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/active_focus_snapshot.dart';
import '../../domain/models/app_state_data.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/user_settings.dart';
import '../../domain/support/date_key.dart';

/// Web 预览用的内存态应用状态（不落库，刷新后回到首启）。
class WebMemoryAppState extends Notifier<AppStateData> {
  @override
  AppStateData build() => AppStateData.initial();

  void markOnboardingComplete() {
    state = state.copyWith(hasSeenOnboarding: true);
  }

  void setHasSeenOnboarding(bool value) {
    state = state.copyWith(hasSeenOnboarding: value);
  }

  void setPro(bool value) {
    state = state.copyWith(isPro: value);
  }

  /// 重置为初始演示状态（Web 预览无 seed：等同清空并保持已看过引导）。
  void resetForDemo() {
    state = AppStateData.initial().copyWith(hasSeenOnboarding: true);
  }

  void saveSnapshot(ActiveFocusSnapshot snapshot) {
    state = state.copyWith(activeFocusSnapshot: snapshot);
  }

  void clearSnapshot() {
    state = state.copyWith(clearActiveFocusSnapshot: true);
  }

  void setLastTagId(String tagId) {
    state = state.copyWith(lastTagId: tagId);
  }

  String get lastTagId => state.lastTagId;

  String get lastActiveDate => state.lastActiveDate;

  int get streakDays => state.streakDays;

  void setDeparturePrefs(String tagId, TimerMode timerMode) {
    state = state.copyWith(lastTagId: tagId, lastTimerMode: timerMode);
  }

  /// 记录课表条目「当天已出发」（内存态）。
  void markPlanStarted(String itemId, {DateTime? now}) {
    final String today = dateKey((now ?? DateTime.now()).toLocal());
    final Map<String, String> next = <String, String>{
      for (final MapEntry<String, String> e in state.planStarted.entries)
        if (e.value == today) e.key: e.value,
    };
    next[itemId] = today;
    state = state.copyWith(planStarted: next);
  }

  void applySettlement({
    required int streakDays,
    required String lastActiveDate,
  }) {
    state = state.copyWith(
      streakDays: streakDays,
      lastActiveDate: lastActiveDate,
      clearActiveFocusSnapshot: true,
    );
  }
}

class WebMemorySettings extends Notifier<UserSettings> {
  @override
  UserSettings build() => UserSettings.defaults();

  void update(UserSettings Function(UserSettings current) transform) {
    state = transform(state);
  }
}

final NotifierProvider<WebMemoryAppState, AppStateData>
webMemoryAppStateProvider = NotifierProvider<WebMemoryAppState, AppStateData>(
  WebMemoryAppState.new,
);

final NotifierProvider<WebMemorySettings, UserSettings>
webMemorySettingsProvider = NotifierProvider<WebMemorySettings, UserSettings>(
  WebMemorySettings.new,
);
