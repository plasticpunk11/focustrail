import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';

/// 旧手账数据模型虽已停更，但仍由 `JournalStore` / 成就统计读取历史行；
/// 本测试锁定其 JSON 往返与几何/相等契约，防止读旧库时静默损坏。
void main() {
  Map<String, dynamic> baseElement(String type) => <String, dynamic>{
    'id': 'el-$type',
    'x': 12,
    'y': 24,
    'width': 180,
    'rotation': 0,
    'zIndex': 3,
    'type': type,
  };

  Map<String, dynamic> sampleTripJson() => <String, dynamic>{
    'id': 'trip-wugongshan',
    'title': '武功山',
    'location': '江西萍乡',
    'regionTag': '华东',
    'coordinates': '27.45°N 114.16°E',
    'weatherNote': '多云',
    'dayNumber': 'DAY 01',
    'dateLabel': '2026-11-21',
    'stampMain': 'WUGONGSHAN',
    'stampSub': 'FOCUS TRAIL',
    'routeDistance': '12.4 km',
    'routeStops': <Object?>[
      <String, dynamic>{
        'num': 1,
        'name': '沈子村',
        'x': 20,
        'y': 80,
        'labelSide': 'bottom',
      },
    ],
    'mapTowns': <Object?>[
      <String, dynamic>{'name': '萍乡', 'x': 35, 'y': 60},
    ],
    'mapTerrain': 'alpine',
    'highlightsTitle': '山脊云海',
    'highlights': <Object?>['发云界', '金顶'],
    'schedule': <Object?>[
      <String, dynamic>{'time': '09:40', 'title': '出发', 'sub': '沈子村'},
    ],
    'editorialHeading': '走向山脊',
    'editorialProse': '沿山脊线一路向前。',
    'minimalCaption': '在云海之上',
    'stickyQuote': '慢一点，看点更多',
    'tornNote': '天气转晴',
    'ticketTitle': '登山凭证',
    'ticketNo': 'NO.0042',
    'photos': <Object?>[
      <String, dynamic>{
        'id': 'p1',
        'src': 'assets/photos/wugongshan.jpg',
        'alt': '武功山',
        'caption': '山顶',
        'aspect': 'landscape',
      },
    ],
  };

  List<Map<String, dynamic>> sampleElements() => <Map<String, dynamic>>[
    <String, dynamic>{
      ...baseElement('header'),
      'dayNumber': '01',
      'title': '武功山',
      'subtitle': '山脊线',
      'variant': 'badge',
      'kicker': 'TRAIL LOG',
    },
    <String, dynamic>{
      ...baseElement('map'),
      'tripId': 'trip-wugongshan',
      'height': 210,
    },
    <String, dynamic>{
      ...baseElement('photo'),
      'src': 'assets/photos/01.jpg',
      'alt': '山脊',
      'caption': '云海',
      'frameStyle': 'polaroid',
      'tapeStyle': 'yellow-dots',
      'height': 160,
      'filmCode': 'ISO 400',
    },
    <String, dynamic>{
      ...baseElement('highlights'),
      'heading': '看点',
      'items': <Object?>['金顶', '发云界'],
      'bulletStyle': 'star',
    },
    <String, dynamic>{
      ...baseElement('schedule'),
      'dayLabel': 'DAY 01',
      'items': <Object?>[
        <String, dynamic>{'time': '09:40', 'title': '徒步', 'sub': '发云界'},
      ],
    },
    <String, dynamic>{
      ...baseElement('editorial-prose'),
      'kicker': 'FIELD NOTE',
      'heading': '山脊之上',
      'body': '风从山谷吹来。',
      'pullQuote': '步履不停',
    },
    <String, dynamic>{
      ...baseElement('minimal-caption'),
      'text': '一页山色',
      'meta': '2026-11-21',
      'showRule': true,
      'align': 'center',
    },
    <String, dynamic>{
      ...baseElement('sticky-note'),
      'text': '记得带防风衣',
      'tone': 'yellow',
      'tapeStyle': 'blue-stripes',
    },
    <String, dynamic>{...baseElement('torn-note'), 'text': '抵达营地'},
    <String, dynamic>{
      ...baseElement('ticket'),
      'title': '登山票',
      'serial': 'NO.001',
    },
    <String, dynamic>{
      ...baseElement('stamp'),
      'mainText': 'SUMMIT',
      'subText': '1918M',
      'color': '#2F5D50',
    },
    <String, dynamic>{
      ...baseElement('doodle'),
      'kind': 'compass',
      'color': '#2F5D50',
    },
  ];

  Map<String, dynamic> sampleSnapshotJson() => <String, dynamic>{
    'trip': sampleTripJson(),
    'templateId': 'route-guide',
    'styleVariant': 0,
    'paperStyle': 'cream-dots',
    'fontStyle': 'literary',
    'elements': sampleElements(),
    'strokes': <Object?>[
      <String, dynamic>{
        'id': 'stroke-1',
        'points': <Object?>[
          <String, dynamic>{'x': 1, 'y': 2},
          <String, dynamic>{'x': 3.5, 'y': 4.5},
        ],
        'color': '#2F5D50',
        'width': 2.5,
        'mode': 'pen',
      },
    ],
  };

  group('JournalElement JSON 往返', () {
    for (final Map<String, dynamic> raw in sampleElements()) {
      test('${raw['type']} 元素往返、几何复制与相等', () {
        final JournalElement element = JournalElement.fromJson(raw);
        expect(element.type, raw['type']);
        expect(element.toJson(), raw);
        expect(JournalElement.fromJson(element.toJson()), element);
        expect(element.hashCode, JournalElement.fromJson(raw).hashCode);
        expect(journalElementsShallowEqual(element, element), isTrue);

        final JournalElement moved = element.copyWithPosition(x: 40, y: 50);
        expect(moved.x, 40);
        expect(moved.y, 50);
        expect(moved, isNot(element));
        expect(moved.copyWithZIndex(9).zIndex, 9);
        expect(moved.copyWithRotation(1.5).rotation, 1.5);
        expect(
          element.copyWithGeometry(width: 200, rotation: 0.5, zIndex: 7).width,
          200,
        );
      });
    }

    test('列表序列化工具与 TripData 字段读取', () {
      final List<JournalElement> elements = journalElementsFromJson(
        sampleElements(),
      );
      expect(elements, hasLength(12));
      expect(journalElementsToJson(elements), sampleElements());
      expect(
        () => JournalElement.fromJson(<String, dynamic>{...baseElement('bad')}),
        throwsFormatException,
      );

      final TripData trip = TripData.fromJson(sampleTripJson());
      expect(trip.toJson(), sampleTripJson());
      expect(trip.routeStops.single.labelSide, 'bottom');
      expect(trip.mapTowns.single.name, '萍乡');
      expect(trip.schedule.single.time, '09:40');
      expect(trip.photos.single.aspect, JournalPhotoAspect.landscape);
      expect(trip.mapTerrain, TripMapTerrain.alpine);
    });
  });

  group('JournalEditorSnapshot / SavedJournalPage', () {
    test('快照往返、便捷 getter 与 copyWith', () {
      final JournalEditorSnapshot editor = JournalEditorSnapshot.fromJson(
        sampleSnapshotJson(),
      );
      expect(editor.toJson(), sampleSnapshotJson());
      expect(editor.tripId, 'trip-wugongshan');
      expect(editor.tripTitle, '武功山');
      expect(editor.location, '江西萍乡');
      expect(editor.dateLabel, '2026-11-21');
      expect(editor.elements, hasLength(12));
      expect(editor.strokes.single.points, hasLength(2));
      expect(editor.strokes.single.mode, JournalBrushMode.pen);

      final JournalEditorSnapshot copied = editor.copyWith(
        templateId: JournalTemplateId.minimalGallery,
        styleVariant: 1,
        paperStyle: JournalPaperStyle.mintDots,
        fontStyle: JournalFontStyle.handwriting,
      );
      expect(copied.templateId, JournalTemplateId.minimalGallery);
      expect(copied.styleVariant, 1);
      expect(copied.paperStyle, JournalPaperStyle.mintDots);
      expect(copied.fontStyle, JournalFontStyle.handwriting);
      expect(copied.copyWith(trip: editor.trip).trip, editor.trip);
      expect(
        copied.copyWith(elements: editor.elements).elements,
        editor.elements,
      );
      expect(copied.copyWith(strokes: editor.strokes).strokes, editor.strokes);
      expect(
        journalStrokesToJson(editor.strokes),
        sampleSnapshotJson()['strokes'],
      );
      expect(
        journalStrokesFromJson(
          sampleSnapshotJson()['strokes'] as List<Object?>,
        ),
        editor.strokes,
      );
    });

    test('已存页往返、copyWith、草稿与统计', () {
      final Map<String, dynamic> raw = <String, dynamic>{
        'id': 'page-1',
        ...sampleSnapshotJson(),
        'savedAt': '2026-11-21T12:00:00Z',
        'updatedAt': '2026-11-21T12:05:00Z',
      };
      final SavedJournalPage page = SavedJournalPage.fromJson(raw);
      expect(page.toJson(), raw);
      expect(page.tripId, 'trip-wugongshan');
      expect(page.tripTitle, '武功山');
      expect(page.location, '江西萍乡');
      expect(page.dateLabel, '2026-11-21');
      expect(page.editor.trip, page.trip);
      expect(page.copyWith(id: 'page-2').id, 'page-2');
      expect(page.copyWith(savedAt: 's').savedAt, 's');
      expect(page.copyWith(updatedAt: 'u').updatedAt, 'u');
      expect(page.hashCode, SavedJournalPage.fromJson(raw).hashCode);

      final JournalDraft draft = JournalDraft(
        editor: page.editor,
        editingPageId: 'page-1',
        isDirty: true,
        updatedAt: DateTime(2026, 11, 21),
      );
      expect(draft.copyWith(isDirty: false).isDirty, isFalse);
      expect(draft.copyWith(clearEditingPageId: true).editingPageId, isNull);
      expect(draft.copyWith(editingPageId: 'page-9').editingPageId, 'page-9');
      expect(
        draft.copyWith(updatedAt: DateTime(2026, 11, 22)).updatedAt.day,
        22,
      );

      const JournalCreativeStats stats = JournalCreativeStats(
        remixCount: 2,
        usedTemplates: <JournalTemplateId>[JournalTemplateId.routeGuide],
      );
      expect(stats.copyWith(remixCount: 3).remixCount, 3);
      expect(stats.copyWith(strokeCountTotal: 5).strokeCountTotal, 5);
      expect(stats.copyWith(stickerAddCount: 1).stickerAddCount, 1);
      expect(stats.copyWith(frameChangeCount: 2).frameChangeCount, 2);
      expect(stats.copyWith(exportCount: 1).exportCount, 1);
      expect(
        stats.copyWith(usedTemplates: JournalTemplateId.values).usedTemplates,
        JournalTemplateId.values,
      );
      expect(
        const JournalPageBatch(
          pages: <SavedJournalPage>[],
          corruptedPageIds: <String>['broken'],
        ).corruptedPageIds,
        <String>['broken'],
      );
    });
  });
}
