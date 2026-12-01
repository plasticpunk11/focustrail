import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 用户设置（单行表；字段与 Web 版对齐，另含移动端新增的常亮开关）。
class UserSettings {
  const UserSettings({
    required this.theme,
    required this.mapStyle,
    required this.convertRate,
    required this.dailyGoalMinutes,
    required this.graceSeconds,
    required this.lockScreenCountsAsDistraction,
    required this.focusModeSync,
    required this.dailyReminderEnabled,
    required this.dailyReminderTime,
    required this.animationQuality,
    required this.nickname,
    this.cloudSyncedEmail,
    this.lastSyncedAt,
    this.screenAlwaysOn = true,
  });

  /// Web `createInitialState().settings` 的默认值。
  /// 默认采用浅色（明亮黑白）主题，与当前重设计方向一致。
  factory UserSettings.defaults() => const UserSettings(
    theme: AppThemeMode.light,
    mapStyle: MapStyle.auto,
    convertRate: ConvertRate.rate100,
    dailyGoalMinutes: 60,
    graceSeconds: 20,
    lockScreenCountsAsDistraction: true,
    focusModeSync: true,
    dailyReminderEnabled: false,
    dailyReminderTime: '21:00',
    animationQuality: AnimationQuality.high,
    nickname: '山行者',
    screenAlwaysOn: true,
  );

  factory UserSettings.fromJson(Map<String, dynamic> json) => UserSettings(
    theme: AppThemeMode.fromWire(jsonString(json['theme'], 'settings.theme')),
    mapStyle: MapStyle.fromWire(
      jsonString(json['mapStyle'], 'settings.mapStyle'),
    ),
    convertRate: ConvertRate.fromWire(
      jsonInt(json['convertRate'], 'settings.convertRate'),
    ),
    dailyGoalMinutes: jsonInt(
      json['dailyGoalMinutes'],
      'settings.dailyGoalMinutes',
    ),
    graceSeconds: jsonInt(json['graceSeconds'], 'settings.graceSeconds'),
    lockScreenCountsAsDistraction: jsonBool(
      json['lockScreenCountsAsDistraction'],
      'settings.lockScreenCountsAsDistraction',
    ),
    focusModeSync: jsonBool(json['focusModeSync'], 'settings.focusModeSync'),
    dailyReminderEnabled: jsonBool(
      json['dailyReminderEnabled'],
      'settings.dailyReminderEnabled',
    ),
    dailyReminderTime: jsonString(
      json['dailyReminderTime'],
      'settings.dailyReminderTime',
    ),
    animationQuality: AnimationQuality.fromWire(
      jsonString(json['animationQuality'], 'settings.animationQuality'),
    ),
    nickname: jsonString(json['nickname'], 'settings.nickname'),
    cloudSyncedEmail: jsonNullableString(json, 'cloudSyncedEmail'),
    lastSyncedAt: jsonNullableString(json, 'lastSyncedAt'),
    screenAlwaysOn: json['screenAlwaysOn'] == null
        ? true
        : jsonBool(json['screenAlwaysOn'], 'settings.screenAlwaysOn'),
  );

  final AppThemeMode theme;
  final MapStyle mapStyle;
  final ConvertRate convertRate;
  final int dailyGoalMinutes;

  /// 0 表示关闭分心宽限。
  final int graceSeconds;
  final bool lockScreenCountsAsDistraction;
  final bool focusModeSync;
  final bool dailyReminderEnabled;
  final String dailyReminderTime;
  final AnimationQuality animationQuality;
  final String nickname;
  final String? cloudSyncedEmail;
  final String? lastSyncedAt;

  /// 移动端新增：专注时屏幕常亮（默认开启）。
  final bool screenAlwaysOn;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'theme': theme.wire,
    'mapStyle': mapStyle.wire,
    'convertRate': convertRate.metersPerMinute,
    'dailyGoalMinutes': dailyGoalMinutes,
    'graceSeconds': graceSeconds,
    'lockScreenCountsAsDistraction': lockScreenCountsAsDistraction,
    'focusModeSync': focusModeSync,
    'dailyReminderEnabled': dailyReminderEnabled,
    'dailyReminderTime': dailyReminderTime,
    'animationQuality': animationQuality.wire,
    'nickname': nickname,
    if (cloudSyncedEmail != null) 'cloudSyncedEmail': cloudSyncedEmail,
    if (lastSyncedAt != null) 'lastSyncedAt': lastSyncedAt,
    'screenAlwaysOn': screenAlwaysOn,
  };

  UserSettings copyWith({
    AppThemeMode? theme,
    MapStyle? mapStyle,
    ConvertRate? convertRate,
    int? dailyGoalMinutes,
    int? graceSeconds,
    bool? lockScreenCountsAsDistraction,
    bool? focusModeSync,
    bool? dailyReminderEnabled,
    String? dailyReminderTime,
    AnimationQuality? animationQuality,
    String? nickname,
    String? cloudSyncedEmail,
    String? lastSyncedAt,
    bool? screenAlwaysOn,
    bool clearCloudSyncedEmail = false,
    bool clearLastSyncedAt = false,
  }) => UserSettings(
    theme: theme ?? this.theme,
    mapStyle: mapStyle ?? this.mapStyle,
    convertRate: convertRate ?? this.convertRate,
    dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
    graceSeconds: graceSeconds ?? this.graceSeconds,
    lockScreenCountsAsDistraction:
        lockScreenCountsAsDistraction ?? this.lockScreenCountsAsDistraction,
    focusModeSync: focusModeSync ?? this.focusModeSync,
    dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
    dailyReminderTime: dailyReminderTime ?? this.dailyReminderTime,
    animationQuality: animationQuality ?? this.animationQuality,
    nickname: nickname ?? this.nickname,
    cloudSyncedEmail: clearCloudSyncedEmail
        ? null
        : (cloudSyncedEmail ?? this.cloudSyncedEmail),
    lastSyncedAt: clearLastSyncedAt
        ? null
        : (lastSyncedAt ?? this.lastSyncedAt),
    screenAlwaysOn: screenAlwaysOn ?? this.screenAlwaysOn,
  );

  @override
  bool operator ==(Object other) =>
      other is UserSettings &&
      other.theme == theme &&
      other.mapStyle == mapStyle &&
      other.convertRate == convertRate &&
      other.dailyGoalMinutes == dailyGoalMinutes &&
      other.graceSeconds == graceSeconds &&
      other.lockScreenCountsAsDistraction == lockScreenCountsAsDistraction &&
      other.focusModeSync == focusModeSync &&
      other.dailyReminderEnabled == dailyReminderEnabled &&
      other.dailyReminderTime == dailyReminderTime &&
      other.animationQuality == animationQuality &&
      other.nickname == nickname &&
      other.cloudSyncedEmail == cloudSyncedEmail &&
      other.lastSyncedAt == lastSyncedAt &&
      other.screenAlwaysOn == screenAlwaysOn;

  @override
  int get hashCode => deepHash(<Object?>[
    theme,
    mapStyle,
    convertRate,
    dailyGoalMinutes,
    graceSeconds,
    lockScreenCountsAsDistraction,
    focusModeSync,
    dailyReminderEnabled,
    dailyReminderTime,
    animationQuality,
    nickname,
    cloudSyncedEmail,
    lastSyncedAt,
    screenAlwaysOn,
  ]);
}
