import '../models/enums.dart';
import '../models/equality.dart';
import '../models/roam_place.dart';
import '../models/roam_session.dart';
import '../models/route.dart';

class RoamRouteRef {
  const RoamRouteRef({required this.placeId, required this.seed});

  final String placeId;
  final String seed;

  @override
  bool operator ==(Object other) =>
      other is RoamRouteRef && other.placeId == placeId && other.seed == seed;

  @override
  int get hashCode => deepHash(<Object?>[placeId, seed]);
}

/// 把 `roam:<placeId>:<seed>` 解析为合成 [Route]，供现有结算/手账/统计/地图复用。
class RoamRouteResolver {
  const RoamRouteResolver._();

  static const String routePrefix = 'roam:';

  static bool isRoamRouteId(String routeId) =>
      routeId.startsWith(routePrefix);

  static String buildRouteId({required String placeId, required String seed}) =>
      '$routePrefix$placeId:$seed';

  static RoamRouteRef? parse(String routeId) {
    if (!routeId.startsWith(routePrefix)) return null;
    final String rest = routeId.substring(routePrefix.length);
    final int separator = rest.indexOf(':');
    if (separator <= 0 || separator == rest.length - 1) return null;
    final String placeId = rest.substring(0, separator);
    final String seed = rest.substring(separator + 1);
    if (placeId.isEmpty || seed.isEmpty) return null;
    return RoamRouteRef(placeId: placeId, seed: seed);
  }

  static Route buildRoute({
    required RoamPlace place,
    required RoamRoute route,
  }) => Route(
    id: route.id,
    name: '${place.name} · 漫游', // i18n-ignore: 合成路线默认名，展示层可按 routeId 本地化
    englishName: '${place.englishName} · Roam',
    region: place.region,
    country: place.country,
    countryCode: place.countryCode,
    mountainRange: '',
    themes: place.tags,
    difficulty: 1,
    distanceKm: route.distanceM / 1000,
    elevationGainM: 0,
    daysSuggested: 1,
    coverImage: place.coverAsset,
    priceType: RoutePriceType.free,
    intro: place.blurb,
    bestSeason: place.bestTime,
    disclaimer: '',
    coordinates: route.coordinates,
    milestones: const [],
  );
}
