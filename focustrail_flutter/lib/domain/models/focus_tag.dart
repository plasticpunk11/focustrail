import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 专注标签（内置 5 个 + 自定义）。
class FocusTag {
  const FocusTag({
    required this.id,
    required this.name,
    required this.iconKey,
    this.isCustom = false,
  });

  factory FocusTag.fromJson(Map<String, dynamic> json) => FocusTag(
    id: jsonString(json['id'], 'focusTag.id'),
    name: jsonString(json['name'], 'focusTag.name'),
    iconKey: FocusTagIcon.fromWire(
      jsonString(json['iconKey'], 'focusTag.iconKey'),
    ),
    isCustom: json['isCustom'] == true,
  );

  final String id;
  final String name;
  final FocusTagIcon iconKey;
  final bool isCustom;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'iconKey': iconKey.wire,
    if (isCustom) 'isCustom': true,
  };

  FocusTag copyWith({
    String? id,
    String? name,
    FocusTagIcon? iconKey,
    bool? isCustom,
  }) => FocusTag(
    id: id ?? this.id,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    isCustom: isCustom ?? this.isCustom,
  );

  @override
  bool operator ==(Object other) =>
      other is FocusTag &&
      other.id == id &&
      other.name == name &&
      other.iconKey == iconKey &&
      other.isCustom == isCustom;

  @override
  int get hashCode => deepHash(<Object?>[id, name, iconKey, isCustom]);
}
