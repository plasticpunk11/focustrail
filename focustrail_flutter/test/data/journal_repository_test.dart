import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/repositories/journal_repository.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/services/journal_store.dart';

import '../helpers/sqlite_native.dart';

TripData _trip({String title = '武功山', String date = '2026.12.13'}) =>
    TripData(
      id: 'wugongshan-classic',
      title: title,
      location: '江西 · 萍乡',
      regionTag: '罗霄山脉',
      coordinates: "27°27'N · 114°10'E",
      weatherNote: '多云',
      dayNumber: '2',
      dateLabel: date,
      stampMain: 'WUGONG',
      stampSub: 'CN',
      routeDistance: '22 km · 1800 m 爬升',
      routeStops: const <JournalRouteStop>[
        JournalRouteStop(num: 1, name: '山脚', x: 8, y: 42),
        JournalRouteStop(num: 2, name: '金顶', x: 92, y: 60),
      ],
      mapTowns: const <JournalMapTown>[
        JournalMapTown(name: '萍乡', x: 20, y: 30),
      ],
      mapTerrain: TripMapTerrain.alpine,
      highlightsTitle: '看点',
      highlights: const <String>['高山草甸', '云海'],
      schedule: const <JournalScheduleItem>[
        JournalScheduleItem(time: '0 km', title: '山脚', sub: '出发'),
      ],
      editorialHeading: '云中草甸',
      editorialProse: '风从山脊吹过。',
      minimalCaption: '发云界的早晨',
      stickyQuote: '慢慢走',
      tornNote: '注意补给',
      ticketTitle: '徒步 · 武功山',
      ticketNo: 'No. 0001',
      photos: const <JournalTripPhoto>[
        JournalTripPhoto(
          id: 'cover',
          src: 'assets/images/route_cover_wugongshan-classic.jpg',
          alt: '武功山路线图',
          caption: '路线资料图',
          aspect: JournalPhotoAspect.square,
        ),
      ],
    );

JournalEditorSnapshot _editor({String title = '武功山'}) {
  final TripData trip = _trip(title: title);
  return JournalEditorSnapshot(
    trip: trip,
    templateId: JournalTemplateId.editorialSpread,
    styleVariant: 2,
    paperStyle: JournalPaperStyle.kraftDots,
    fontStyle: JournalFontStyle.literary,
    elements: <JournalElement>[
      const JournalHeaderElement(
        id: 'header-1',
        x: 20,
        y: 30,
        width: 380,
        rotation: 0,
        zIndex: 2,
        dayNumber: '02',
        title: '云中草甸',
        subtitle: '武功山',
        variant: JournalHeaderVariant.editorial,
        kicker: 'TRAIL NOTES',
      ),
      const JournalDoodleElement(
        id: 'doodle-1',
        x: 300,
        y: 520,
        width: 42,
        rotation: 6,
        zIndex: 8,
        kind: JournalDoodleKind.heart,
        color: '#1F2924',
      ),
    ],
    strokes: const <JournalBrushStroke>[
      JournalBrushStroke(
        id: 'stroke-1',
        points: <JournalBrushPoint>[
          JournalBrushPoint(x: 10, y: 20),
          JournalBrushPoint(x: 30.5, y: 40.25),
        ],
        color: '#C83E37',
        width: 6,
        mode: JournalBrushMode.highlighter,
      ),
    ],
  );
}

/// 供 widget 流程复用的固定编辑快照。
JournalEditorSnapshot testJournalEditor({String title = '武功山'}) =>
    _editor(title: title);

