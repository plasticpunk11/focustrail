import '../../core/l10n/app_locale_pref.dart';
import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 用户设置（单行表；字段与 Web 版对齐，另含移动端新增的常亮、课表开关）。
class UserSettings {
  const UserSettings({
    required this.theme,
    required this.mapStyle,
    required this.convertRate,
    required this.dailyGoalMinutes,
    required this.graceSeconds,
    required this.lockScreenCountsAsDistraction,
    required this.focusModeSync,
    this.scheduleEnabled = false,
    required this.animationQuality,
    required this.nickname,
    this.cloudSyncedEmail,
    this.lastSyncedAt,
    this.screenAlwaysOn = true,
    this.locale = AppLocalePref.system,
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
    scheduleEnabled: false,
    animationQuality: AnimationQuality.high,
    // 空串表示「未设置」：展示层回落当前语言默认名（见 displayNickname）。
    nickname: '',
    screenAlwaysOn: true,
  );

  factory UserSettings.fromJson(Map<String, dynamic> json) => UserSettings(
    theme: AppThemeMode.fromWire(jsonString(json['theme'], 'settings.theme')),
    mapStyle: MapStyle.fromWire(
      jsonString(json['mapStyle'], 'settings.mapStyle'),
    ),
    // 遗留 JSON 中的 convertRate 一律忽略：换算档位已废弃，按固定规则推进。
    convertRate: ConvertRate.rate100,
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
    scheduleEnabled: json['scheduleEnabled'] == null
        ? false
        : jsonBool(json['scheduleEnabled'], 'settings.scheduleEnabled'),
    animationQuality: AnimationQuality.fromWire(
      jsonString(json['animationQuality'], 'settings.animationQuality'),
    ),
    nickname: jsonString(json['nickname'], 'settings.nickname'),
    cloudSyncedEmail: jsonNullableString(json, 'cloudSyncedEmail'),
    lastSyncedAt: jsonNullableString(json, 'lastSyncedAt'),
    screenAlwaysOn: json['screenAlwaysOn'] == null
        ? true
        : jsonBool(json['screenAlwaysOn'], 'settings.screenAlwaysOn'),
    locale: json['locale'] == null
        ? AppLocalePref.system
        : AppLocalePref.fromWire(jsonString(json['locale'], 'settings.locale')),
  );

  final AppThemeMode theme;
  final MapStyle mapStyle;
  final ConvertRate convertRate;
  final int dailyGoalMinutes;

  /// 0 表示关闭分心宽限。
  final int graceSeconds;
  final bool lockScreenCountsAsDistraction;
  final bool focusModeSync;

  /// 课表提醒总开关（默认 false；本期只存不调度）。
  final bool scheduleEnabled;
  final AnimationQuality animationQuality;
  final String nickname;
  final String? cloudSyncedEmail;
  final String? lastSyncedAt;

  /// 移动端新增：专注时屏幕常亮（默认开启）。
  final bool screenAlwaysOn;

  /// 语言偏好（`system` = 跟随系统）。
  final AppLocalePref locale;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'theme': theme.wire,
    'mapStyle': mapStyle.wire,
    // convertRate 为遗留字段：里程换算已固定为 100 m/min（固定规则推进），
    // 不再序列化，读取时同样忽略（见 fromJson），与 ActiveFocusSnapshot 一致。
    'dailyGoalMinutes': dailyGoalMinutes,
    'graceSeconds': graceSeconds,
    'lockScreenCountsAsDistraction': lockScreenCountsAsDistraction,
    'focusModeSync': focusModeSync,
    'scheduleEnabled': scheduleEnabled,
    'animationQuality': animationQuality.wire,
    'nickname': nickname,
    if (cloudSyncedEmail != null) 'cloudSyncedEmail': cloudSyncedEmail,
    if (lastSyncedAt != null) 'lastSyncedAt': lastSyncedAt,
    'screenAlwaysOn': screenAlwaysOn,
    'locale': locale.wire,
  };

  UserSettings copyWith({
    AppThemeMode? theme,
    MapStyle? mapStyle,
    ConvertRate? convertRate,
    int? dailyGoalMinutes,
    int? graceSeconds,
    bool? lockScreenCountsAsDistraction,
    bool? focusModeSync,
    bool? scheduleEnabled,
    AnimationQuality? animationQuality,
    String? nickname,
    String? cloudSyncedEmail,
    String? lastSyncedAt,
    bool? screenAlwaysOn,
    AppLocalePref? locale,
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
    scheduleEnabled: scheduleEnabled ?? this.scheduleEnabled,
    animationQuality: animationQuality ?? this.animationQuality,
    nickname: nickname ?? this.nickname,
    cloudSyncedEmail: clearCloudSyncedEmail
        ? null
        : (cloudSyncedEmail ?? this.cloudSyncedEmail),
    lastSyncedAt: clearLastSyncedAt
        ? null
        : (lastSyncedAt ?? this.lastSyncedAt),
    screenAlwaysOn: screenAlwaysOn ?? this.screenAlwaysOn,
    locale: locale ?? this.locale,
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
      other.scheduleEnabled == scheduleEnabled &&
      other.animationQuality == animationQuality &&
      other.nickname == nickname &&
      other.cloudSyncedEmail == cloudSyncedEmail &&
      other.lastSyncedAt == lastSyncedAt &&
      other.screenAlwaysOn == screenAlwaysOn &&
      other.locale == locale;

  @override
  int get hashCode => deepHash(<Object?>[
    theme,
    mapStyle,
    convertRate,
    dailyGoalMinutes,
    graceSeconds,
    lockScreenCountsAsDistraction,
    focusModeSync,
    scheduleEnabled,
    animationQuality,
    nickname,
    cloudSyncedEmail,
    lastSyncedAt,
    screenAlwaysOn,
    locale,
  ]);
}
