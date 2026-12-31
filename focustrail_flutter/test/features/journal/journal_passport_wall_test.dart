import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/services/journal_achievement_defs.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/passport_tilt.dart';
import 'package:focustrail_flutter/features/journal/ui/passport/passport_wall.dart';

JournalAchievementEvaluation _eval(
  int index, {
  bool claimable = false,
  bool claimed = false,
}) {
  final JournalAchievementDefinition definition =
      kJournalAchievementDefinitions[index];
  return JournalAchievementEvaluation(
    id: definition.id,
    code: definition.code,
    current: claimable || claimed ? definition.target : 0,
    target: definition.target,
    unlocked: claimable || claimed,
    claimedAt: claimed ? DateTime(2026, 12, 16) : null,
  );
}

List<JournalAchievementEvaluation> _all({
  Set<int> claimable = const <int>{},
  Set<int> claimed = const <int>{},
}) => <JournalAchievementEvaluation>[
  for (int i = 0; i < kJournalAchievementDefinitions.length; i += 1)
    _eval(i, claimable: claimable.contains(i), claimed: claimed.contains(i)),
];

const double _g = 9.80665;

void main() {
  test('贴纸墙按定义顺序生成 24 枚且状态映射正确', () {
    final List<PassportWallItem> items = buildPassportWallItems(
      _all(claimable: <int>{4}, claimed: <int>{0, 5}),
    );
    expect(items, hasLength(24));
    expect(
      items.map((PassportWallItem i) => i.definition.id).toList(),
      kJournalAchievementDefinitions
          .map((JournalAchievementDefinition d) => d.id)
          .toList(),
    );
    expect(items[0].status, PassportStickerStatus.claimed);
    expect(items[4].status, PassportStickerStatus.claimable);
    expect(items[5].status, PassportStickerStatus.claimed);
    expect(items[1].status, PassportStickerStatus.locked);
    expect(items[1].evaluation.current, 0);
  });

  test('缺少评估记录时按未解锁补齐，不重不漏', () {
    final List<PassportWallItem> items = buildPassportWallItems(
      <JournalAchievementEvaluation>[_eval(0, claimable: true)],
    );
    expect(items, hasLength(24));
    expect(items.first.isClaimable, isTrue);
    expect(items.last.isLocked, isTrue);
    expect(items.last.evaluation.unlocked, isFalse);
  });

  test('领域分组与状态筛选：空分组不返回，分组计数按全量', () {
    final List<PassportWallItem> items = buildPassportWallItems(
      _all(claimable: <int>{4}, claimed: <int>{0, 5, 20}),
    );
    final List<PassportDomainGroup> all = groupPassportWallItems(
      items,
      PassportFilter.all,
    );
    expect(all, hasLength(4));
    expect(
      all.map((PassportDomainGroup g) => g.domain).toList(),
      kPassportDomainOrder,
    );
    expect(all.first.items, hasLength(7));
    expect(all.first.totalCount, 7);
    expect(all.first.claimedCount, 2);

    final List<PassportDomainGroup> claimable = groupPassportWallItems(
      items,
      PassportFilter.claimable,
    );
    expect(claimable, hasLength(1));
    expect(claimable.single.domain, JournalAchievementDomain.focus);
    expect(claimable.single.items.single.definition.id, 'ach-ninety-zen');
    expect(claimable.single.totalCount, 7);

    final List<PassportDomainGroup> claimed = groupPassportWallItems(
      items,
      PassportFilter.claimed,
    );
    expect(claimed.expand((PassportDomainGroup g) => g.items).length, 3);

    final List<PassportDomainGroup> locked = groupPassportWallItems(
      items,
      PassportFilter.locked,
    );
    expect(locked.expand((PassportDomainGroup g) => g.items).length, 20);
  });

  test('拼贴墙筛选保持定义顺序，并按 3 枚一组切块', () {
    final List<PassportWallItem> items = buildPassportWallItems(
      _all(claimable: <int>{4}, claimed: <int>{0, 5}),
    );
    expect(filterPassportWallItems(items, PassportFilter.all), hasLength(24));
    final List<PassportWallItem> claimable = filterPassportWallItems(
      items,
      PassportFilter.claimable,
    );
    expect(claimable.single.definition.id, 'ach-ninety-zen');
    final List<PassportWallItem> claimed = filterPassportWallItems(
      items,
      PassportFilter.claimed,
    );
    expect(
      claimed.map((PassportWallItem i) => i.definition.id).toList(),
      <String>['ach-first-step', 'ach-day-four-hours'],
    );

    final List<List<PassportWallItem>> blocks = groupPassportCollage(items);
    expect(blocks, hasLength(8));
    expect(blocks.first, hasLength(3));
    expect(blocks.last, hasLength(3));
    expect(
      groupPassportCollage(items.sublist(0, 7)).map((b) => b.length).toList(),
      <int>[3, 3, 1],
    );
  });

  group('PassportTiltCalculator', () {
    test('首帧作为基线，保持同一姿态时倾斜为 0 且 active', () {
      final PassportTiltCalculator calc = PassportTiltCalculator();
      final PassportTilt first = calc.add(const PassportAcceleration(0, _g, 0));
      expect(first.active, isTrue);
      expect(first.x, closeTo(0, 1e-9));
      expect(first.y, closeTo(0, 1e-9));
      final PassportTilt second = calc.add(
        const PassportAcceleration(0, _g, 0),
      );
      expect(second.x, closeTo(0, 1e-9));
      expect(second.y, closeTo(0, 1e-9));
    });

    test('右倾 22° 映射到 x≈+1，超过 22° 夹取到 1', () {
      final PassportTiltCalculator calc = PassportTiltCalculator();
      calc.add(const PassportAcceleration(0, _g, 0));
      const double rad22 = 22 * 3.141592653589793 / 180;
      final PassportTilt tilt22 = calc.add(
        PassportAcceleration(-_g * math.sin(rad22), _g * math.cos(rad22), 0),
      );
      expect(tilt22.x, closeTo(0.985, 0.01));
      expect(tilt22.x, lessThanOrEqualTo(1));

      final PassportTiltCalculator clampCalc = PassportTiltCalculator();
      clampCalc.add(const PassportAcceleration(0, _g, 0));
      const double rad60 = 60 * 3.141592653589793 / 180;
      final PassportTilt tilt60 = clampCalc.add(
        PassportAcceleration(-_g * math.sin(rad60), _g * math.cos(rad60), 0),
      );
      expect(tilt60.x, 1.0);
    });

    test('顶部远离 22° 时 y 为负；零重力采样不激活', () {
      final PassportTiltCalculator calc = PassportTiltCalculator();
      calc.add(const PassportAcceleration(0, _g, 0));
      const double rad22 = 22 * 3.141592653589793 / 180;
      final PassportTilt tilt = calc.add(
        PassportAcceleration(0, _g * math.cos(rad22), _g * math.sin(rad22)),
      );
      expect(tilt.y, closeTo(-0.985, 0.01));
      expect(tilt.x, closeTo(0, 1e-9));

      expect(calc.add(const PassportAcceleration(0, 0, 0)), PassportTilt.zero);
    });

    test('基线缓慢回正：持续偏移后 delta 逐步衰减', () {
      final PassportTiltCalculator calc = PassportTiltCalculator();
      calc.add(const PassportAcceleration(0, _g, 0));
      const double rad22 = 22 * 3.141592653589793 / 180;
      final PassportAcceleration right = PassportAcceleration(
        -_g * math.sin(rad22),
        _g * math.cos(rad22),
        0,
      );
      final double first = calc.add(right).x;
      double last = first;
      for (int i = 0; i < 40; i += 1) {
        last = calc.add(right).x;
      }
      expect(last, lessThan(first));
      expect(last, greaterThan(0));
    });
  });

  group('PassportTiltSensor', () {
    test('多个订阅共享同一数据源，最后一个释放后断开并归零', () async {
      final StreamController<PassportAcceleration> controller =
          StreamController<PassportAcceleration>();
      addTearDown(controller.close);
      int subscriptions = 0;
      final PassportTiltSensor sensor = PassportTiltSensor(
        source: () {
          subscriptions += 1;
          return controller.stream;
        },
      );

      sensor.retain();
      sensor.retain();
      expect(subscriptions, 1);
      // 第一帧作为基线，持续输入偏移后产生倾斜。
      controller.add(const PassportAcceleration(0, _g, 0));
      controller.add(const PassportAcceleration(-_g * 0.375, _g * 0.927, 0));
      await Future<void>.delayed(Duration.zero);
      expect(sensor.tilt.value.active, isTrue);
      expect(sensor.tilt.value.x, greaterThan(0));

      sensor.release();
      expect(sensor.tilt.value.active, isTrue);
      sensor.release();
      expect(sensor.tilt.value, PassportTilt.zero);
      expect(controller.hasListener, isFalse);
    });

    test('重复释放是安全的', () {
      final PassportTiltSensor sensor = PassportTiltSensor(
        source: () => const Stream<PassportAcceleration>.empty(),
      );
      sensor.release();
      sensor.release();
      expect(sensor.tilt.value, PassportTilt.zero);
    });
  });
}