void main() {
  setUpAll(configureTestSqlite);

  late AppDatabase db;
  late JournalRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = JournalRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('页面完整快照经 JSON/drift 往返，更新保留 savedAt', () async {
    final DateTime first = DateTime.utc(2026, 12, 13, 8);
    final SavedJournalPage created = await repository.savePage(
      _editor(),
      now: first,
    );
    expect(created.id, isNotEmpty);

    final JournalPageBatch batch = await repository.getPages();
    expect(batch.corruptedPageIds, isEmpty);
    expect(batch.pages, hasLength(1));
    final SavedJournalPage restored = batch.pages.single;
    expect(restored.toJson(), created.toJson());
    expect(restored.trip, _trip());
    expect(restored.styleVariant, 2);
    expect(restored.elements, _editor().elements);
    expect(restored.strokes, _editor().strokes);

    final DateTime second = DateTime.utc(2026, 12, 14, 9);
    final SavedJournalPage updated = await repository.savePage(
      _editor(title: '更新后的路线快照'),
      pageId: created.id,
      now: second,
    );
    expect(updated.id, created.id);
    expect(updated.savedAt, created.savedAt);
    expect(updated.updatedAt, second.toIso8601String());
    expect((await repository.getPages()).pages, hasLength(1));
    expect(
      (await repository.getPages()).pages.single.tripTitle,
      '更新后的路线快照',
    );
  });

  test('草稿完整恢复，清空后不存在', () async {
    final JournalDraft draft = JournalDraft(
      editor: _editor(),
      editingPageId: 'page-1',
      isDirty: true,
      updatedAt: DateTime.utc(2026, 12, 13, 10),
    );
    await repository.saveDraft(draft);
    final JournalDraft? restored = await repository.getDraft();
    expect(restored, isNotNull);
    expect(restored!.editor, draft.editor);
    expect(restored.editingPageId, 'page-1');
    expect(restored.isDirty, isTrue);

    await repository.clearDraft();
    expect(await repository.getDraft(), isNull);
  });

  test('创作累计只增不减，模板去重且 Remix 单独计数', () async {
    await repository.recordTemplateUsed(
      JournalTemplateId.routeGuide,
      remix: false,
    );
    await repository.recordTemplateUsed(
      JournalTemplateId.routeGuide,
      remix: true,
    );
    await repository.recordTemplateUsed(
      JournalTemplateId.filmDarkroom,
      remix: false,
    );
    await repository.recordCreativeEvent(JournalCreativeEvent.stroke);
    await repository.recordCreativeEvent(JournalCreativeEvent.sticker);
    await repository.recordCreativeEvent(JournalCreativeEvent.frame);
    await repository.recordCreativeEvent(JournalCreativeEvent.export);

    final JournalCreativeStats stats = await repository.getCreativeStats();
    expect(stats.remixCount, 1);
    expect(stats.usedTemplates, hasLength(2));
    expect(stats.strokeCountTotal, 1);
    expect(stats.stickerAddCount, 1);
    expect(stats.frameChangeCount, 1);
    expect(stats.exportCount, 1);

    final SavedJournalPage page = await repository.savePage(_editor());
    await repository.deletePage(page.id);
    expect((await repository.getCreativeStats()).exportCount, 1);
    expect((await repository.getCreativeStats()).strokeCountTotal, 1);
  });

  test('领取幂等、未知 ID 拒绝，clearAll 清空全部旅记数据', () async {
    final DateTime at = DateTime.utc(2026, 12, 13, 12);
    expect(
      await repository.claimAchievement('ach-first-step', claimedAt: at),
      isTrue,
    );
    expect(
      await repository.claimAchievement(
        'ach-first-step',
        claimedAt: at.add(const Duration(days: 1)),
      ),
      isFalse,
    );
    final Map<String, DateTime> claimed = await repository
        .getClaimedAchievements();
    expect(claimed.values.single, at);
    expect(
      () => repository.claimAchievement('fake-id'),
      throwsArgumentError,
    );

    await repository.savePage(_editor());
    await repository.saveDraft(
      JournalDraft(
        editor: _editor(),
        editingPageId: null,
        isDirty: true,
        updatedAt: at,
      ),
    );
    await repository.recordCreativeEvent(JournalCreativeEvent.export);
    await repository.clearAll();

    expect((await repository.getPages()).pages, isEmpty);
    expect(await repository.getDraft(), isNull);
    expect(await repository.getClaimedAchievements(), isEmpty);
    expect((await repository.getCreativeStats()).exportCount, 0);
  });

  test('坏页被隔离，合法页仍可读取', () async {
    final SavedJournalPage good = await repository.savePage(_editor());
    await db
        .into(db.journalPages)
        .insert(
          JournalPagesCompanion.insert(
            id: 'broken',
            tripId: 'broken',
            tripTitle: '坏页',
            location: '',
            dateLabel: '',
            templateId: 'route-guide',
            paperStyle: 'cream-dots',
            fontStyle: 'literary',
            elementsJson: 'not-json',
            strokesJson: '[]',
            savedAtMs: 1,
            updatedAtMs: 2,
          ),
        );

    final JournalPageBatch batch = await repository.getPages();
    expect(batch.pages.map((SavedJournalPage p) => p.id), <String>[good.id]);
    expect(batch.corruptedPageIds, <String>['broken']);
  });
}
