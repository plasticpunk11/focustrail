import 'dart:math' as math;

import '../models/focus_session.dart';
import '../models/trek.dart';

/// 把 `treks` 的聚合列当作「由 sessions 派生的缓存」重建。
///
/// 产品里 `treks.walkedMeters` / `focusSecondsTotal` / `distractionCount`
/// 与 `focus_sessions` 明细是同一事实的两种存法。写路径各自维护必然出现
/// 「同一事实两个数字」。这里给出唯一的派生规则，供 seed、迁移与测试使用：
///
/// - `walkedMeters = min(路线总里程, Σ session.metersEarned)`
/// - `focusSecondsTotal = Σ session.effectiveSeconds`
/// - `distractionCount = Σ session.distractCount`
///
/// 没有 session 的 trek（历史数据/手工导入）保持原聚合值，避免重建时清零。
abstract final class TrekAggregateRebuilder {
  /// 按路线总里程截断每条 session 的 `metersEarned`（同一 trek 内累计）。
  ///
  /// 真实结算里超过路线总里程的里程会被 clamp 掉（`SettlementEngine`），
  /// 演示/导入数据必须遵守同一规则，否则会出现「10 km 路线跑了 49 km」。
  static List<FocusSession> clampSessionMeters({
    required List<FocusSession> sessions,
    required Map<String, double> routeTotalMetersById,
  }) {
    final Map<String, double> walked = <String, double>{};
    final List<FocusSession> result = <FocusSession>[];
    for (final FocusSession session in sessions) {
      final double? total = routeTotalMetersById[session.routeId];
      if (total == null) {
        result.add(session);
        continue;
      }
      final double prev = walked[session.trekId] ?? 0;
      final double remaining = math.max(0, total - prev);
      final double meters = math.min(session.metersEarned, remaining);
      walked[session.trekId] = prev + meters;
      result.add(
        meters == session.metersEarned
            ? session
            : session.copyWith(metersEarned: meters),
      );
    }
    return result;
  }

  static List<Trek> rebuild({
    required List<Trek> treks,
    required List<FocusSession> sessions,
    required Map<String, double> routeTotalMetersById,
  }) {
    final Map<String, List<FocusSession>> byTrek =
        <String, List<FocusSession>>{};
    for (final FocusSession session in sessions) {
      byTrek.putIfAbsent(session.trekId, () => <FocusSession>[]).add(session);
    }
    return treks
        .map((Trek trek) {
          final List<FocusSession>? own = byTrek[trek.id];
          if (own == null || own.isEmpty) return trek;
          final double sumMeters = own.fold<double>(
            0,
            (double sum, FocusSession s) => sum + s.metersEarned,
          );
          final double sumSeconds = own.fold<double>(
            0,
            (double sum, FocusSession s) => sum + s.effectiveSeconds,
          );
          final int sumDistractions = own.fold<int>(
            0,
            (int sum, FocusSession s) => sum + s.distractCount,
          );
          final double? total = routeTotalMetersById[trek.routeId];
          final double walked = total == null
              ? sumMeters
              : math.min(total, sumMeters);
          return trek.copyWith(
            walkedMeters: walked,
            focusSecondsTotal: sumSeconds,
            distractionCount: sumDistractions,
          );
        })
        .toList(growable: false);
  }
}
