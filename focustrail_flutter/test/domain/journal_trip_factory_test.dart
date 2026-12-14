import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/models/milestone.dart';
import 'package:focustrail_flutter/domain/models/narrative.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/terrain_profile.dart';
import 'package:focustrail_flutter/domain/services/journal_trip_factory.dart';
import '../helpers/journal_generation_test_copy.dart';

Route _route({
  List<TerrainTag> terrain = const <TerrainTag>[TerrainTag.alpine],
  List<Milestone>? milestones,
  String intro = '这条路线风景优美。山脊线上视野开阔。终点处有补给点。',
  String country = '中国',
  String countryCode = 'CN',
  String englishName = 'Wugongshan Classic',
}) {
  return Route(
    id: 'wugongshan-classic',
    name: '武功山经典线',
    englishName: englishName,
    region: '江西 · 萍乡',
    country: country,
    countryCode: countryCode,
    mountainRange: '罗霄山脉',
    themes: const <String>['高山草甸'],
    terrain: terrain,
    difficulty: 3,
    distanceKm: 13.5,
    elevationGainM: 1800,
    daysSuggested: 2,
    coverImage: 'assets/images/route_cover_wugongshan-classic.jpg',
    priceType: RoutePriceType.fromWire('free'),
    intro: intro,
    bestSeason: '5-10 月',
    disclaimer: '',
    coordinates: const <LatLngPoint>[
      LatLngPoint(lat: 27.43, lng: 114.17, ele: 300),
    ],
    milestones:
        milestones ??
        const <Milestone>[
          Milestone(
            name: '龙山村',
            km: 0,
            icon: MilestoneIcon.start,
            note: '起点村，补水最后机会',
          ),
          Milestone(
            name: '发云界',
            km: 6,
            icon: MilestoneIcon.pass,
            note: '十万亩草甸观景点',
          ),
          Milestone(
            name: '金顶',
            km: 13.5,
            icon: MilestoneIcon.peak,
            note: '白鹤峰峰顶，可看云海日出',
            isFinish: true,
          ),
        ],
  );
}

const NarrativeSegment _seg0 = NarrativeSegment(
  placeLabel: '龙山村竹林石阶',
  weatherPool: <String>['晨雾微润', '竹影清风'],
  journalTitles: <String>['石阶入竹林的安静起步', '露水未干的龙山村晨径'],
  sensoryDetails: <String>[
    '刚离开龙山村的农舍，石阶两旁全是高耸的翠竹，清晨的潮气把鞋面打得微湿。',
    '山脚的溪流在石桥下轻轻流淌，沿着苔藓石阶稳步向上爬升。',
  ],
  reflectionHooks: <String>[
    '没有急着加快脚步，而是像进入心流一样，把呼吸放慢到刚刚好的节奏。',
    '最初的半小时最适合用来稳住心神。',
  ],
  photoUrl: 'assets/images/splash_mist_forest.jpg',
  photoCaptions: <String>['龙山村后竹林间的晨雾石径。', '刚入山时的翠绿坡道。'],
);

const NarrativeSegment _seg1 = NarrativeSegment(
  placeLabel: '发云界十万亩草甸',
  weatherPool: <String>['山脊薄雾'],
  journalTitles: <String>['风吹过发云界的绿色波浪'],
  sensoryDetails: <String>['走出林线那一刻，高山草甸像海浪一样铺到天边。'],
  reflectionHooks: <String>['在山脊上把步伐交给风。'],
  photoUrl: 'assets/images/photo_ridge_sunrise_1795263782120.jpg',
  photoCaptions: <String>['发云界草甸全景。'],
);

