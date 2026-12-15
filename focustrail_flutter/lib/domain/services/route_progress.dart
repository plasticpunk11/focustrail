/// 路线行进进度百分比的唯一实现。
///
/// solo 结算页与 party 合影页都曾各自内联此公式，改动时容易只改一处。
/// 统一后两页共用同一口径：总里程 <= 0 时为 0，否则按本次里程占比
/// 钳制在 [0, 100]。
double routeProgressPct({
  required double metersEarned,
  required double totalMeters,
}) {
  if (totalMeters <= 0) return 0;
  return (metersEarned / totalMeters * 100).clamp(0.0, 100.0).toDouble();
}
