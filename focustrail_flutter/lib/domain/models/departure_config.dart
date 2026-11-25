import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 4 通道环境声混音音量（0..1）。
class AmbientMixLevels {
  const AmbientMixLevels({
    this.wind = 0,
    this.stream = 0,
    this.campfire = 0,
    this.rain = 0,
  });

  factory AmbientMixLevels.fromJson(Map<String, dynamic> json) =>
      AmbientMixLevels(
        wind: jsonDouble(json['wind'] ?? 0, 'ambientMix.wind'),
        stream: jsonDouble(json['stream'] ?? 0, 'ambientMix.stream'),
        campfire: jsonDouble(json['campfire'] ?? 0, 'ambientMix.campfire'),
        rain: jsonDouble(json['rain'] ?? 0, 'ambientMix.rain'),
      );

  final double wind;
  final double stream;
  final double campfire;
  final double rain;

  double levelFor(AmbientSoundChannel channel) => switch (channel) {
    AmbientSoundChannel.wind => wind,
    AmbientSoundChannel.stream => stream,
    AmbientSoundChannel.campfire => campfire,
    AmbientSoundChannel.rain => rain,
  };

  AmbientMixLevels withChannel(AmbientSoundChannel channel, double level) =>
      AmbientMixLevels(
        wind: channel == AmbientSoundChannel.wind ? level : wind,
        stream: channel == AmbientSoundChannel.stream ? level : stream,
        campfire: channel == AmbientSoundChannel.campfire ? level : campfire,
        rain: channel == AmbientSoundChannel.rain ? level : rain,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'wind': wind,
    'stream': stream,
    'campfire': campfire,
    'rain': rain,
  };

  @override
  bool operator ==(Object other) =>
      other is AmbientMixLevels &&
      other.wind == wind &&
      other.stream == stream &&
      other.campfire == campfire &&
      other.rain == rain;

  @override
  int get hashCode => deepHash(<Object?>[wind, stream, campfire, rain]);
}

/// 出发配置。
class DepartureConfig {
  const DepartureConfig({
    required this.durationMinutes,
    required this.timerMode,
    required this.tagId,
    required this.convertRate,
    required this.ambientSound,
    required this.ambientMix,
    required this.focusModeSync,
    required this.demoSpeedMultiplier,
  }) : assert(
         demoSpeedMultiplier == 1 || demoSpeedMultiplier == 60,
         'demoSpeedMultiplier 仅支持 1x / 60x',
       );

  factory DepartureConfig.fromJson(Map<String, dynamic> json) =>
      DepartureConfig(
        durationMinutes: jsonInt(
          json['durationMinutes'],
          'config.durationMinutes',
        ),
        timerMode: TimerMode.fromWire(
          jsonString(json['timerMode'], 'config.timerMode'),
        ),
        tagId: jsonString(json['tagId'], 'config.tagId'),
        convertRate: ConvertRate.fromWire(
          jsonInt(json['convertRate'], 'config.convertRate'),
        ),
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
      );

  final int durationMinutes;
  final TimerMode timerMode;
  final String tagId;
  final ConvertRate convertRate;
  final AmbientSoundType ambientSound;
  final AmbientMixLevels ambientMix;
  final bool focusModeSync;
  final int demoSpeedMultiplier;

  /// 目标有效秒数（countup 模式不设上限）。
  double? get plannedSeconds =>
      timerMode == TimerMode.countdown ? durationMinutes * 60.0 : null;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'durationMinutes': durationMinutes,
    'timerMode': timerMode.wire,
    'tagId': tagId,
    'convertRate': convertRate.metersPerMinute,
    'ambientSound': ambientSound.wire,
    'ambientMix': ambientMix.toJson(),
    'focusModeSync': focusModeSync,
    'demoSpeedMultiplier': demoSpeedMultiplier,
  };

  DepartureConfig copyWith({
    int? durationMinutes,
    TimerMode? timerMode,
    String? tagId,
    ConvertRate? convertRate,
    AmbientSoundType? ambientSound,
    AmbientMixLevels? ambientMix,
    bool? focusModeSync,
    int? demoSpeedMultiplier,
  }) => DepartureConfig(
    durationMinutes: durationMinutes ?? this.durationMinutes,
    timerMode: timerMode ?? this.timerMode,
    tagId: tagId ?? this.tagId,
    convertRate: convertRate ?? this.convertRate,
    ambientSound: ambientSound ?? this.ambientSound,
    ambientMix: ambientMix ?? this.ambientMix,
    focusModeSync: focusModeSync ?? this.focusModeSync,
    demoSpeedMultiplier: demoSpeedMultiplier ?? this.demoSpeedMultiplier,
  );

  @override
  bool operator ==(Object other) =>
      other is DepartureConfig &&
      other.durationMinutes == durationMinutes &&
      other.timerMode == timerMode &&
      other.tagId == tagId &&
      other.convertRate == convertRate &&
      other.ambientSound == ambientSound &&
      other.ambientMix == ambientMix &&
      other.focusModeSync == focusModeSync &&
      other.demoSpeedMultiplier == demoSpeedMultiplier;

  @override
  int get hashCode => deepHash(<Object?>[
    durationMinutes,
    timerMode,
    tagId,
    convertRate,
    ambientSound,
    ambientMix,
    focusModeSync,
    demoSpeedMultiplier,
  ]);
}
