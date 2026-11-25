import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 成就定义（6 条静态目录数据）。
class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.target,
    required this.unit,
  });

  factory AchievementDef.fromJson(Map<String, dynamic> json) => AchievementDef(
    id: jsonString(json['id'], 'achievement.id'),
    category: AchievementCategory.fromWire(
      jsonString(json['category'], 'achievement.category'),
    ),
    title: jsonString(json['title'], 'achievement.title'),
    description: jsonString(json['description'], 'achievement.description'),
    target: jsonInt(json['target'], 'achievement.target'),
    unit: jsonString(json['unit'], 'achievement.unit'),
  );

  final String id;
  final AchievementCategory category;
  final String title;
  final String description;
  final int target;
  final String unit;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'category': category.wire,
    'title': title,
    'description': description,
    'target': target,
    'unit': unit,
  };

  AchievementDef copyWith({
    String? id,
    AchievementCategory? category,
    String? title,
    String? description,
    int? target,
    String? unit,
  }) => AchievementDef(
    id: id ?? this.id,
    category: category ?? this.category,
    title: title ?? this.title,
    description: description ?? this.description,
    target: target ?? this.target,
    unit: unit ?? this.unit,
  );

  @override
  bool operator ==(Object other) =>
      other is AchievementDef &&
      other.id == id &&
      other.category == category &&
      other.title == title &&
      other.description == description &&
      other.target == target &&
      other.unit == unit;

  @override
  int get hashCode =>
      deepHash(<Object?>[id, category, title, description, target, unit]);
}

/// 成就当前进度。
class AchievementProgress {
  const AchievementProgress({
    required this.id,
    required this.current,
    required this.target,
    required this.unlocked,
  });

  final String id;
  final int current;
  final int target;
  final bool unlocked;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'current': current,
    'target': target,
    'unlocked': unlocked,
  };

  @override
  bool operator ==(Object other) =>
      other is AchievementProgress &&
      other.id == id &&
      other.current == current &&
      other.target == target &&
      other.unlocked == unlocked;

  @override
  int get hashCode => deepHash(<Object?>[id, current, target, unlocked]);
}
