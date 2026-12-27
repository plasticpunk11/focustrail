import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/aspiration.dart';
import 'package:focustrail_flutter/domain/services/aspiration_engine.dart';

void main() {
  const AspirationEngine engine = AspirationEngine();

  Aspiration aspiration({
    AspirationKind kind = AspirationKind.place,
    String? targetDate,
    double? targetKm,
    int? targetFocusMinutes,
    double baselineKm = 0,
    double baselineFocusMinutes = 0,
    AspirationStatus status = AspirationStatus.active,
  }) => Aspiration(
    id: 'a',
    kind: kind,
    title: '测试',
    targetDate: targetDate,
    targetKm: targetKm,
    targetFocusMinutes: targetFocusMinutes,
    baselineKm: baselineKm,
    baselineFocusMinutes: baselineFocusMinutes,
    status: status,
    createdAt: '2026-01-01T00:00:00.000Z',
    updatedAt: '2026-01-01T00:00:00.000Z',
  );

  group('daysRemaining', () {
    test('跨年与闰年按本地日期差计算', () {
      expect(engine.daysRemaining(DateTime(2026, 12, 31), '2027-01-01'), 1);
      expect(engine.daysRemaining(DateTime(2028, 2, 28), '2028-03-01'), 2);
      expect(engine.daysRemaining(DateTime(2027, 2, 28), '2027-03-01'), 1);
    });

    test('当天返回 0，过去返回负数，非法/空返回 null', () {
      expect(engine.daysRemaining(DateTime(2026, 12, 28, 23), '2026-12-28'), 0);
      expect(engine.daysRemaining(DateTime(2026, 12, 29), '2026-12-28'), -1);
      expect(engine.daysRemaining(DateTime(2026, 12, 28), null), isNull);
      expect(engine.daysRemaining(DateTime(2026, 12, 28), 'bad'), isNull);
    });
  });

  group('基线增量', () {
    test('里程与专注分钟只算创建后的增量且不小于 0', () {
      final Aspiration a = aspiration(
        baselineKm: 100,
        baselineFocusMinutes: 600,
      );
      expect(engine.progressKm(a, 130.5), 30.5);
      expect(engine.progressKm(a, 80), 0);
      expect(engine.progressFocusMinutes(a, 750), 150);
      expect(engine.progressFocusMinutes(a, 300), 0);
    });

    test('里程达标 / 专注达标判定', () {
      final Aspiration km = aspiration(targetKm: 20, baselineKm: 100);
      expect(engine.isAchievedByKm(km, 119.9), isFalse);
      expect(engine.isAchievedByKm(km, 120), isTrue);
      final Aspiration focus = aspiration(
        targetFocusMinutes: 60,
        baselineFocusMinutes: 30,
      );
      expect(engine.isAchievedByFocus(focus, 89), isFalse);
      expect(engine.isAchievedByFocus(focus, 90), isTrue);
    });
  });

  group('shouldPromptAchievement', () {
    test('目标日到达 / 里程达标 / 专注达标触发提示', () {
      expect(
        engine.shouldPromptAchievement(
          aspiration(targetDate: '2026-12-28'),
          now: DateTime(2026, 12, 28),
          currentTotalKm: 0,
          currentTotalFocusMinutes: 0,
        ),
        isTrue,
      );
      expect(
        engine.shouldPromptAchievement(
          aspiration(targetKm: 10),
          now: DateTime(2026, 12, 1),
          currentTotalKm: 10,
          currentTotalFocusMinutes: 0,
        ),
        isTrue,
      );
      expect(
        engine.shouldPromptAchievement(
          aspiration(targetFocusMinutes: 30),
          now: DateTime(2026, 12, 1),
          currentTotalKm: 0,
          currentTotalFocusMinutes: 30,
        ),
        isTrue,
      );
    });

    test('未达标或已达成不重复提示', () {
      expect(
        engine.shouldPromptAchievement(
          aspiration(targetKm: 10),
          now: DateTime(2026, 12, 1),
          currentTotalKm: 9.9,
          currentTotalFocusMinutes: 0,
        ),
        isFalse,
      );
      expect(
        engine.shouldPromptAchievement(
          aspiration(targetKm: 10, status: AspirationStatus.achieved),
          now: DateTime(2026, 12, 1),
          currentTotalKm: 100,
          currentTotalFocusMinutes: 0,
        ),
        isFalse,
      );
    });
  });
}
