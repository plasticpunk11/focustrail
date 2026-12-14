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
    this.seededAt,
  });

  /// 真实新用户的初始状态（与表默认值一致，全 0）。
  factory AppStateData.empty() => const AppStateData(
    hasSeenOnboarding: false,
    isPro: false,
    streakDays: 0,
    lastActiveDate: '',
    lastTagId: 'tag-work',
    lastTimerMode: TimerMode.countdown,
  );

  /// 演示状态（Web 预览 / 测试用：已跑 5 天）。生产首启禁止使用。
  factory AppStateData.demo() => const AppStateData(
    hasSeenOnboarding: false,
    isPro: false,
    streakDays: 5,
    lastActiveDate: '',
    lastTagId: 'tag-work',
    lastTimerMode: TimerMode.countdown,
  );

  /// 兼容旧调用：历史上 `initial()` 返回的是「演示已跑 5 天」的状态，
  /// 名字会误导真实首启路径。新代码请用 `empty()` / `demo()`。
  // i18n-ignore: 开发提示（@Deprecated 注解，不渲染到界面）
  @Deprecated('用 AppStateData.demo()（演示）或 AppStateData.empty()（真实首启）')
  factory AppStateData.initial() => AppStateData.demo();

  final bool hasSeenOnboarding;
  final bool isPro;
  final int streakDays;
  final String lastActiveDate;
  final String lastTagId;
  final TimerMode lastTimerMode;
  final ActiveFocusSnapshot? activeFocusSnapshot;

  /// 课表条目「当天已出发」记录：`blockId -> yyyy-MM-dd`，用于提醒抑制。
  final Map<String, String> planStarted;

  /// 安装级首启标记（ISO 8601）；NULL = 从未铺底。
  final String? seededAt;

  /// `planStarted` 的值签名：供 Riverpod `select` 做值比较
  /// （Map 每次解码都是新实例，直接 select 会退化成「每次都变」）。
  String get planStartedSignature {
    final List<String> entries =
        planStarted.entries
            .map((MapEntry<String, String> e) => '${e.key}=${e.value}')
            .toList()
          ..sort();
    return entries.join('&');
  }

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
    String? seededAt,
    bool clearSeededAt = false,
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
    seededAt: clearSeededAt ? null : (seededAt ?? this.seededAt),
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
      deepMapEquals<String, String>(other.planStarted, planStarted) &&
      other.seededAt == seededAt;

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
    seededAt,
  ]);
}
