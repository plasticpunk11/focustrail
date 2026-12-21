import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 环境声混音音量（0..1，9 声部）。
///
/// 旧配置只有 wind/stream/campfire/rain 四个键，读取时缺失键默认 0，向后兼容。
class AmbientMixLevels {
  const AmbientMixLevels({
    this.wind = 0,
    this.stream = 0,
    this.campfire = 0,
    this.rain = 0,
    this.birds = 0,
    this.footsteps = 0,
    this.leaves = 0,
    this.snowwind = 0,
    this.crickets = 0,
  });

  factory AmbientMixLevels.fromJson(Map<String, dynamic> json) =>
      AmbientMixLevels(
        wind: jsonDouble(json['wind'] ?? 0, 'ambientMix.wind'),
        stream: jsonDouble(json['stream'] ?? 0, 'ambientMix.stream'),
        campfire: jsonDouble(json['campfire'] ?? 0, 'ambientMix.campfire'),
        rain: jsonDouble(json['rain'] ?? 0, 'ambientMix.rain'),
        birds: jsonDouble(json['birds'] ?? 0, 'ambientMix.birds'),
        footsteps: jsonDouble(json['footsteps'] ?? 0, 'ambientMix.footsteps'),
        leaves: jsonDouble(json['leaves'] ?? 0, 'ambientMix.leaves'),
        snowwind: jsonDouble(json['snowwind'] ?? 0, 'ambientMix.snowwind'),
        crickets: jsonDouble(json['crickets'] ?? 0, 'ambientMix.crickets'),
      );

  final double wind;
  final double stream;
  final double campfire;
  final double rain;
  final double birds;
  final double footsteps;
  final double leaves;
  final double snowwind;
  final double crickets;

  double levelFor(AmbientSoundChannel channel) => switch (channel) {
    AmbientSoundChannel.wind => wind,
    AmbientSoundChannel.stream => stream,
    AmbientSoundChannel.campfire => campfire,
    AmbientSoundChannel.rain => rain,
    AmbientSoundChannel.birds => birds,
    AmbientSoundChannel.footsteps => footsteps,
    AmbientSoundChannel.leaves => leaves,
    AmbientSoundChannel.snowwind => snowwind,
    AmbientSoundChannel.crickets => crickets,
  };

  AmbientMixLevels withChannel(AmbientSoundChannel channel, double level) =>
      AmbientMixLevels(
        wind: channel == AmbientSoundChannel.wind ? level : wind,
        stream: channel == AmbientSoundChannel.stream ? level : stream,
        campfire: channel == AmbientSoundChannel.campfire ? level : campfire,
        rain: channel == AmbientSoundChannel.rain ? level : rain,
        birds: channel == AmbientSoundChannel.birds ? level : birds,
        footsteps: channel == AmbientSoundChannel.footsteps ? level : footsteps,
        leaves: channel == AmbientSoundChannel.leaves ? level : leaves,
        snowwind: channel == AmbientSoundChannel.snowwind ? level : snowwind,
        crickets: channel == AmbientSoundChannel.crickets ? level : crickets,
      );

  /// 是否有任一音源音量 > 0（用于判断是否采用默认白噪音）。
  bool get hasAnyChannel =>
      wind > 0.01 ||
      stream > 0.01 ||
      campfire > 0.01 ||
      rain > 0.01 ||
      birds > 0.01 ||
      footsteps > 0.01 ||
      leaves > 0.01 ||
      snowwind > 0.01 ||
      crickets > 0.01;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'wind': wind,
    'stream': stream,
    'campfire': campfire,
    'rain': rain,
    'birds': birds,
    'footsteps': footsteps,
    'leaves': leaves,
    'snowwind': snowwind,
    'crickets': crickets,
  };

  @override
  bool operator ==(Object other) =>
      other is AmbientMixLevels &&
      other.wind == wind &&
      other.stream == stream &&
      other.campfire == campfire &&
      other.rain == rain &&
      other.birds == birds &&
      other.footsteps == footsteps &&
      other.leaves == leaves &&
      other.snowwind == snowwind &&
      other.crickets == crickets;

  @override
  int get hashCode => deepHash(<Object?>[
    wind,
    stream,
    campfire,
    rain,
    birds,
    footsteps,
    leaves,
    snowwind,
    crickets,
  ]);
}

/// 出发配置。
class DepartureConfig {
  const DepartureConfig({
    required this.durationMinutes,
    required this.timerMode,
    required this.tagId,
    this.planOccurrenceId,
    required this.ambientSound,
    required this.ambientMix,
    required this.focusModeSync,
    required this.demoSpeedMultiplier,
    this.pomodoroFocusMinutes = 25,
    this.pomodoroBreakMinutes = 5,
    this.pomodoroCycles = 4,
    this.pomodoroLongBreakMinutes = 15,
  }) : assert(
         demoSpeedMultiplier == 1 || demoSpeedMultiplier == 60,
         'demoSpeedMultiplier 仅支持 1x / 60x', // i18n-ignore: 内部异常消息
       );

