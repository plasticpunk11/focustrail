import 'equality.dart';
import 'json_utils.dart';

/// 一条路线上的一段叙事素材（每路线 4 段）。
class NarrativeSegment {
  const NarrativeSegment({
    required this.placeLabel,
    required this.weatherPool,
    required this.journalTitles,
    required this.sensoryDetails,
    required this.reflectionHooks,
    this.photoUrl = '',
    required this.photoCaptions,
    this.firstPersonLines = const <String>[],
  });

  factory NarrativeSegment.fromJson(
    Map<String, dynamic> json,
  ) => NarrativeSegment(
    placeLabel: jsonString(json['placeLabel'], 'segment.placeLabel'),
    weatherPool: jsonList(json['weatherPool'], 'segment.weatherPool')
        .map((Object? e) => jsonString(e, 'segment.weatherPool[]'))
        .toList(growable: false),
    journalTitles: jsonList(json['journalTitles'], 'segment.journalTitles')
        .map((Object? e) => jsonString(e, 'segment.journalTitles[]'))
        .toList(growable: false),
    sensoryDetails: jsonList(json['sensoryDetails'], 'segment.sensoryDetails')
        .map((Object? e) => jsonString(e, 'segment.sensoryDetails[]'))
        .toList(growable: false),
    reflectionHooks:
        jsonList(json['reflectionHooks'], 'segment.reflectionHooks')
            .map((Object? e) => jsonString(e, 'segment.reflectionHooks[]'))
            .toList(growable: false),
    // 通用叙事模板可以没有专属照片；结算时回退到当前路线封面。
    photoUrl: json['photoUrl'] == null
        ? ''
        : jsonString(json['photoUrl'], 'segment.photoUrl'),
    photoCaptions: jsonList(json['photoCaptions'], 'segment.photoCaptions')
        .map((Object? e) => jsonString(e, 'segment.photoCaptions[]'))
        .toList(growable: false),
    firstPersonLines:
        jsonListOrNull(json['firstPersonLines'], 'segment.firstPersonLines')
            ?.map((Object? e) => jsonString(e, 'segment.firstPersonLines[]'))
            .toList(growable: false) ??
        const <String>[],
  );

  final String placeLabel;
  final List<String> weatherPool;
  final List<String> journalTitles;
  final List<String> sensoryDetails;
  final List<String> reflectionHooks;
  final String photoUrl;
  final List<String> photoCaptions;

  /// 路线专属第一人称路途感受（首批 10 条路线；其余路线走通用池）。
  final List<String> firstPersonLines;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'placeLabel': placeLabel,
    'weatherPool': weatherPool,
    'journalTitles': journalTitles,
    'sensoryDetails': sensoryDetails,
    'reflectionHooks': reflectionHooks,
    'photoUrl': photoUrl,
    'photoCaptions': photoCaptions,
    if (firstPersonLines.isNotEmpty) 'firstPersonLines': firstPersonLines,
  };

  NarrativeSegment copyWith({
    String? placeLabel,
    List<String>? weatherPool,
    List<String>? journalTitles,
    List<String>? sensoryDetails,
    List<String>? reflectionHooks,
    String? photoUrl,
    List<String>? photoCaptions,
    List<String>? firstPersonLines,
  }) => NarrativeSegment(
    placeLabel: placeLabel ?? this.placeLabel,
    weatherPool: weatherPool ?? this.weatherPool,
    journalTitles: journalTitles ?? this.journalTitles,
    sensoryDetails: sensoryDetails ?? this.sensoryDetails,
    reflectionHooks: reflectionHooks ?? this.reflectionHooks,
    photoUrl: photoUrl ?? this.photoUrl,
    photoCaptions: photoCaptions ?? this.photoCaptions,
    firstPersonLines: firstPersonLines ?? this.firstPersonLines,
  );

  @override
  bool operator ==(Object other) =>
      other is NarrativeSegment &&
      other.placeLabel == placeLabel &&
      deepListEquals<String>(other.weatherPool, weatherPool) &&
      deepListEquals<String>(other.journalTitles, journalTitles) &&
      deepListEquals<String>(other.sensoryDetails, sensoryDetails) &&
      deepListEquals<String>(other.reflectionHooks, reflectionHooks) &&
      other.photoUrl == photoUrl &&
      deepListEquals<String>(other.photoCaptions, photoCaptions) &&
      deepListEquals<String>(other.firstPersonLines, firstPersonLines);

  @override
  int get hashCode => deepHash(<Object?>[
    placeLabel,
    weatherPool,
    journalTitles,
    sensoryDetails,
    reflectionHooks,
    photoUrl,
    photoCaptions,
    firstPersonLines,
  ]);
}
