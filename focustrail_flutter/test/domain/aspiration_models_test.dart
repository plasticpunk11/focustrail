import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/aspiration.dart';
import 'package:focustrail_flutter/domain/models/future_letter.dart';
import 'package:focustrail_flutter/domain/models/world_postcard_record.dart';

void main() {
  group('Aspiration', () {
    const Aspiration full = Aspiration(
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
      status: AspirationStatus.achieved,
      achievedAt: '2027-11-02T08:00:00.000Z',
      photoPath: 'photos/kyoto.jpg',
      createdAt: '2026-12-28T08:00:00.000Z',
      updatedAt: '2027-11-02T08:00:00.000Z',
    );

    test('fromJson / toJson 往返与相等性', () {
      final Aspiration parsed = Aspiration.fromJson(full.toJson());
      expect(parsed, full);
      expect(parsed.hashCode, full.hashCode);
      expect(parsed.isPlace, isTrue);
      expect(parsed.isEvent, isFalse);
      expect(parsed.isAchieved, isTrue);
      expect(
        parsed,
        isNot(
          full.copyWith(
            kind: AspirationKind.event,
            status: AspirationStatus.active,
          ),
        ),
      );
    });

    test('缺省可选字段时回退默认值', () {
      final Aspiration parsed = Aspiration.fromJson(<String, dynamic>{
        'id': 'asp-2',
        'kind': 'event',
        'title': '跑完半马',
        'createdAt': '2026-12-28T08:00:00.000Z',
        'updatedAt': '2026-12-28T08:00:00.000Z',
      });
      expect(parsed.isEvent, isTrue);
      expect(parsed.isPlace, isFalse);
      expect(parsed.isAchieved, isFalse);
      expect(parsed.placeId, isNull);
      expect(parsed.countryCode, isNull);
      expect(parsed.lat, isNull);
      expect(parsed.lng, isNull);
      expect(parsed.utcOffsetMinutes, isNull);
      expect(parsed.note, isNull);
      expect(parsed.targetDate, isNull);
      expect(parsed.targetKm, isNull);
      expect(parsed.targetFocusMinutes, isNull);
      expect(parsed.baselineKm, 0);
      expect(parsed.baselineFocusMinutes, 0);
      expect(parsed.status, AspirationStatus.active);
      expect(parsed.achievedAt, isNull);
      expect(parsed.photoPath, isNull);
    });

    test('copyWith 可清空可选字段并更新状态', () {
      final Aspiration cleared = full.copyWith(
        clearPlaceId: true,
        clearCountryCode: true,
        clearLat: true,
        clearLng: true,
        clearUtcOffsetMinutes: true,
        clearNote: true,
        clearTargetDate: true,
        clearTargetKm: true,
        clearTargetFocusMinutes: true,
        clearAchievedAt: true,
        clearPhotoPath: true,
        status: AspirationStatus.active,
        updatedAt: '2027-11-03T08:00:00.000Z',
      );
      expect(cleared.placeId, isNull);
      expect(cleared.countryCode, isNull);
      expect(cleared.lat, isNull);
      expect(cleared.lng, isNull);
      expect(cleared.utcOffsetMinutes, isNull);
      expect(cleared.note, isNull);
      expect(cleared.targetDate, isNull);
      expect(cleared.targetKm, isNull);
      expect(cleared.targetFocusMinutes, isNull);
      expect(cleared.achievedAt, isNull);
      expect(cleared.photoPath, isNull);
      expect(cleared.status, AspirationStatus.active);
      expect(cleared.updatedAt, '2027-11-03T08:00:00.000Z');
      expect(cleared.id, full.id);
    });

    test('未知 wire 值抛 FormatException', () {
      expect(() => AspirationKind.fromWire('bad'), throwsFormatException);
      expect(() => AspirationStatus.fromWire('bad'), throwsFormatException);
      expect(
        () => Aspiration.fromJson(<String, dynamic>{
          'id': 'a',
          'kind': 'bad',
          'title': 't',
          'createdAt': 'c',
          'updatedAt': 'u',
        }),
        throwsFormatException,
      );
    });
  });

  group('FutureLetter', () {
    const FutureLetter full = FutureLetter(
      id: 'letter-1',
      aspirationId: 'asp-1',
      routeId: 'wugongshan-classic',
      body: '做到那天，记得抬头看看。',
      createdAt: '2026-12-28T08:00:00.000Z',
      deliverAt: '2027-11-02T08:00:00.000Z',
      openedAt: '2027-11-02T09:00:00.000Z',
    );

    test('fromJson / toJson 往返、相等性与状态', () {
      final FutureLetter parsed = FutureLetter.fromJson(full.toJson());
      expect(parsed, full);
      expect(parsed.hashCode, full.hashCode);
      expect(parsed.isOpened, isTrue);
      expect(parsed.isSealed, isFalse);
      expect(parsed, isNot(full.copyWith(body: '另一句话')));
    });

    test('缺省可选字段与 copyWith 清空', () {
      final FutureLetter minimal = FutureLetter.fromJson(<String, dynamic>{
        'id': 'letter-2',
        'body': '写给未来的自己',
        'createdAt': '2026-12-28T08:00:00.000Z',
      });
      expect(minimal.aspirationId, isNull);
      expect(minimal.routeId, isNull);
      expect(minimal.deliverAt, isNull);
      expect(minimal.openedAt, isNull);
      expect(minimal.isSealed, isTrue);
      expect(minimal.isOpened, isFalse);

      final FutureLetter cleared = full.copyWith(
        clearAspirationId: true,
        clearRouteId: true,
        clearDeliverAt: true,
        clearOpenedAt: true,
      );
      expect(cleared.aspirationId, isNull);
      expect(cleared.routeId, isNull);
      expect(cleared.deliverAt, isNull);
      expect(cleared.openedAt, isNull);
      expect(cleared.body, full.body);
    });
  });

  group('WorldPostcardRecord', () {
    const WorldPostcardRecord full = WorldPostcardRecord(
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
      savedAt: '2026-12-28T08:05:00.000Z',
    );

    test('fromJson / toJson 往返、相等性与保存状态', () {
      final WorldPostcardRecord parsed = WorldPostcardRecord.fromJson(
        full.toJson(),
      );
      expect(parsed, full);
      expect(parsed.hashCode, full.hashCode);
      expect(parsed.isSaved, isTrue);
      expect(parsed, isNot(full.copyWith(note: '另一句')));
    });

    test('缺省可选字段与 copyWith 清空', () {
      final WorldPostcardRecord minimal =
          WorldPostcardRecord.fromJson(<String, dynamic>{
            'id': 'postcard-2',
            'routeId': 'r',
            'trekId': 't',
            'completionCount': 1,
            'placeId': 'p',
            'createdAt': '2026-12-28T08:00:00.000Z',
          });
      expect(minimal.eventId, isNull);
      expect(minimal.templateId, isNull);
      expect(minimal.note, isNull);
      expect(minimal.phraseId, isNull);
      expect(minimal.effectiveSeconds, 0);
      expect(minimal.frontText, isNull);
      expect(minimal.savedAt, isNull);
      expect(minimal.isSaved, isFalse);

      final WorldPostcardRecord cleared = full.copyWith(
        clearEventId: true,
        clearTemplateId: true,
        clearNote: true,
        clearPhraseId: true,
        clearFrontText: true,
        clearSavedAt: true,
      );
      expect(cleared.eventId, isNull);
      expect(cleared.templateId, isNull);
      expect(cleared.note, isNull);
      expect(cleared.phraseId, isNull);
      expect(cleared.frontText, isNull);
      expect(cleared.savedAt, isNull);
      expect(cleared.isSaved, isFalse);
      expect(cleared.effectiveSeconds, full.effectiveSeconds);
    });
  });
}
