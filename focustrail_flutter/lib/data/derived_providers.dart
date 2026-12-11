import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../domain/models/achievement.dart';
import '../domain/models/catalog.dart';
import '../domain/models/focus_session.dart';
import '../domain/models/route.dart';
import '../domain/models/trek.dart';
import '../domain/services/achievement_engine.dart';
import '../domain/services/trek_progress_engine.dart';
import '../shared/route_access.dart';

/// 跨 feature 共用的业务派生值（迁移计划附录 C.5 / C.6）。
///
/// 所有口径都由 `domain/services` 计算，UI 只读结果；IO / Web 共用此文件。

const TrekProgressEngine _progress = TrekProgressEngine();
const AchievementEngine _achievements = AchievementEngine();

/// 已完成旅程（按完成时间倒序）。
final Provider<List<Trek>> completedTreksProvider = Provider<List<Trek>>((ref) {
  final List<Trek> treks =
      ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
  return _progress.completedTreks(treks);
});

/// 累计专注秒数 = `treks.focusSecondsTotal` 求和（Web `totalFocusSeconds`）。
final Provider<double> totalFocusSecondsProvider = Provider<double>((ref) {
  final List<Trek> treks =
      ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
  return _progress.totalFocusSeconds(treks);
});

/// 累计里程 = `treks.walkedMeters` 求和（不含 overflow，附录 C.5）。
final Provider<double> totalWalkedMetersProvider = Provider<double>((ref) {
  final List<Trek> treks =
      ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
  return _progress.totalWalkedMeters(treks);
});

/// 按本地结束日聚合的每日分钟（跨午夜归结束日）。
final Provider<Map<String, int>> dailyMinutesByDateProvider =
    Provider<Map<String, int>>((ref) {
      final List<FocusSession> sessions =
          ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
      return _progress.deriveDailyMinutes(sessions);
    });

/// 当前用户是否 Pro。
final Provider<bool> isProProvider = Provider<bool>(
  (ref) => ref.watch(appStateProvider).valueOrNull?.isPro ?? false,
);

/// 6 条成就进度（口径见附录 C.5）。
final Provider<List<AchievementProgress>> achievementProgressProvider =
    Provider<List<AchievementProgress>>((ref) {
      final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
      if (catalog == null) return const <AchievementProgress>[];
      return _achievements.progress(
        definitions: catalog.achievements,
        sessions:
            ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[],
        completedTreks: ref.watch(completedTreksProvider),
        totalFocusSeconds: ref.watch(totalFocusSecondsProvider),
        totalWalkedMeters: ref.watch(totalWalkedMetersProvider),
      );
    });

/// 路线是否可出发（免费 / Pro / 单路线买断）。
final ProviderFamily<bool, Route> isRouteUnlockedProvider =
    Provider.family<bool, Route>((ref, Route route) {
      return RouteAccess.isUnlocked(
        route: route,
        isPro: ref.watch(isProProvider),
        unlockedRouteIds:
            ref.watch(unlockedRouteIdsProvider).valueOrNull ?? const <String>{},
      );
    });
