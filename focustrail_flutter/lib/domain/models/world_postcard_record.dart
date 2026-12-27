import 'equality.dart';
import 'json_utils.dart';

/// 已生成的世界明信片记录（`world_postcards` 表的内存模型）。
class WorldPostcardRecord {
  const WorldPostcardRecord({
    required this.id,
    required this.routeId,
    required this.trekId,
    required this.completionCount,
    required this.placeId,
    this.eventId,
    this.templateId,
    this.note,
    this.phraseId,
    this.effectiveSeconds = 0,
    this.frontText,
    required this.createdAt,
    this.savedAt,
  });

  factory WorldPostcardRecord.fromJson(Map<String, dynamic> json) =>
      WorldPostcardRecord(
        id: jsonString(json['id'], 'worldPostcard.id'),
        routeId: jsonString(json['routeId'], 'worldPostcard.routeId'),
        trekId: jsonString(json['trekId'], 'worldPostcard.trekId'),
        completionCount: jsonInt(
          json['completionCount'],
          'worldPostcard.completionCount',
        ),
        placeId: jsonString(json['placeId'], 'worldPostcard.placeId'),
        eventId: jsonStringOrNull(json['eventId'], 'worldPostcard.eventId'),
        templateId: jsonStringOrNull(
          json['templateId'],
          'worldPostcard.templateId',
        ),
        note: jsonStringOrNull(json['note'], 'worldPostcard.note'),
        phraseId: jsonStringOrNull(json['phraseId'], 'worldPostcard.phraseId'),
        effectiveSeconds: json['effectiveSeconds'] == null
            ? 0
            : jsonDouble(
                json['effectiveSeconds'],
                'worldPostcard.effectiveSeconds',
              ),
        frontText: jsonStringOrNull(
          json['frontText'],
          'worldPostcard.frontText',
        ),
        createdAt: jsonString(json['createdAt'], 'worldPostcard.createdAt'),
        savedAt: jsonStringOrNull(json['savedAt'], 'worldPostcard.savedAt'),
      );

  final String id;
  final String routeId;
  final String trekId;
  final int completionCount;
  final String placeId;
  final String? eventId;
  final String? templateId;
  final String? note;
  final String? phraseId;
  final double effectiveSeconds;
  final String? frontText;
  final String createdAt;
  final String? savedAt;

  bool get isSaved => savedAt != null;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'routeId': routeId,
    'trekId': trekId,
    'completionCount': completionCount,
    'placeId': placeId,
    if (eventId != null) 'eventId': eventId,
    if (templateId != null) 'templateId': templateId,
    if (note != null) 'note': note,
    if (phraseId != null) 'phraseId': phraseId,
    'effectiveSeconds': effectiveSeconds,
    if (frontText != null) 'frontText': frontText,
    'createdAt': createdAt,
    if (savedAt != null) 'savedAt': savedAt,
  };

  WorldPostcardRecord copyWith({
    String? id,
    String? routeId,
    String? trekId,
    int? completionCount,
    String? placeId,
    String? eventId,
    String? templateId,
    String? note,
    String? phraseId,
    double? effectiveSeconds,
    String? frontText,
    String? createdAt,
    String? savedAt,
    bool clearEventId = false,
    bool clearTemplateId = false,
    bool clearNote = false,
    bool clearPhraseId = false,
    bool clearFrontText = false,
    bool clearSavedAt = false,
  }) => WorldPostcardRecord(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    trekId: trekId ?? this.trekId,
    completionCount: completionCount ?? this.completionCount,
    placeId: placeId ?? this.placeId,
    eventId: clearEventId ? null : (eventId ?? this.eventId),
    templateId: clearTemplateId ? null : (templateId ?? this.templateId),
    note: clearNote ? null : (note ?? this.note),
    phraseId: clearPhraseId ? null : (phraseId ?? this.phraseId),
    effectiveSeconds: effectiveSeconds ?? this.effectiveSeconds,
    frontText: clearFrontText ? null : (frontText ?? this.frontText),
    createdAt: createdAt ?? this.createdAt,
    savedAt: clearSavedAt ? null : (savedAt ?? this.savedAt),
  );

  @override
  bool operator ==(Object other) =>
      other is WorldPostcardRecord &&
      other.id == id &&
      other.routeId == routeId &&
      other.trekId == trekId &&
      other.completionCount == completionCount &&
      other.placeId == placeId &&
      other.eventId == eventId &&
      other.templateId == templateId &&
      other.note == note &&
      other.phraseId == phraseId &&
      other.effectiveSeconds == effectiveSeconds &&
      other.frontText == frontText &&
      other.createdAt == createdAt &&
      other.savedAt == savedAt;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    routeId,
    trekId,
    completionCount,
    placeId,
    eventId,
    templateId,
    note,
    phraseId,
    effectiveSeconds,
    frontText,
    createdAt,
    savedAt,
  ]);
}
