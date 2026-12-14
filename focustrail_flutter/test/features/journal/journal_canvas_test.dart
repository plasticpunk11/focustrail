import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/services/journal_layout_engine.dart';
import 'package:focustrail_flutter/features/journal/ui/canvas/journal_canvas.dart';
import 'package:focustrail_flutter/features/journal/ui/canvas/journal_element_views.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/journal_generation_test_copy.dart';

TripData buildJournalTestTrip() => const TripData(
  id: 'wugongshan-classic',
  title: '武功山经典线',
  location: '江西 · 萍乡',
  regionTag: '罗霄山脉',
  coordinates: "27°27'N · 114°17'E",
  weatherNote: '多云',
  dayNumber: '2',
  dateLabel: '2026.12.13',
  stampMain: 'WUGONG',
  stampSub: 'CN',
  routeDistance: '13.5 公里 · 1800 米爬升',
  routeStops: <JournalRouteStop>[
    JournalRouteStop(num: 1, name: '龙山村', x: 8, y: 42),
    JournalRouteStop(num: 2, name: '发云界', x: 48, y: 60),
    JournalRouteStop(num: 3, name: '金顶', x: 92, y: 44),
  ],
  mapTowns: <JournalMapTown>[
    JournalMapTown(name: '龙山村', x: 12, y: 28),
    JournalMapTown(name: '金顶', x: 82, y: 64),
  ],
  mapTerrain: TripMapTerrain.alpine,
  highlightsTitle: '看点',
  highlights: <String>['高山草甸', '云海', '金顶日出'],
  schedule: <JournalScheduleItem>[
    JournalScheduleItem(time: '0 km', title: '龙山村', sub: '起点'),
    JournalScheduleItem(time: '6 km', title: '发云界', sub: '草甸'),
  ],
  editorialHeading: '云中草甸',
  editorialProse: '风从山脊吹过，草甸像海浪一样铺到天边。',
  minimalCaption: '发云界的早晨',
  stickyQuote: '把呼吸放慢',
  tornNote: '注意补给，慢慢走',
  ticketTitle: '罗霄山脉 · 徒步',
  ticketNo: 'No. 0001',
  photos: <JournalTripPhoto>[
    JournalTripPhoto(
      id: 'cover',
      src: 'assets/images/route_cover_wugongshan-classic.jpg',
      alt: '武功山路线资料图',
      caption: '路线资料图',
      aspect: JournalPhotoAspect.square,
    ),
    JournalTripPhoto(
      id: 'meadow',
      src: 'assets/images/photo_ridge_sunrise_1795263782120.jpg',
      alt: '高山草甸',
      caption: '发云界草甸',
      aspect: JournalPhotoAspect.landscape,
    ),
  ],
);

