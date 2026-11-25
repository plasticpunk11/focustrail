import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 奇遇明信片的调色板。
class EncounterPalette {
  const EncounterPalette({
    required this.skyTop,
    required this.skyBottom,
    required this.ridgeBack,
    required this.ridgeFront,
    required this.accent,
  });

  factory EncounterPalette.fromJson(Map<String, dynamic> json) =>
      EncounterPalette(
        skyTop: jsonString(json['skyTop'], 'palette.skyTop'),
        skyBottom: jsonString(json['skyBottom'], 'palette.skyBottom'),
        ridgeBack: jsonString(json['ridgeBack'], 'palette.ridgeBack'),
        ridgeFront: jsonString(json['ridgeFront'], 'palette.ridgeFront'),
        accent: jsonString(json['accent'], 'palette.accent'),
      );

  final String skyTop;
  final String skyBottom;
  final String ridgeBack;
  final String ridgeFront;
  final String accent;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'skyTop': skyTop,
    'skyBottom': skyBottom,
    'ridgeBack': ridgeBack,
    'ridgeFront': ridgeFront,
    'accent': accent,
  };

  EncounterPalette copyWith({
    String? skyTop,
    String? skyBottom,
    String? ridgeBack,
    String? ridgeFront,
    String? accent,
  }) => EncounterPalette(
    skyTop: skyTop ?? this.skyTop,
    skyBottom: skyBottom ?? this.skyBottom,
    ridgeBack: ridgeBack ?? this.ridgeBack,
    ridgeFront: ridgeFront ?? this.ridgeFront,
    accent: accent ?? this.accent,
  );

  @override
  bool operator ==(Object other) =>
      other is EncounterPalette &&
      other.skyTop == skyTop &&
      other.skyBottom == skyBottom &&
      other.ridgeBack == ridgeBack &&
      other.ridgeFront == ridgeFront &&
      other.accent == accent;

  @override
  int get hashCode =>
      deepHash(<Object?>[skyTop, skyBottom, ridgeBack, ridgeFront, accent]);
}

/// 里程碑奇遇（29 条静态目录数据）。
class TrailEncounter {
  const TrailEncounter({
    required this.id,
    required this.routeId,
    required this.milestoneIndex,
    required this.milestoneName,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.elevationM,
    required this.story,
    required this.motif,
    required this.cabinPropKey,
    required this.palette,
  });

  factory TrailEncounter.fromJson(Map<String, dynamic> json) => TrailEncounter(
    id: jsonString(json['id'], 'encounter.id'),
    routeId: jsonString(json['routeId'], 'encounter.routeId'),
    milestoneIndex: jsonInt(json['milestoneIndex'], 'encounter.milestoneIndex'),
    milestoneName: jsonString(json['milestoneName'], 'encounter.milestoneName'),
    kind: EncounterKind.fromWire(jsonString(json['kind'], 'encounter.kind')),
    title: jsonString(json['title'], 'encounter.title'),
    subtitle: jsonString(json['subtitle'], 'encounter.subtitle'),
    elevationM: jsonDouble(json['elevationM'], 'encounter.elevationM'),
    story: jsonString(json['story'], 'encounter.story'),
    motif: WildlifeMotif.fromWire(jsonString(json['motif'], 'encounter.motif')),
    cabinPropKey: CabinPropKey.fromWire(
      jsonString(json['cabinPropKey'], 'encounter.cabinPropKey'),
    ),
    palette: EncounterPalette.fromJson(
      jsonMap(json['palette'], 'encounter.palette'),
    ),
  );

  final String id;
  final String routeId;
  final int milestoneIndex;
  final String milestoneName;
  final EncounterKind kind;
  final String title;
  final String subtitle;
  final double elevationM;
  final String story;
  final WildlifeMotif motif;
  final CabinPropKey cabinPropKey;
  final EncounterPalette palette;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'routeId': routeId,
    'milestoneIndex': milestoneIndex,
    'milestoneName': milestoneName,
    'kind': kind.wire,
    'title': title,
    'subtitle': subtitle,
    'elevationM': elevationM,
    'story': story,
    'motif': motif.wire,
    'cabinPropKey': cabinPropKey.wire,
    'palette': palette.toJson(),
  };

  TrailEncounter copyWith({
    String? id,
    String? routeId,
    int? milestoneIndex,
    String? milestoneName,
    EncounterKind? kind,
    String? title,
    String? subtitle,
    double? elevationM,
    String? story,
    WildlifeMotif? motif,
    CabinPropKey? cabinPropKey,
    EncounterPalette? palette,
  }) => TrailEncounter(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    milestoneIndex: milestoneIndex ?? this.milestoneIndex,
    milestoneName: milestoneName ?? this.milestoneName,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    elevationM: elevationM ?? this.elevationM,
    story: story ?? this.story,
    motif: motif ?? this.motif,
    cabinPropKey: cabinPropKey ?? this.cabinPropKey,
    palette: palette ?? this.palette,
  );

  @override
  bool operator ==(Object other) =>
      other is TrailEncounter &&
      other.id == id &&
      other.routeId == routeId &&
      other.milestoneIndex == milestoneIndex &&
      other.milestoneName == milestoneName &&
      other.kind == kind &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.elevationM == elevationM &&
      other.story == story &&
      other.motif == motif &&
      other.cabinPropKey == cabinPropKey &&
      other.palette == palette;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    routeId,
    milestoneIndex,
    milestoneName,
    kind,
    title,
    subtitle,
    elevationM,
    story,
    motif,
    cabinPropKey,
    palette,
  ]);
}

/// 已解锁奇遇的持久化记录。
class UnlockedEncounter {
  const UnlockedEncounter({
    required this.encounterId,
    required this.routeId,
    required this.obtainedAt,
    required this.focusSecondsAtUnlock,
  });

  factory UnlockedEncounter.fromJson(Map<String, dynamic> json) =>
      UnlockedEncounter(
        encounterId: jsonString(json['encounterId'], 'unlocked.encounterId'),
        routeId: jsonString(json['routeId'], 'unlocked.routeId'),
        obtainedAt: jsonString(json['obtainedAt'], 'unlocked.obtainedAt'),
        focusSecondsAtUnlock: jsonDouble(
          json['focusSecondsAtUnlock'],
          'unlocked.focusSecondsAtUnlock',
        ),
      );

  final String encounterId;
  final String routeId;

  /// ISO-8601（UTC）。
  final String obtainedAt;
  final double focusSecondsAtUnlock;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'encounterId': encounterId,
    'routeId': routeId,
    'obtainedAt': obtainedAt,
    'focusSecondsAtUnlock': focusSecondsAtUnlock,
  };

  UnlockedEncounter copyWith({
    String? encounterId,
    String? routeId,
    String? obtainedAt,
    double? focusSecondsAtUnlock,
  }) => UnlockedEncounter(
    encounterId: encounterId ?? this.encounterId,
    routeId: routeId ?? this.routeId,
    obtainedAt: obtainedAt ?? this.obtainedAt,
    focusSecondsAtUnlock: focusSecondsAtUnlock ?? this.focusSecondsAtUnlock,
  );

  @override
  bool operator ==(Object other) =>
      other is UnlockedEncounter &&
      other.encounterId == encounterId &&
      other.routeId == routeId &&
      other.obtainedAt == obtainedAt &&
      other.focusSecondsAtUnlock == focusSecondsAtUnlock;

  @override
  int get hashCode => deepHash(<Object?>[
    encounterId,
    routeId,
    obtainedAt,
    focusSecondsAtUnlock,
  ]);
}
