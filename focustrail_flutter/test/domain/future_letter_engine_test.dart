import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/future_letter.dart';
import 'package:focustrail_flutter/domain/services/future_letter_engine.dart';

void main() {
  const FutureLetterEngine engine = FutureLetterEngine();

  FutureLetter letter({
    String? aspirationId,
    String? deliverAt,
    String? openedAt,
  }) => FutureLetter(
    id: 'l',
    aspirationId: aspirationId,
    body: '写给做到那天的自己',
    createdAt: '2026-01-01T00:00:00.000Z',
    deliverAt: deliverAt,
    openedAt: openedAt,
  );

  test('挂在心愿上的信：心愿达成时解锁', () {
    final FutureLetter l = letter(aspirationId: 'a1');
    expect(
      engine.isDeliverable(
        l,
        aspirationAchieved: false,
        now: DateTime(2026, 12, 28),
      ),
      isFalse,
    );
    expect(
      engine.isDeliverable(
        l,
        aspirationAchieved: true,
        now: DateTime(2026, 12, 28),
      ),
      isTrue,
    );
  });

  test('无归属信：按 deliverAt 日期解锁，未设日期随时可读', () {
    final FutureLetter dated = letter(deliverAt: '2027-01-01');
    expect(
      engine.isDeliverable(
        dated,
        aspirationAchieved: false,
        now: DateTime(2026, 12, 31),
      ),
      isFalse,
    );
    expect(
      engine.isDeliverable(
        dated,
        aspirationAchieved: false,
        now: DateTime(2027, 1, 1),
      ),
      isTrue,
    );
    expect(
      engine.isDeliverable(
        letter(),
        aspirationAchieved: false,
        now: DateTime(2026, 1, 1),
      ),
      isTrue,
    );
  });

  test('已打开的信不再重复投递', () {
    expect(
      engine.isDeliverable(
        letter(openedAt: '2026-12-28T00:00:00.000Z'),
        aspirationAchieved: true,
        now: DateTime(2026, 12, 28),
      ),
      isFalse,
    );
  });

  test('deliverableLetters 只返回当前可解锁的信', () {
    final List<FutureLetter> letters = <FutureLetter>[
      letter(aspirationId: 'done'),
      letter(aspirationId: 'pending'),
      letter(deliverAt: '2027-01-01'),
      letter(),
    ];
    final List<FutureLetter> result = engine.deliverableLetters(
      letters,
      isAspirationAchieved: (String id) => id == 'done',
      now: DateTime(2026, 12, 28),
    );
    expect(result, hasLength(2));
    expect(result[0].aspirationId, 'done');
    expect(result[1].aspirationId, isNull);
  });
}
