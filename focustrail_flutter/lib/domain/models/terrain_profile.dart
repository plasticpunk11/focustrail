import 'enums.dart';

/// 地形标签（由海拔/坡度/里程碑/文本关键词派生）。
enum TerrainTag {
  forest,
  meadow,
  creek,
  scree,
  snow,
  alpine,
  montane,
  lowland,
  camp,
  village,
  pass,
  peak,
}

/// 派生出的地形段：覆盖路线上的一段连续里程。
class TerrainSegment {
  const TerrainSegment({
    required this.startKm,
    required this.endKm,
    required this.meanEle,
    required this.slope,
    required this.tags,
    this.anchor,
  });

  final double startKm;
  final double endKm;

  /// 平均海拔（米）。
  final double meanEle;

  /// 平均坡度（米 / 米，正=上坡，负=下坡）。
  final double slope;

  final Set<TerrainTag> tags;

  /// 段尾里程碑语义（若正好落在里程碑处）。
  final MilestoneIcon? anchor;

  double get lengthKm => endKm - startKm;

  bool containsKm(double km) => km >= startKm && km < endKm;
}
