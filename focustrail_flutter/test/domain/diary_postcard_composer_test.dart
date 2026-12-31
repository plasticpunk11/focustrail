import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/diary.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/diary_postcard_composer.dart';

DiaryEntry _hike({
  String id = 'diary-h1',
  required DateTime endedAt,
  String title = '标题',
  String routeName = '武功山经典穿越',
  String region = '中国·江西·萍乡',
  String coverImage = 'assets/images/cover.jpg',
  String excerpt = '第一段正文',
  int? visitOrdinal = 1,
  List<LatLngPoint> track = const <LatLngPoint>[],
  double? trackTotalMeters,
}) => DiaryEntry(
  id: id,
  kind: DiaryKind.hike,
  sessionId: id.replaceFirst('diary-', ''),
  routeId: 'route-1',
  title: title,
  routeName: routeName,
  region: region,
  coverImage: coverImage,
  startedAt: endedAt.subtract(const Duration(minutes: 30)),
  endedAt: endedAt,
  dateKey:
      '${endedAt.year}-${endedAt.month.toString().padLeft(2, '0')}-'
      '${endedAt.day.toString().padLeft(2, '0')}',
  effectiveSeconds: 1800,
  durationMinutes: 30,
  distanceM: 4200,
  weather: '晴',
  visitOrdinal: visitOrdinal,
  track: track,
  trackTotalMeters: trackTotalMeters,
  moments: <DiaryMoment>[
    DiaryMoment(
      timeLabel: '09:00',
      placeLabel: '发云界',
      title: title,
      content: excerpt,
      photoUrl: coverImage,
      elevationM: 1200,
      weather: '晴',
      segmentIndex: 0,
    ),
  ],
);

DiaryEntry _roam({
  String id = 'diary-r1',
  required DateTime endedAt,
  List<DiaryEncounter> encounters = const <DiaryEncounter>[],
  String? opening = '从巷口出发。',
  String coverImage = 'assets/images/kyoto.jpg',
  List<LatLngPoint> track = const <LatLngPoint>[],
}) => DiaryEntry(
  id: id,
  kind: DiaryKind.roam,
  sessionId: id.replaceFirst('diary-', ''),
  routeId: 'roam:kyoto:seed-a',
  title: '京都 · 漫无目的地走了一会儿',
  routeName: '京都',
  region: '关西',
  coverImage: coverImage,
  startedAt: endedAt.subtract(const Duration(minutes: 30)),
  endedAt: endedAt,
  dateKey:
      '${endedAt.year}-${endedAt.month.toString().padLeft(2, '0')}-'
      '${endedAt.day.toString().padLeft(2, '0')}',
  effectiveSeconds: 1800,
  durationMinutes: 30,
  distanceM: 2600,
  weather: '',
  opening: opening,
  closing: '回到起点。',
  encounters: encounters,
  track: track,
);

DiaryEncounter _enc(String poiId, {double atM = 100}) => DiaryEncounter(
  poiId: poiId,
  name: '地点 $poiId',
  category: RoamPoiCategory.cafe,
  atM: atM,
  line: '路过 $poiId 的句子',
);

