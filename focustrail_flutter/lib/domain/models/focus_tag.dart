import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 专注标签（内置 5 个 + 自定义），同时也是日程分类。
class FocusTag {
  const FocusTag({
    required this.id,
    required this.name,
    required this.iconKey,
    this.colorKey = TagColorKey.obsidian,
    this.sortOrder = 0,
    this.archivedAt,
    this.isCustom = false,
  });

  factory FocusTag.fromJson(Map<String, dynamic> json) => FocusTag(
    id: jsonString(json['id'], 'focusTag.id'),
    name: jsonString(json['name'], 'focusTag.name'),
    iconKey: FocusTagIcon.fromWire(
      jsonString(json['iconKey'], 'focusTag.iconKey'),
    ),
    colorKey: TagColorKey.fromWire(json['colorKey'] as String?),
    isCustom: json['isCustom'] == true,
    archivedAt: json['archivedAt'] as String?,
  );

  final String id;
  final String name;
  final FocusTagIcon iconKey;

  /// 分类色；内置标签在资产中显式声明，自定义标签由仓库轮转赋值。
  final TagColorKey colorKey;
  final int sortOrder;

  /// 非空 = 已归档（软删除），历史会话仍可解析名称与颜色。
  final String? archivedAt;
  final bool isCustom;

  bool get isArchived => archivedAt != null;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'iconKey': iconKey.wire,
    'colorKey': colorKey.wire,
    if (isCustom) 'isCustom': true,
    if (archivedAt != null) 'archivedAt': archivedAt,
  };

  FocusTag copyWith({
    String? id,
    String? name,
    FocusTagIcon? iconKey,
    TagColorKey? colorKey,
    int? sortOrder,
    String? archivedAt,
    bool clearArchivedAt = false,
    bool? isCustom,
  }) => FocusTag(
    id: id ?? this.id,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    colorKey: colorKey ?? this.colorKey,
    sortOrder: sortOrder ?? this.sortOrder,
    archivedAt: clearArchivedAt ? null : (archivedAt ?? this.archivedAt),
    isCustom: isCustom ?? this.isCustom,
  );

  @override
  bool operator ==(Object other) =>
      other is FocusTag &&
      other.id == id &&
      other.name == name &&
      other.iconKey == iconKey &&
      other.colorKey == colorKey &&
      other.sortOrder == sortOrder &&
      other.archivedAt == archivedAt &&
      other.isCustom == isCustom;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    name,
    iconKey,
    colorKey,
    sortOrder,
    archivedAt,
    isCustom,
  ]);
}
