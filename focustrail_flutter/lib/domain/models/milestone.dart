import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 路线里程碑。
class Milestone {
  const Milestone({
    required this.name,
    required this.km,
    required this.icon,
    required this.note,
    this.isFinish = false,
  });

  factory Milestone.fromJson(Map<String, dynamic> json) => Milestone(
    name: jsonString(json['name'], 'milestone.name'),
    km: jsonDouble(json['km'], 'milestone.km'),
    icon: MilestoneIcon.fromWire(jsonString(json['icon'], 'milestone.icon')),
    note: jsonString(json['note'], 'milestone.note'),
    isFinish: json['isFinish'] == true,
  );

  final String name;

  /// 里程位置（公里）。
  final double km;
  final MilestoneIcon icon;
  final String note;
  final bool isFinish;

  /// 命中阈值（米）：Web 使用 `km*1000 - 1` 的容差。
  double get thresholdMeters => km * 1000 - 1;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'name': name,
    'km': km,
    'icon': icon.wire,
    'note': note,
    if (isFinish) 'isFinish': true,
  };

  Milestone copyWith({
    String? name,
    double? km,
    MilestoneIcon? icon,
    String? note,
    bool? isFinish,
  }) => Milestone(
    name: name ?? this.name,
    km: km ?? this.km,
    icon: icon ?? this.icon,
    note: note ?? this.note,
    isFinish: isFinish ?? this.isFinish,
  );

  @override
  bool operator ==(Object other) =>
      other is Milestone &&
      other.name == name &&
      other.km == km &&
      other.icon == icon &&
      other.note == note &&
      other.isFinish == isFinish;

  @override
  int get hashCode => deepHash(<Object?>[name, km, icon, note, isFinish]);
}
