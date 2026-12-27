import 'dart:convert';
import 'dart:io';

import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';

List<RoamPlace> loadRoamPlacesFromDisk() {
  final List<Object?> raw =
      jsonDecode(File('assets/data/roam/places.json').readAsStringSync())
          as List<Object?>;
  return raw
      .map(
        (Object? e) => RoamPlace.fromJson((e! as Map).cast<String, dynamic>()),
      )
      .toList(growable: false);
}

RoamGraph loadRoamGraphFromDisk(RoamPlace place) {
  final Map<String, dynamic> raw =
      jsonDecode(File(place.graphAsset).readAsStringSync())
          as Map<String, dynamic>;
  return RoamGraph.fromJson(raw);
}

const LatLngPoint _p0 = LatLngPoint(lat: 0, lng: 0, ele: 0);
const LatLngPoint _p1 = LatLngPoint(lat: 0, lng: 0.001, ele: 0);
const LatLngPoint _p2 = LatLngPoint(lat: 0.001, lng: 0.001, ele: 0);
const LatLngPoint _p3 = LatLngPoint(lat: 0.001, lng: 0, ele: 0);
const LatLngPoint _p4 = LatLngPoint(lat: 0.002, lng: 0, ele: 0);

RoamPlace testRoamPlace() => const RoamPlace(
  id: 'test',
  name: '测试',
  englishName: 'Test',
  country: '测试国',
  countryCode: 'TT',
  region: '测试区',
  centerLat: 0.0005,
  centerLng: 0.0005,
  radiusM: 500,
  south: -0.001,
  west: -0.001,
  north: 0.003,
  east: 0.002,
  blurb: '测试地点',
  tags: <String>['测试'],
  bestTime: '清晨',
  coverAsset: '',
  featured: true,
  startAnchors: <RoamStartAnchor>[
    RoamStartAnchor(id: 'a0', name: '起点 0', lat: 0, lng: 0, nodeId: 'n0'),
    RoamStartAnchor(
      id: 'a2',
      name: '起点 2',
      lat: 0.001,
      lng: 0.001,
      nodeId: 'n2',
    ),
  ],
  graphAsset: 'assets/data/roam/graphs/test.json',
  graphVersion: kRoamGraphVersion,
);

RoamGraph testRoamGraph() => const RoamGraph(
  placeId: 'test',
  graphVersion: kRoamGraphVersion,
  nodes: <RoamNode>[
    RoamNode(id: 'n0', lat: 0, lng: 0),
    RoamNode(id: 'n1', lat: 0, lng: 0.001),
    RoamNode(id: 'n2', lat: 0.001, lng: 0.001),
    RoamNode(id: 'n3', lat: 0.001, lng: 0),
    RoamNode(id: 'n4', lat: 0.002, lng: 0),
  ],
  edges: <RoamEdge>[
    RoamEdge(
      id: 'e0',
      fromNodeId: 'n0',
      toNodeId: 'n1',
      geometry: <LatLngPoint>[_p0, _p1],
      lengthM: 111.2,
      roadClass: 'footway',
      streetName: '测试路',
      poiIds: <String>['p0'],
      scenicWeight: 1.0,
      isDeadEnd: false,
    ),
    RoamEdge(
      id: 'e1',
      fromNodeId: 'n1',
      toNodeId: 'n2',
      geometry: <LatLngPoint>[_p1, _p2],
      lengthM: 111.2,
      roadClass: 'pedestrian',
      streetName: '测试路',
      poiIds: <String>['p1'],
      scenicWeight: 1.2,
      isDeadEnd: false,
    ),
    RoamEdge(
      id: 'e2',
      fromNodeId: 'n2',
      toNodeId: 'n3',
      geometry: <LatLngPoint>[_p2, _p3],
      lengthM: 111.2,
      roadClass: 'living_street',
      streetName: '测试路',
      poiIds: <String>['p2'],
      scenicWeight: 1.0,
      isDeadEnd: false,
    ),
    RoamEdge(
      id: 'e3',
      fromNodeId: 'n3',
      toNodeId: 'n0',
      geometry: <LatLngPoint>[_p3, _p0],
      lengthM: 111.2,
      roadClass: 'residential',
      streetName: '测试路',
      poiIds: <String>['p3'],
      scenicWeight: 0.6,
      isDeadEnd: false,
    ),
    RoamEdge(
      id: 'e4',
      fromNodeId: 'n2',
      toNodeId: 'n4',
      geometry: <LatLngPoint>[_p2, _p4],
      lengthM: 111.2,
      roadClass: 'path',
      streetName: '死路',
      poiIds: <String>['p4'],
      scenicWeight: 0.9,
      isDeadEnd: true,
    ),
  ],
  pois: <RoamPoi>[
    RoamPoi(
      id: 'p0',
      name: '咖啡店',
      nameEn: 'Cafe',
      category: RoamPoiCategory.cafe,
      lat: 0,
      lng: 0.0005,
      shortLineKey: 'roamShortCafe',
    ),
    RoamPoi(
      id: 'p1',
      name: '书店',
      nameEn: 'Bookshop',
      category: RoamPoiCategory.bookshop,
      lat: 0.0005,
      lng: 0.001,
      shortLineKey: 'roamShortBookshop',
    ),
    RoamPoi(
      id: 'p2',
      name: '老建筑',
      nameEn: 'Heritage',
      category: RoamPoiCategory.heritage,
      lat: 0.001,
      lng: 0.0005,
      shortLineKey: 'roamShortHeritage',
    ),
    RoamPoi(
      id: 'p3',
      name: '小公园',
      nameEn: 'Park',
      category: RoamPoiCategory.park,
      lat: 0.0005,
      lng: 0,
      shortLineKey: 'roamShortPark',
    ),
    RoamPoi(
      id: 'p4',
      name: '观景点',
      nameEn: 'Sight',
      category: RoamPoiCategory.sight,
      lat: 0.0015,
      lng: 0.0005,
      shortLineKey: 'roamShortSight',
    ),
  ],
  startNodeIds: <String>['n0', 'n2'],
);

String encodeRoamPolylineForTest(
  List<LatLngPoint> points, {
  double factor = 1e6,
}) {
  String encodeSigned(int value) {
    int v = value < 0 ? ~(value << 1) : value << 1;
    final StringBuffer out = StringBuffer();
    while (v >= 0x20) {
      out.writeCharCode((0x20 | (v & 0x1f)) + 63);
      v >>= 5;
    }
    out.writeCharCode(v + 63);
    return out.toString();
  }

  int lastLat = 0;
  int lastLng = 0;
  final StringBuffer out = StringBuffer();
  for (final LatLngPoint point in points) {
    final int lat = (point.lat * factor).round();
    final int lng = (point.lng * factor).round();
    out.write(encodeSigned(lat - lastLat));
    out.write(encodeSigned(lng - lastLng));
    lastLat = lat;
    lastLng = lng;
  }
  return out.toString();
}