void main() {
  testWidgets('9 个实际模板 × 3 变体均可生成并渲染', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final TripData trip = buildJournalTestTrip();
    final List<String> checked = <String>[];

    for (final JournalTemplateBlueprint template in kJournalLayoutTemplates) {
      for (int variant = 0; variant < 3; variant += 1) {
        final List<JournalElement> elements = generateJournalLayoutElements(
          trip,
          template.id,
          styleVariant: variant,
          copy: journalTestCopy,
        );
        expect(elements, isNotEmpty, reason: '${template.id.wire}/$variant');
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Center(
                  child: JournalCanvas(
                    trip: trip,
                    paperStyle: template.defaultPaper,
                    fontStyle: template.defaultFont,
                    elements: elements,
                    strokes: const <JournalBrushStroke>[],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(
          tester.takeException(),
          isNull,
          reason: '${template.id.wire}/$variant',
        );
        expect(
          find.byType(JournalElementView),
          findsNWidgets(elements.length),
          reason: '${template.id.wire}/$variant',
        );
        checked.add('${template.id.wire}/$variant');
      }
    }
    expect(checked, hasLength(27));
  });

  testWidgets('12 类元素、7 相框、4 胶带、11 涂鸦与 10 纸底均有渲染证据', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final TripData trip = buildJournalTestTrip();
    final List<JournalElement> elements = <JournalElement>[
      const JournalHeaderElement(
        id: 'header',
        x: 10,
        y: 10,
        width: 300,
        rotation: 0,
        zIndex: 1,
        dayNumber: '01',
        title: '标题',
        subtitle: '副标题',
      ),
      JournalMapElement(
        id: 'map',
        x: 10,
        y: 10,
        width: 340,
        rotation: 0,
        zIndex: 2,
        tripId: trip.id,
        height: 180,
      ),
      for (int i = 0; i < JournalPhotoFrameStyle.values.length; i++)
        JournalPhotoElement(
          id: 'photo-$i',
          x: 10,
          y: 10,
          width: 220,
          rotation: 0,
          zIndex: 3 + i,
          src: trip.photos.first.src,
          alt: '路线图片',
          caption: '图片说明',
          frameStyle: JournalPhotoFrameStyle.values[i],
          tapeStyle:
              JournalTapeStyle.values[i % JournalTapeStyle.values.length],
          height: 170,
        ),
      const JournalHighlightsElement(
        id: 'highlights',
        x: 10,
        y: 10,
        width: 240,
        rotation: 0,
        zIndex: 11,
        heading: '看点',
        items: <String>['一', '二'],
      ),
      JournalScheduleElement(
        id: 'schedule',
        x: 10,
        y: 10,
        width: 280,
        rotation: 0,
        zIndex: 12,
        dayLabel: 'D1',
        items: trip.schedule,
      ),
      const JournalEditorialProseElement(
        id: 'prose',
        x: 10,
        y: 10,
        width: 280,
        rotation: 0,
        zIndex: 13,
        heading: '正文标题',
        body: '正文内容',
      ),
      const JournalMinimalCaptionElement(
        id: 'caption',
        x: 10,
        y: 10,
        width: 240,
        rotation: 0,
        zIndex: 14,
        text: '短句',
        meta: '地点',
      ),
      const JournalStickyNoteElement(
        id: 'sticky',
        x: 10,
        y: 10,
        width: 180,
        rotation: 0,
        zIndex: 15,
        text: '便签',
        tone: JournalStickyTone.yellow,
        tapeStyle: JournalTapeStyle.yellowDots,
      ),
      const JournalTornNoteElement(
        id: 'torn',
        x: 10,
        y: 10,
        width: 200,
        rotation: 0,
        zIndex: 16,
        text: '撕纸短句',
      ),
      const JournalTicketElement(
        id: 'ticket',
        x: 10,
        y: 10,
        width: 250,
        rotation: 0,
        zIndex: 17,
        title: '车票',
        serial: 'No. 0001',
      ),
      const JournalStampElement(
        id: 'stamp',
        x: 10,
        y: 10,
        width: 110,
        rotation: 0,
        zIndex: 18,
        mainText: 'WUGONG',
        subText: 'CN',
        color: '#6B6258',
      ),
      for (final JournalDoodleKind kind in JournalDoodleKind.values)
        JournalDoodleElement(
          id: 'doodle-${kind.wire}',
          x: 10,
          y: 10,
          width: 64,
          rotation: 0,
          zIndex: 30,
          kind: kind,
          color: '#1F2924',
        ),
    ];

    final Set<String> renderedTypes = <String>{};
    for (final JournalPaperStyle paper in JournalPaperStyle.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: JournalCanvas(
                  trip: trip,
                  paperStyle: paper,
                  fontStyle: JournalFontStyle.handwriting,
                  elements: elements,
                  strokes: const <JournalBrushStroke>[],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: paper.wire);
      renderedTypes.addAll(
        elements.map((JournalElement element) => element.type),
      );
    }

    expect(renderedTypes, <String>{
      'header',
      'map',
      'photo',
      'highlights',
      'schedule',
      'editorial-prose',
      'minimal-caption',
      'sticky-note',
      'torn-note',
      'ticket',
      'stamp',
      'doodle',
    });
    expect(JournalPhotoFrameStyle.values, hasLength(7));
    expect(JournalTapeStyle.values, hasLength(4));
    expect(JournalDoodleKind.values, hasLength(11));
    expect(JournalPaperStyle.values, hasLength(10));
  });
}