  factory DepartureConfig.fromJson(
    Map<String, dynamic> json,
  ) => DepartureConfig(
    durationMinutes: jsonInt(json['durationMinutes'], 'config.durationMinutes'),
    timerMode: TimerMode.fromWire(
      jsonString(json['timerMode'], 'config.timerMode'),
    ),
    tagId: jsonString(json['tagId'], 'config.tagId'),
    planOccurrenceId: jsonNullableString(json, 'planOccurrenceId'),
    ambientSound: AmbientSoundType.fromWire(
      jsonString(json['ambientSound'], 'config.ambientSound'),
    ),
    ambientMix: AmbientMixLevels.fromJson(
      jsonMap(json['ambientMix'], 'config.ambientMix'),
    ),
    focusModeSync: jsonBool(json['focusModeSync'], 'config.focusModeSync'),
    demoSpeedMultiplier: jsonInt(
      json['demoSpeedMultiplier'],
      'config.demoSpeedMultiplier',
    ),
    pomodoroFocusMinutes: json['pomodoroFocusMinutes'] == null
        ? 25
        : jsonInt(json['pomodoroFocusMinutes'], 'config.pomodoroFocusMinutes'),
    pomodoroBreakMinutes: json['pomodoroBreakMinutes'] == null
        ? 5
        : jsonInt(json['pomodoroBreakMinutes'], 'config.pomodoroBreakMinutes'),
    pomodoroCycles: json['pomodoroCycles'] == null
        ? 4
        : jsonInt(json['pomodoroCycles'], 'config.pomodoroCycles'),
    pomodoroLongBreakMinutes: json['pomodoroLongBreakMinutes'] == null
        ? 15
        : jsonInt(
            json['pomodoroLongBreakMinutes'],
            'config.pomodoroLongBreakMinutes',
          ),
  );

  final int durationMinutes;
  final TimerMode timerMode;
  final String tagId;
  final String? planOccurrenceId;
  final AmbientSoundType ambientSound;
  final AmbientMixLevels ambientMix;
  final bool focusModeSync;
  final int demoSpeedMultiplier;

  /// 番茄：行军时长（分钟）。
  final int pomodoroFocusMinutes;

  /// 番茄：短歇时长（分钟）。
  final int pomodoroBreakMinutes;

  /// 番茄：每轮数（达到后进入长歇）。
  final int pomodoroCycles;

  /// 番茄：长歇时长（分钟）。
  final int pomodoroLongBreakMinutes;

  /// 目标有效秒数（countdown 模式不设上限；番茄不设目标）。
  double? get plannedSeconds =>
      timerMode == TimerMode.countdown ? durationMinutes * 60.0 : null;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'durationMinutes': durationMinutes,
    'timerMode': timerMode.wire,
    'tagId': tagId,
    if (planOccurrenceId != null) 'planOccurrenceId': planOccurrenceId,
    'ambientSound': ambientSound.wire,
    'ambientMix': ambientMix.toJson(),
    'focusModeSync': focusModeSync,
    'demoSpeedMultiplier': demoSpeedMultiplier,
    if (timerMode == TimerMode.pomodoro) ...<String, Object?>{
      'pomodoroFocusMinutes': pomodoroFocusMinutes,
      'pomodoroBreakMinutes': pomodoroBreakMinutes,
      'pomodoroCycles': pomodoroCycles,
      'pomodoroLongBreakMinutes': pomodoroLongBreakMinutes,
    },
  };

  DepartureConfig copyWith({
    int? durationMinutes,
    TimerMode? timerMode,
    String? tagId,
    String? planOccurrenceId,
    AmbientSoundType? ambientSound,
    AmbientMixLevels? ambientMix,
    bool? focusModeSync,
    int? demoSpeedMultiplier,
    int? pomodoroFocusMinutes,
    int? pomodoroBreakMinutes,
    int? pomodoroCycles,
    int? pomodoroLongBreakMinutes,
  }) => DepartureConfig(
    durationMinutes: durationMinutes ?? this.durationMinutes,
    timerMode: timerMode ?? this.timerMode,
    tagId: tagId ?? this.tagId,
    planOccurrenceId: planOccurrenceId ?? this.planOccurrenceId,
    ambientSound: ambientSound ?? this.ambientSound,
    ambientMix: ambientMix ?? this.ambientMix,
    focusModeSync: focusModeSync ?? this.focusModeSync,
    demoSpeedMultiplier: demoSpeedMultiplier ?? this.demoSpeedMultiplier,
    pomodoroFocusMinutes: pomodoroFocusMinutes ?? this.pomodoroFocusMinutes,
    pomodoroBreakMinutes: pomodoroBreakMinutes ?? this.pomodoroBreakMinutes,
    pomodoroCycles: pomodoroCycles ?? this.pomodoroCycles,
    pomodoroLongBreakMinutes:
        pomodoroLongBreakMinutes ?? this.pomodoroLongBreakMinutes,
  );

  @override
  bool operator ==(Object other) =>
      other is DepartureConfig &&
      other.durationMinutes == durationMinutes &&
      other.timerMode == timerMode &&
      other.tagId == tagId &&
      other.planOccurrenceId == planOccurrenceId &&
      other.ambientSound == ambientSound &&
      other.ambientMix == ambientMix &&
      other.focusModeSync == focusModeSync &&
      other.demoSpeedMultiplier == demoSpeedMultiplier &&
      other.pomodoroFocusMinutes == pomodoroFocusMinutes &&
      other.pomodoroBreakMinutes == pomodoroBreakMinutes &&
      other.pomodoroCycles == pomodoroCycles &&
      other.pomodoroLongBreakMinutes == pomodoroLongBreakMinutes;

  @override
  int get hashCode => deepHash(<Object?>[
    durationMinutes,
    timerMode,
    tagId,
    planOccurrenceId,
    ambientSound,
    ambientMix,
    focusModeSync,
    demoSpeedMultiplier,
    pomodoroFocusMinutes,
    pomodoroBreakMinutes,
    pomodoroCycles,
    pomodoroLongBreakMinutes,
  ]);
}
