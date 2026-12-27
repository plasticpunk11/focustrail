import 'equality.dart';
import 'json_utils.dart';

/// 心愿类型：想去的地方 / 想做的事。
enum AspirationKind {
  place('place'),
  event('event');

  const AspirationKind(this.wire);

  final String wire;

  static AspirationKind fromWire(String value) {
    for (final AspirationKind kind in AspirationKind.values) {
      if (kind.wire == value) return kind;
    }
    throw FormatException('未知心愿类型: $value'); // i18n-ignore: 内部异常消息
  }
}

/// 心愿状态：进行中 / 已做到。
enum AspirationStatus {
  active('active'),
  achieved('achieved');

  const AspirationStatus(this.wire);

  final String wire;

  static AspirationStatus fromWire(String value) {
    for (final AspirationStatus status in AspirationStatus.values) {
      if (status.wire == value) return status;
    }
    throw FormatException('未知心愿状态: $value'); // i18n-ignore: 内部异常消息
  }
}

/// 一个心愿（想去的地方 / 想做的事），本地持久化。
class Aspiration {
  const Aspiration({
    required this.id,
    required this.kind,
    required this.title,
    this.placeId,
    this.countryCode,
    this.lat,
    this.lng,
    this.utcOffsetMinutes,
    this.note,
    this.targetDate,
    this.targetKm,
    this.targetFocusMinutes,
    this.baselineKm = 0,
    this.baselineFocusMinutes = 0,
    this.status = AspirationStatus.active,
    this.achievedAt,
    this.photoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Aspiration.fromJson(Map<String, dynamic> json) => Aspiration(
    id: jsonString(json['id'], 'aspiration.id'),
    kind: AspirationKind.fromWire(jsonString(json['kind'], 'aspiration.kind')),
    title: jsonString(json['title'], 'aspiration.title'),
    placeId: jsonStringOrNull(json['placeId'], 'aspiration.placeId'),
    countryCode: jsonStringOrNull(
      json['countryCode'],
      'aspiration.countryCode',
    ),
    lat: json['lat'] == null ? null : jsonDouble(json['lat'], 'aspiration.lat'),
    lng: json['lng'] == null ? null : jsonDouble(json['lng'], 'aspiration.lng'),
    utcOffsetMinutes: jsonIntOrNull(
      json['utcOffsetMinutes'],
      'aspiration.utcOffsetMinutes',
    ),
    note: jsonStringOrNull(json['note'], 'aspiration.note'),
    targetDate: jsonStringOrNull(json['targetDate'], 'aspiration.targetDate'),
    targetKm: json['targetKm'] == null
        ? null
        : jsonDouble(json['targetKm'], 'aspiration.targetKm'),
    targetFocusMinutes: jsonIntOrNull(
      json['targetFocusMinutes'],
      'aspiration.targetFocusMinutes',
    ),
    baselineKm: json['baselineKm'] == null
        ? 0
        : jsonDouble(json['baselineKm'], 'aspiration.baselineKm'),
    baselineFocusMinutes: json['baselineFocusMinutes'] == null
        ? 0
        : jsonDouble(
            json['baselineFocusMinutes'],
            'aspiration.baselineFocusMinutes',
          ),
    status: json['status'] == null
        ? AspirationStatus.active
        : AspirationStatus.fromWire(
            jsonString(json['status'], 'aspiration.status'),
          ),
    achievedAt: jsonStringOrNull(json['achievedAt'], 'aspiration.achievedAt'),
    photoPath: jsonStringOrNull(json['photoPath'], 'aspiration.photoPath'),
    createdAt: jsonString(json['createdAt'], 'aspiration.createdAt'),
    updatedAt: jsonString(json['updatedAt'], 'aspiration.updatedAt'),
  );

  final String id;
  final AspirationKind kind;
  final String title;
  final String? placeId;
  final String? countryCode;
  final double? lat;
  final double? lng;
  final int? utcOffsetMinutes;
  final String? note;
  final String? targetDate;
  final double? targetKm;
  final int? targetFocusMinutes;
  final double baselineKm;
  final double baselineFocusMinutes;
  final AspirationStatus status;
  final String? achievedAt;
  final String? photoPath;
  final String createdAt;
  final String updatedAt;

  bool get isPlace => kind == AspirationKind.place;

  bool get isEvent => kind == AspirationKind.event;

  bool get isAchieved => status == AspirationStatus.achieved;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'kind': kind.wire,
    'title': title,
    if (placeId != null) 'placeId': placeId,
    if (countryCode != null) 'countryCode': countryCode,
    if (lat != null) 'lat': lat,
    if (lng != null) 'lng': lng,
    if (utcOffsetMinutes != null) 'utcOffsetMinutes': utcOffsetMinutes,
    if (note != null) 'note': note,
    if (targetDate != null) 'targetDate': targetDate,
    if (targetKm != null) 'targetKm': targetKm,
    if (targetFocusMinutes != null) 'targetFocusMinutes': targetFocusMinutes,
    'baselineKm': baselineKm,
    'baselineFocusMinutes': baselineFocusMinutes,
    'status': status.wire,
    if (achievedAt != null) 'achievedAt': achievedAt,
    if (photoPath != null) 'photoPath': photoPath,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  Aspiration copyWith({
    String? id,
    AspirationKind? kind,
    String? title,
    String? placeId,
    String? countryCode,
    double? lat,
    double? lng,
    int? utcOffsetMinutes,
    String? note,
    String? targetDate,
    double? targetKm,
    int? targetFocusMinutes,
    double? baselineKm,
    double? baselineFocusMinutes,
    AspirationStatus? status,
    String? achievedAt,
    String? photoPath,
    String? createdAt,
    String? updatedAt,
    bool clearPlaceId = false,
    bool clearCountryCode = false,
    bool clearLat = false,
    bool clearLng = false,
    bool clearUtcOffsetMinutes = false,
    bool clearNote = false,
    bool clearTargetDate = false,
    bool clearTargetKm = false,
    bool clearTargetFocusMinutes = false,
    bool clearAchievedAt = false,
    bool clearPhotoPath = false,
  }) => Aspiration(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    placeId: clearPlaceId ? null : (placeId ?? this.placeId),
    countryCode: clearCountryCode ? null : (countryCode ?? this.countryCode),
    lat: clearLat ? null : (lat ?? this.lat),
    lng: clearLng ? null : (lng ?? this.lng),
    utcOffsetMinutes: clearUtcOffsetMinutes
        ? null
        : (utcOffsetMinutes ?? this.utcOffsetMinutes),
    note: clearNote ? null : (note ?? this.note),
    targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
    targetKm: clearTargetKm ? null : (targetKm ?? this.targetKm),
    targetFocusMinutes: clearTargetFocusMinutes
        ? null
        : (targetFocusMinutes ?? this.targetFocusMinutes),
    baselineKm: baselineKm ?? this.baselineKm,
    baselineFocusMinutes: baselineFocusMinutes ?? this.baselineFocusMinutes,
    status: status ?? this.status,
    achievedAt: clearAchievedAt ? null : (achievedAt ?? this.achievedAt),
    photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Aspiration &&
      other.id == id &&
      other.kind == kind &&
      other.title == title &&
      other.placeId == placeId &&
      other.countryCode == countryCode &&
      other.lat == lat &&
      other.lng == lng &&
      other.utcOffsetMinutes == utcOffsetMinutes &&
      other.note == note &&
      other.targetDate == targetDate &&
      other.targetKm == targetKm &&
      other.targetFocusMinutes == targetFocusMinutes &&
      other.baselineKm == baselineKm &&
      other.baselineFocusMinutes == baselineFocusMinutes &&
      other.status == status &&
      other.achievedAt == achievedAt &&
      other.photoPath == photoPath &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    kind,
    title,
    placeId,
    countryCode,
    lat,
    lng,
    utcOffsetMinutes,
    note,
    targetDate,
    targetKm,
    targetFocusMinutes,
    baselineKm,
    baselineFocusMinutes,
    status,
    achievedAt,
    photoPath,
    createdAt,
    updatedAt,
  ]);
}
