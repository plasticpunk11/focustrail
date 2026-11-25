import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 走完路线后发放的纪念品定义。
class Souvenir {
  const Souvenir({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.story,
    required this.symbol,
  });

  factory Souvenir.fromJson(Map<String, dynamic> json) => Souvenir(
    id: jsonString(json['id'], 'souvenir.id'),
    name: jsonString(json['name'], 'souvenir.name'),
    subtitle: jsonString(json['subtitle'], 'souvenir.subtitle'),
    story: jsonString(json['story'], 'souvenir.story'),
    symbol: SouvenirSymbol.fromWire(
      jsonString(json['symbol'], 'souvenir.symbol'),
    ),
  );

  final String id;
  final String name;
  final String subtitle;
  final String story;
  final SouvenirSymbol symbol;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'subtitle': subtitle,
    'story': story,
    'symbol': symbol.wire,
  };

  Souvenir copyWith({
    String? id,
    String? name,
    String? subtitle,
    String? story,
    SouvenirSymbol? symbol,
  }) => Souvenir(
    id: id ?? this.id,
    name: name ?? this.name,
    subtitle: subtitle ?? this.subtitle,
    story: story ?? this.story,
    symbol: symbol ?? this.symbol,
  );

  @override
  bool operator ==(Object other) =>
      other is Souvenir &&
      other.id == id &&
      other.name == name &&
      other.subtitle == subtitle &&
      other.story == story &&
      other.symbol == symbol;

  @override
  int get hashCode => deepHash(<Object?>[id, name, subtitle, story, symbol]);
}
