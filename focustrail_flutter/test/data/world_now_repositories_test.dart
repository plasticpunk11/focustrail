import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/repositories/aspiration_repository.dart';
import 'package:focustrail_flutter/data/repositories/future_letter_repository.dart';
import 'package:focustrail_flutter/data/repositories/world_postcard_repository.dart';
import 'package:focustrail_flutter/data/store/web_memory_world_now_stores.dart';
import 'package:focustrail_flutter/domain/models/aspiration.dart';
import 'package:focustrail_flutter/domain/models/future_letter.dart';
import 'package:focustrail_flutter/domain/models/world_postcard_record.dart';

import '../helpers/sqlite_native.dart';

void main() {
  setUpAll(configureTestSqlite);

  group('AspirationRepository', () {
    late AppDatabase db;
    late AspirationRepository repo;

    setUp(() {
      db = AppDatabase.memory();
      repo = AspirationRepository(db);
    });

    tearDown(() => db.close());

    test('upsert / getAll / watchAll / delete 往返完整字段', () async {
      const Aspiration first = Aspiration(
        id: 'asp-1',
        kind: AspirationKind.place,
        title: '京都',
        placeId: 'kyoto',
        countryCode: 'JP',
        lat: 35.0116,
        lng: 135.7681,
        utcOffsetMinutes: 540,
        note: '想看一次秋天的岚山',
        targetDate: '2027-11-01',
        targetKm: 120,
        targetFocusMinutes: 600,
        baselineKm: 12.5,
        baselineFocusMinutes: 30,
        createdAt: '2026-12-28T08:00:00.000Z',
        updatedAt: '2026-12-28T08:00:00.000Z',
      );
      await repo.upsert(first);
      expect(await repo.getAll(), <Aspiration>[first]);

      final Aspiration achieved = first.copyWith(
        status: AspirationStatus.achieved,
        achievedAt: '2027-11-02T08:00:00.000Z',
        photoPath: 'photos/kyoto.jpg',
        updatedAt: '2027-11-02T08:00:00.000Z',
      );
      await repo.upsert(achieved);
      final List<Aspiration> all = await repo.getAll();
      expect(all, hasLength(1));
      expect(all.single.status, AspirationStatus.achieved);
      expect(all.single.achievedAt, '2027-11-02T08:00:00.000Z');
      expect(all.single.photoPath, 'photos/kyoto.jpg');
      expect(all.single.targetFocusMinutes, 600);
      expect(all.single.baselineFocusMinutes, 30);

      final List<Aspiration> watched = await repo.watchAll().first;
      expect(watched, <Aspiration>[achieved]);

      await repo.delete('asp-1');
      expect(await repo.getAll(), isEmpty);
    });

    test('按创建时间倒序返回', () async {
      await repo.upsert(
        const Aspiration(
          id: 'older',
          kind: AspirationKind.event,
          title: '看一次极光',
          createdAt: '2026-12-01T00:00:00.000Z',
          updatedAt: '2026-12-01T00:00:00.000Z',
        ),
      );
      await repo.upsert(
        const Aspiration(
          id: 'newer',
          kind: AspirationKind.place,
          title: '冰岛',
          createdAt: '2026-12-28T00:00:00.000Z',
          updatedAt: '2026-12-28T00:00:00.000Z',
        ),
      );
      final List<Aspiration> all = await repo.getAll();
      expect(all.map((Aspiration a) => a.id).toList(), <String>[
        'newer',
        'older',
      ]);
    });
  });

  group('FutureLetterRepository', () {
    late AppDatabase db;
    late FutureLetterRepository repo;

    setUp(() {
      db = AppDatabase.memory();
      repo = FutureLetterRepository(db);
    });

    tearDown(() => db.close());

    test('upsert / getAll / watchAll / delete 往返完整字段', () async {
      const FutureLetter letter = FutureLetter(
        id: 'letter-1',
        aspirationId: 'asp-1',
        routeId: 'wugongshan-classic',
        body: '做到那天，记得抬头看看。',
        createdAt: '2026-12-28T08:00:00.000Z',
        deliverAt: '2027-11-02T08:00:00.000Z',
      );
      await repo.upsert(letter);
      expect(await repo.getAll(), <FutureLetter>[letter]);
      expect(await repo.watchAll().first, <FutureLetter>[letter]);

      final FutureLetter opened = letter.copyWith(
        openedAt: '2027-11-02T09:00:00.000Z',
      );
      await repo.upsert(opened);
      final FutureLetter stored = (await repo.getAll()).single;
      expect(stored.isOpened, isTrue);
      expect(stored.openedAt, '2027-11-02T09:00:00.000Z');
      expect(stored.aspirationId, 'asp-1');

      await repo.delete('letter-1');
      expect(await repo.getAll(), isEmpty);
    });
  });

  group('WorldPostcardRepository', () {
    late AppDatabase db;
    late WorldPostcardRepository repo;

    setUp(() {
      db = AppDatabase.memory();
      repo = WorldPostcardRepository(db);
    });

    tearDown(() => db.close());

    test('upsert / getAll / watchAll / delete 往返完整字段', () async {
      const WorldPostcardRecord record = WorldPostcardRecord(
        id: 'postcard-1',
        routeId: 'wugongshan-classic',
        trekId: 'trek-1',
        completionCount: 2,
        placeId: 'wugongshan',
        eventId: 'event-1',
        templateId: 'template-1',
        note: '云海刚好漫过山脊',
        phraseId: 'phrase-1',
        effectiveSeconds: 3600,
        frontText: '武功山',
        createdAt: '2026-12-28T08:00:00.000Z',
      );
      await repo.upsert(record);
      expect(await repo.getAll(), <WorldPostcardRecord>[record]);
      expect(await repo.watchAll().first, <WorldPostcardRecord>[record]);

      final WorldPostcardRecord saved = record.copyWith(
        savedAt: '2026-12-28T08:05:00.000Z',
      );
      await repo.upsert(saved);
      final WorldPostcardRecord stored = (await repo.getAll()).single;
      expect(stored.isSaved, isTrue);
      expect(stored.savedAt, '2026-12-28T08:05:00.000Z');
      expect(stored.completionCount, 2);
      expect(stored.effectiveSeconds, 3600);

      await repo.delete('postcard-1');
      expect(await repo.getAll(), isEmpty);
    });
  });

  group('WebMemory 存储', () {
    test('心愿 / 未来信 / 明信片内存存储支持增改删与 watchAll', () async {
      final WebMemoryAspirationStore aspirations = WebMemoryAspirationStore();
      const Aspiration aspiration = Aspiration(
        id: 'a',
        kind: AspirationKind.place,
        title: '远方',
        createdAt: '2026-12-28T00:00:00.000Z',
        updatedAt: '2026-12-28T00:00:00.000Z',
      );
      await aspirations.upsert(aspiration);
      expect(await aspirations.getAll(), <Aspiration>[aspiration]);
      expect(await aspirations.watchAll().first, <Aspiration>[aspiration]);
      await aspirations.delete('a');
      expect(await aspirations.getAll(), isEmpty);

      final WebMemoryFutureLetterStore letters = WebMemoryFutureLetterStore();
      const FutureLetter letter = FutureLetter(
        id: 'l',
        body: '你好',
        createdAt: '2026-12-28T00:00:00.000Z',
      );
      await letters.upsert(letter);
      expect(await letters.getAll(), <FutureLetter>[letter]);
      await letters.delete('l');
      expect(await letters.getAll(), isEmpty);

      final WebMemoryWorldPostcardStore postcards =
          WebMemoryWorldPostcardStore();
      const WorldPostcardRecord record = WorldPostcardRecord(
        id: 'p',
        routeId: 'r',
        trekId: 't',
        completionCount: 1,
        placeId: 'place',
        createdAt: '2026-12-28T00:00:00.000Z',
      );
      await postcards.upsert(record);
      expect(await postcards.getAll(), <WorldPostcardRecord>[record]);
      await postcards.delete('p');
      expect(await postcards.getAll(), isEmpty);
    });
  });
}
