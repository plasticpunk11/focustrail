import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/aspiration.dart';
import '../domain/models/future_letter.dart';
import '../domain/models/roam_catalog.dart';
import '../domain/models/roam_graph.dart';
import '../domain/models/roam_place.dart';
import '../domain/models/roam_session.dart';
import '../domain/models/route.dart';
import '../domain/models/trek.dart';
import '../domain/models/world_postcard_record.dart';
import '../domain/services/route_access.dart';
import '../domain/services/trek_progress_engine.dart';
import 'providers_platform.dart';

/// 跨 feature 共用的业务派生值（迁移计划附录 C.5 / C.6）。
///
/// 所有口径都由 `domain/services` 计算，UI 只读结果；IO / Web 共用此文件。

const TrekProgressEngine _progress = TrekProgressEngine();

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

/// 当前用户是否 Pro。
final Provider<bool> isProProvider = Provider<bool>(
  (ref) => ref.watch(appStateProvider).valueOrNull?.isPro ?? false,
);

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

/// 漫游策展地点列表（IO / Web 共用，来自 `roamCatalogProvider`）。
final FutureProvider<List<RoamPlace>> roamPlacesProvider =
    FutureProvider<List<RoamPlace>>((ref) async {
      final RoamCatalog catalog = await ref.watch(roamCatalogProvider.future);
      return catalog.places;
    });

/// 按 id 取漫游地点（未加载/不存在返回 null）。
final ProviderFamily<RoamPlace?, String> roamPlaceByIdProvider =
    Provider.family<RoamPlace?, String>((ref, String id) {
      final List<RoamPlace>? places = ref.watch(roamPlacesProvider).valueOrNull;
      if (places == null) return null;
      for (final RoamPlace place in places) {
        if (place.id == id) return place;
      }
      return null;
    });

/// 按地点 id 取紧凑步行图（未加载/不存在返回 null）。
final ProviderFamily<RoamGraph?, String> roamGraphProvider =
    Provider.family<RoamGraph?, String>((ref, String placeId) {
      final RoamCatalog? catalog = ref.watch(roamCatalogProvider).valueOrNull;
      return catalog?.graphFor(placeId);
    });

/// 心愿列表（IO 落 drift，Web 内存态）。
final StreamProvider<List<Aspiration>> aspirationsProvider =
    StreamProvider<List<Aspiration>>(
      (ref) => ref.watch(aspirationStoreProvider).watchAll(),
    );

/// 未来信列表（IO 落 drift，Web 内存态）。
final StreamProvider<List<FutureLetter>> futureLettersProvider =
    StreamProvider<List<FutureLetter>>(
      (ref) => ref.watch(futureLetterStoreProvider).watchAll(),
    );

/// 世界明信片记录（IO 落 drift，Web 内存态）。
final StreamProvider<List<WorldPostcardRecord>> worldPostcardsProvider =
    StreamProvider<List<WorldPostcardRecord>>(
      (ref) => ref.watch(worldPostcardStoreProvider).watchAll(),
    );

/// 漫游会话记录（`roam_sessions`；IO 落 drift，Web 内存态）。
final StreamProvider<List<RoamSession>> roamSessionsProvider =
    StreamProvider<List<RoamSession>>(
      (ref) => ref.watch(focusStoreProvider).watchRoamSessions(),
    );
