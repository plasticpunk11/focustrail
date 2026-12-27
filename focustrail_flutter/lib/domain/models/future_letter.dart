import 'equality.dart';
import 'json_utils.dart';

/// 写给做到那天的自己的未来信（本地持久化）。
class FutureLetter {
  const FutureLetter({
    required this.id,
    this.aspirationId,
    this.routeId,
    required this.body,
    required this.createdAt,
    this.deliverAt,
    this.openedAt,
  });

  factory FutureLetter.fromJson(Map<String, dynamic> json) => FutureLetter(
    id: jsonString(json['id'], 'futureLetter.id'),
    aspirationId: jsonStringOrNull(
      json['aspirationId'],
      'futureLetter.aspirationId',
    ),
    routeId: jsonStringOrNull(json['routeId'], 'futureLetter.routeId'),
    body: jsonString(json['body'], 'futureLetter.body'),
    createdAt: jsonString(json['createdAt'], 'futureLetter.createdAt'),
    deliverAt: jsonStringOrNull(json['deliverAt'], 'futureLetter.deliverAt'),
    openedAt: jsonStringOrNull(json['openedAt'], 'futureLetter.openedAt'),
  );

  final String id;
  final String? aspirationId;
  final String? routeId;
  final String body;
  final String createdAt;
  final String? deliverAt;
  final String? openedAt;

  bool get isOpened => openedAt != null;

  bool get isSealed => openedAt == null;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    if (aspirationId != null) 'aspirationId': aspirationId,
    if (routeId != null) 'routeId': routeId,
    'body': body,
    'createdAt': createdAt,
    if (deliverAt != null) 'deliverAt': deliverAt,
    if (openedAt != null) 'openedAt': openedAt,
  };

  FutureLetter copyWith({
    String? id,
    String? aspirationId,
    String? routeId,
    String? body,
    String? createdAt,
    String? deliverAt,
    String? openedAt,
    bool clearAspirationId = false,
    bool clearRouteId = false,
    bool clearDeliverAt = false,
    bool clearOpenedAt = false,
  }) => FutureLetter(
    id: id ?? this.id,
    aspirationId: clearAspirationId
        ? null
        : (aspirationId ?? this.aspirationId),
    routeId: clearRouteId ? null : (routeId ?? this.routeId),
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
    deliverAt: clearDeliverAt ? null : (deliverAt ?? this.deliverAt),
    openedAt: clearOpenedAt ? null : (openedAt ?? this.openedAt),
  );

  @override
  bool operator ==(Object other) =>
      other is FutureLetter &&
      other.id == id &&
      other.aspirationId == aspirationId &&
      other.routeId == routeId &&
      other.body == body &&
      other.createdAt == createdAt &&
      other.deliverAt == deliverAt &&
      other.openedAt == openedAt;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    aspirationId,
    routeId,
    body,
    createdAt,
    deliverAt,
    openedAt,
  ]);
}
