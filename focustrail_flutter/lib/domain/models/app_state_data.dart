import 'active_focus_snapshot.dart';
import 'enums.dart';
import 'equality.dart';

/// 单行应用状态（`app_state` 表的内存模型）。
class AppStateData {
  const AppStateData({
    required this.hasSeenOnboarding,
    required this.isPro,
    required this.streakDays,
    required this.lastActiveDate,
    required this.lastTagId,
    required this.lastTimerMode,
    this.activeFocusSnapshot,
    this.planStarted = const <String, String>{},
  });

  factory AppStateData.initial() => const AppStateData(
    hasSeenOnboarding: false,
    isPro: false,
    streakDays: 5,
    lastActiveDate: '',
    lastTagId: 'tag-work',
    lastTimerMode: TimerMode.countdown,
  );

  final bool hasSeenOnboarding;
  final bool isPro;
  final int streakDays;
  final String lastActiveDate;
  final String lastTagId;
  final TimerMode lastTimerMode;
  final ActiveFocusSnapshot? activeFocusSnapshot;

  /// 课表条目「当天已出发」记录：`blockId -> yyyy-MM-dd`，用于提醒抑制。
  final Map<String, String> planStarted;

  AppStateData copyWith({
    bool? hasSeenOnboarding,
    bool? isPro,
    int? streakDays,
    String? lastActiveDate,
    String? lastTagId,
    TimerMode? lastTimerMode,
    ActiveFocusSnapshot? activeFocusSnapshot,
    bool clearActiveFocusSnapshot = false,
    Map<String, String>? planStarted,
  }) => AppStateData(
    hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
    isPro: isPro ?? this.isPro,
    streakDays: streakDays ?? this.streakDays,
    lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    lastTagId: lastTagId ?? this.lastTagId,
    lastTimerMode: lastTimerMode ?? this.lastTimerMode,
    activeFocusSnapshot: clearActiveFocusSnapshot
        ? null
        : (activeFocusSnapshot ?? this.activeFocusSnapshot),
    planStarted: planStarted ?? this.planStarted,
  );

  @override
  bool operator ==(Object other) =>
      other is AppStateData &&
      other.hasSeenOnboarding == hasSeenOnboarding &&
      other.isPro == isPro &&
      other.streakDays == streakDays &&
      other.lastActiveDate == lastActiveDate &&
      other.lastTagId == lastTagId &&
      other.lastTimerMode == lastTimerMode &&
      other.activeFocusSnapshot == activeFocusSnapshot &&
      deepMapEquals<String, String>(other.planStarted, planStarted);

  @override
  int get hashCode => deepHash(<Object?>[
    hasSeenOnboarding,
    isPro,
    streakDays,
    lastActiveDate,
    lastTagId,
    lastTimerMode,
    activeFocusSnapshot,
    planStarted,
  ]);
}