void main() {
  group('journal_trip_factory 派生映射', () {
    test('基本字段派生自 Route', () {
      final TripData trip = buildJournalTripData(
        _route(),
        copy: journalTestCopy,
      );

      expect(trip.id, 'wugongshan-classic');
      expect(trip.title, '武功山经典线');
      expect(trip.location, '江西 · 萍乡');
      expect(trip.regionTag, '罗霄山脉');
      expect(trip.coordinates, "27°26'N · 114°10'E");
      expect(trip.stampMain, 'WUGONGSH');
      expect(trip.stampSub, 'CN');
      expect(trip.routeDistance, '13.5 公里 · 1800 米爬升');
      expect(trip.highlightsTitle, '看点');
      expect(trip.ticketTitle, '罗霄山脉 · 徒步');
      expect(trip.ticketNo, startsWith('No. '));
    });

    test('里程碑 → 途经点/城镇/日程（L1 规则：首 0 末 distanceKm）', () {
      final TripData trip = buildJournalTripData(
        _route(),
        copy: journalTestCopy,
      );

      expect(trip.routeStops.length, 3);
      expect(trip.routeStops.first.num, 1);
      expect(trip.routeStops.first.x, 8); // km=0 → 比例 0
      expect(trip.routeStops.last.x, closeTo(92, 0.01)); // km=13.5 → 8+84
      expect(trip.routeStops.first.y, 42);
      expect(trip.routeStops[1].y, 60);

      expect(trip.mapTowns.length, 3);
      expect(trip.mapTowns.first.name, '龙山村');

      expect(trip.schedule.length, 3);
      expect(trip.schedule.first.time, '0 km');
      expect(trip.schedule.first.title, '龙山村');
      expect(trip.schedule[1].time, '6 km');
      expect(trip.schedule.last.sub, '白鹤峰峰顶，可看云海日出');
    });

    test('dateLabel/dayNumber 跟随会话历史', () {
      final TripData fresh = buildJournalTripData(
        _route(),
        copy: journalTestCopy,
      );
      expect(fresh.dayNumber, '1');
      expect(fresh.dateLabel, '待出发');

      final TripData walked = buildJournalTripData(
        _route(),
        history: JournalTripHistory(
          sessionCount: 3,
          lastSessionEndedAt: DateTime(2026, 12, 12, 18, 30),
        ),
        copy: journalTestCopy,
      );
      expect(walked.dayNumber, '3');
      expect(walked.dateLabel, '2026.12.12');
    });

    test('叙事段驱动文案与照片池（去重、封面保底）', () {
      final TripData trip = buildJournalTripData(
        _route(),
        segments: const <NarrativeSegment>[_seg0, _seg1],
        copy: journalTestCopy,
      );

      expect(trip.editorialHeading, '石阶入竹林的安静起步');
      expect(trip.editorialProse, contains('石阶两旁全是高耸的翠竹'));
      expect(trip.editorialProse, contains('高山草甸像海浪一样铺到天边'));
      expect(trip.stickyQuote, '没有急着加快脚步，而是像进入心流一样，把呼吸放慢到刚刚好的节奏。');
      expect(trip.minimalCaption, '龙山村后竹林间的晨雾石径。');
      expect(trip.weatherNote, '晨雾微润');
      expect(trip.tornNote, contains('晨雾微润'));

      // 封面 + 2 段各 1 张（seg0 与 seg2 同源去重 → 不重复）。
      expect(trip.photos.length, 3);
      expect(
        trip.photos.first.src,
        'assets/images/route_cover_wugongshan-classic.jpg',
      );
      expect(trip.photos.first.aspect, JournalPhotoAspect.square);
      expect(trip.photos[1].aspect, JournalPhotoAspect.landscape);
    });

    test('叙事段缺失时走结构兜底（纯函数对任意路线可用）', () {
      final TripData trip = buildJournalTripData(
        _route(),
        copy: journalTestCopy,
      );

      expect(trip.editorialHeading, '武功山经典线');
      expect(trip.editorialProse, contains('这条路线风景优美。'));
      expect(trip.editorialProse, contains('山脊线上视野开阔。'));
      expect(trip.stickyQuote, '2 天 · 高山草甸，值得慢慢走。');
      expect(trip.minimalCaption, '难度 3/5 · 13.5 公里 · 爬升 1800 米。');
      expect(trip.weatherNote, '5-10 月');
      expect(trip.tornNote, '注意补给，慢慢走~');
      expect(trip.photos.length, 1); // 只有封面
      expect(trip.photos.first.caption, '武功山经典线');
    });

    test('地形映射三档', () {
      expect(
        buildJournalTripData(_route(), copy: journalTestCopy).mapTerrain,
        TripMapTerrain.alpine,
      );
      expect(
        buildJournalTripData(
          _route(terrain: <TerrainTag>[TerrainTag.forest, TerrainTag.creek]),
          copy: journalTestCopy,
        ).mapTerrain,
        TripMapTerrain.riverHills,
      );
      expect(
        buildJournalTripData(
          _route(terrain: const <TerrainTag>[]),
          copy: journalTestCopy,
        ).mapTerrain,
        TripMapTerrain.alpine,
      );
    });

    test('JSON 往返稳定', () {
      final TripData trip = buildJournalTripData(
        _route(),
        segments: const <NarrativeSegment>[_seg0, _seg1],
        copy: journalTestCopy,
      );
      final TripData roundTrip = TripData.fromJson(trip.toJson());
      expect(roundTrip == trip, isTrue);
    });
  });
}