void main() {
  final DateTime day1 = DateTime(2026, 12, 18, 9);
  final DateTime day2 = DateTime(2026, 12, 20, 15);

  test('徒步日记 → 1 张行程明信片，字段与 ID 稳定', () {
    final DiaryEntry entry = _hike(id: 'diary-h1', endedAt: day1);
    final List<DiaryPostcard> cards = composeDiaryPostcards(<DiaryEntry>[
      entry,
    ]);
    expect(cards, hasLength(1));
    final DiaryPostcard card = cards.single;
    expect(card.id, 'postcard-diary-h1-trip');
    expect(card.type, DiaryPostcardType.trip);
    expect(card.diaryId, 'diary-h1');
    expect(card.diaryKind, DiaryKind.hike);
    expect(card.title, entry.title);
    expect(card.routeName, '武功山经典穿越');
    expect(card.region, '中国·江西·萍乡');
    expect(card.image, entry.coverImage);
    expect(card.message, entry.excerpt);
    expect(card.visitOrdinal, 1);
    expect(card.date, day1);
    expect(card.postmarkDate, day1);
    expect(card.startedAt, entry.startedAt);
    expect(card.endedAt, entry.endedAt);
    expect(card.durationMinutes, 30);
    expect(card.distanceM, 4200);
    expect(card.category, isNull);
  });

  test('轨迹与进度：行程卡按本次里程 / 路线总里程，路过卡按 atM / 总里程', () {
    const List<LatLngPoint> track = <LatLngPoint>[
      LatLngPoint(lat: 27.0, lng: 114.0, ele: 100),
      LatLngPoint(lat: 27.01, lng: 114.01, ele: 200),
    ];
    final DiaryPostcard hike = composeDiaryPostcards(<DiaryEntry>[
      _hike(
        id: 'diary-t1',
        endedAt: day1,
        track: track,
        trackTotalMeters: 8400,
      ),
    ]).single;
    expect(hike.track, track);
    expect(hike.trackProgress, closeTo(0.5, 1e-9));

    final DiaryPostcard fallback = composeDiaryPostcards(<DiaryEntry>[
      _hike(id: 'diary-t2', endedAt: day1),
    ]).single;
    expect(fallback.track, isEmpty);
    expect(fallback.trackProgress, 1.0);

    final List<DiaryPostcard> roam = composeDiaryPostcards(<DiaryEntry>[
      _roam(
        id: 'diary-r3',
        endedAt: day1,
        track: track,
        encounters: <DiaryEncounter>[
          _enc('p0', atM: 100),
          _enc('p1', atM: 1950),
        ],
      ),
    ]);
    expect(roam.first.track, track);
    expect(roam.first.trackProgress, closeTo(100 / 2600, 1e-9));
    expect(roam.last.trackProgress, closeTo(1950 / 2600, 1e-9));

    final DiaryPostcard roamTrip = composeDiaryPostcards(<DiaryEntry>[
      _roam(id: 'diary-r4', endedAt: day1, track: track),
    ]).single;
    expect(roamTrip.track, track);
    expect(roamTrip.trackProgress, 1.0);
  });

  test('徒步第 2 次来保留 visitOrdinal；第 1 次为 1', () {
    final DiaryPostcard first = composeDiaryPostcards(<DiaryEntry>[
      _hike(id: 'diary-a', endedAt: day1, visitOrdinal: 1),
    ]).single;
    final DiaryPostcard second = composeDiaryPostcards(<DiaryEntry>[
      _hike(id: 'diary-b', endedAt: day2, visitOrdinal: 2),
    ]).single;
    expect(first.visitOrdinal, 1);
    expect(second.visitOrdinal, 2);
  });

  test('漫游每个路过 1 张路过卡，ID 按 poiId 稳定', () {
    final DiaryEntry entry = _roam(
      id: 'diary-r1',
      endedAt: day1,
      encounters: <DiaryEncounter>[_enc('p0', atM: 100), _enc('p1', atM: 500)],
    );
    final List<DiaryPostcard> cards = composeDiaryPostcards(<DiaryEntry>[
      entry,
    ]);
    expect(cards, hasLength(2));
    expect(cards.map((DiaryPostcard p) => p.id).toList(), <String>[
      'postcard-diary-r1-enc-p0',
      'postcard-diary-r1-enc-p1',
    ]);
    for (final DiaryPostcard card in cards) {
      expect(card.type, DiaryPostcardType.encounter);
      expect(card.diaryKind, DiaryKind.roam);
      expect(card.image, entry.coverImage);
      expect(card.routeName, entry.routeName);
      expect(card.region, entry.region);
      expect(card.category, RoamPoiCategory.cafe);
      expect(card.visitOrdinal, isNull);
    }
    expect(cards.first.title, '地点 p0');
    expect(cards.first.message, '路过 p0 的句子');
    expect(cards.first.atM, 100);
    expect(cards.last.atM, 500);
  });

  test('漫游无路过时兜底 1 张行程卡', () {
    final DiaryEntry entry = _roam(id: 'diary-r2', endedAt: day2);
    final List<DiaryPostcard> cards = composeDiaryPostcards(<DiaryEntry>[
      entry,
    ]);
    expect(cards, hasLength(1));
    final DiaryPostcard card = cards.single;
    expect(card.id, 'postcard-diary-r2-trip');
    expect(card.type, DiaryPostcardType.trip);
    expect(card.diaryKind, DiaryKind.roam);
    expect(card.title, entry.title);
    expect(card.message, entry.opening);
    expect(card.visitOrdinal, isNull);
  });

  test('排序：endedAt 倒序；同会话内路过在前、行程卡在后', () {
    final DiaryEntry hike = _hike(id: 'diary-h', endedAt: day1);
    final DiaryEntry roamEmpty = _roam(id: 'diary-r', endedAt: day1);
    final DiaryEntry roamWith = _roam(
      id: 'diary-r2',
      endedAt: day2,
      encounters: <DiaryEncounter>[_enc('p1', atM: 900), _enc('p0', atM: 200)],
    );
    final List<DiaryPostcard> cards = composeDiaryPostcards(<DiaryEntry>[
      hike,
      roamEmpty,
      roamWith,
    ]);
    // day2 的路过在前（按 atM 正序），随后 day1 的两张（按 diaryId）。
    expect(cards.map((DiaryPostcard p) => p.id).toList(), <String>[
      'postcard-diary-r2-enc-p0',
      'postcard-diary-r2-enc-p1',
      'postcard-diary-h-trip',
      'postcard-diary-r-trip',
    ]);
  });

  test('空输入返回空列表且不可变', () {
    final List<DiaryPostcard> cards = composeDiaryPostcards(
      const <DiaryEntry>[],
    );
    expect(cards, isEmpty);
    expect(
      () => cards.add(cards.firstOrNull ?? _dummy()),
      throwsUnsupportedError,
    );
  });
}

DiaryPostcard _dummy() => DiaryPostcard(
  id: 'x',
  type: DiaryPostcardType.trip,
  diaryId: 'd',
  diaryKind: DiaryKind.hike,
  date: DateTime(2026),
  title: 't',
  routeName: 'r',
  region: '',
  image: '',
  message: '',
  startedAt: DateTime(2026),
  endedAt: DateTime(2026),
  durationMinutes: 0,
  distanceM: 0,
);
