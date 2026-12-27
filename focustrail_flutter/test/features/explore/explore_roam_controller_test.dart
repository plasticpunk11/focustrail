import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/landmark.dart';
import 'package:focustrail_flutter/domain/models/milestone.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/features/explore/controller/explore_controller.dart';

import '../../support/roam_fixtures.dart';

Route _route(String id) => Route(
  id: id,
  name: '路线 $id',
  englishName: 'Route $id',
  region: '测试区',
  country: '测试国',
  countryCode: 'TT',
  mountainRange: '',
  themes: const <String>['测试'],
  difficulty: 1,
  distanceKm: 1,
  elevationGainM: 0,
  daysSuggested: 1,
  coverImage: 'assets/images/route_cover_wugongshan-classic.jpg',
  priceType: RoutePriceType.free,
  intro: '测试',
  bestSeason: '四季',
  disclaimer: '',
  coordinates: const <LatLngPoint>[
    LatLngPoint(lat: 0, lng: 0, ele: 0),
    LatLngPoint(lat: 0.01, lng: 0.01, ele: 0),
  ],
  milestones: const <Milestone>[],
);

void main() {
  late ProviderContainer container;
  late ExploreController controller;

  setUp(() {
    container = ProviderContainer();
    controller = container.read(exploreControllerProvider.notifier);
  });

  tearDown(() => container.dispose());

  ExploreState state() => container.read(exploreControllerProvider);

  test('默认漫游高亮可见且未选中', () {
    expect(state().roamHighlightVisible, isTrue);
    expect(state().selectedRoamPlaceId, isNull);
    expect(state().selectedRouteId, isNull);
  });

  test('选中漫游地点：清路线选中、飞往地点中心、关闭搜索', () {
    final RoamPlace place = testRoamPlace();
    controller.openSearch();
    controller.selectRoamPlace(place);

    final ExploreState next = state();
    expect(next.selectedRoamPlaceId, place.id);
    expect(next.selectedRouteId, isNull);
    expect(next.searchOpen, isFalse);
    expect(next.roamHighlightVisible, isTrue);
    expect(next.focusTarget, isNotNull);
    expect(next.focusTarget!.lat, place.centerLat);
    expect(next.focusTarget!.lng, place.centerLng);
    expect(next.focusTarget!.zoom, 12.5);
    expect(next.focusNonce, 1);
  });

  test('选中路线与漫游地点互斥', () {
    final RoamPlace place = testRoamPlace();
    final Route route = _route('r1');

    controller.selectRoamPlace(place);
    expect(state().selectedRoamPlaceId, place.id);

    controller.selectRoute(route);
    expect(state().selectedRouteId, 'r1');
    expect(state().selectedRoamPlaceId, isNull);

    controller.selectRoamPlace(place);
    expect(state().selectedRoamPlaceId, place.id);
    expect(state().selectedRouteId, isNull);

    controller.selectRouteOnly(route);
    expect(state().selectedRouteId, 'r1');
    expect(state().selectedRoamPlaceId, isNull);
  });

  test('clearSelection / resetToGlobal / jumpToPreset 同时清掉漫游选中', () {
    final RoamPlace place = testRoamPlace();
    controller.selectRoamPlace(place);
    controller.clearSelection();
    expect(state().selectedRoamPlaceId, isNull);
    expect(state().selectedRouteId, isNull);

    controller.selectRoamPlace(place);
    controller.resetToGlobal();
    expect(state().selectedRoamPlaceId, isNull);

    controller.selectRoamPlace(place);
    controller.jumpToPreset(
      const MapRegionPreset(
        id: 'europe',
        label: '欧洲',
        bounds: GeoBounds(south: 35, west: -10, north: 60, east: 30),
      ),
    );
    expect(state().selectedRoamPlaceId, isNull);
  });

  test('隐藏漫游高亮时清掉漫游选中；再次显示不恢复旧选中', () {
    final RoamPlace place = testRoamPlace();
    controller.selectRoamPlace(place);
    controller.setRoamHighlightVisible(false);
    expect(state().roamHighlightVisible, isFalse);
    expect(state().selectedRoamPlaceId, isNull);

    controller.setRoamHighlightVisible(true);
    expect(state().roamHighlightVisible, isTrue);
    expect(state().selectedRoamPlaceId, isNull);
  });

  test('clearRoamSelection 只清漫游选中，不影响路线选中', () {
    final Route route = _route('r1');
    controller.selectRouteOnly(route);
    controller.clearRoamSelection();
    expect(state().selectedRouteId, 'r1');
    expect(state().selectedRoamPlaceId, isNull);
  });
}
