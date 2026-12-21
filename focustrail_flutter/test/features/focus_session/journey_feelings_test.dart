import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/narrative.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/focus_session_journey.dart';

void main() {
  NarrativeSegment seg(String place, String weather, String sensory) =>
      NarrativeSegment(
        placeLabel: place,
        weatherPool: <String>[weather],
        journalTitles: const <String>[],
        sensoryDetails: <String>[sensory],
        reflectionHooks: const <String>[],
        photoCaptions: const <String>[],
      );

  List<NarrativeSegment> segments() => <NarrativeSegment>[
    seg('措玉村藏南晨霜路', '藏南微霜', '草坡上挂着一层薄霜。'),
    seg('白玛林措蓝绿圣湖', '圣湖晴朗', '白玛林措骤然铺满山坳。'),
    seg('过拉卡日 5060m 垭口', '高寒烈风', '两侧是刀削般的岩壁。'),
    seg('折公三措星夜圣湖', '极静星夜', '三座冰湖平如黑曜石。'),
  ];

  final DateTime t = DateTime(2026, 12, 21, 14, 30);

  test('seed 后未跨段不触发', () {
    final JourneyFeelings j = JourneyFeelings(segments: segments());
    j.seed(0, 100000);
    expect(j.detect(walkedMeters: 1000, totalMeters: 100000, now: t), isNull);
    expect(j.entries, isEmpty);
  });

  test('跨越 25% 段界触发一次，短地名取空格前部分', () {
    final JourneyFeelings j = JourneyFeelings(segments: segments());
    j.seed(0, 100000);
    final JourneyEntry? first = j.detect(
      walkedMeters: 26000,
      totalMeters: 100000,
      now: t,
    );
    expect(first, isNotNull);
    expect(first!.weather, '圣湖晴朗');
    expect(first.place, '白玛林措蓝绿圣湖'); // 无空格，原样
    expect(first.timeLabel, '14:30');

    // 同一段内反复调用不再触发。
    expect(j.detect(walkedMeters: 30000, totalMeters: 100000, now: t), isNull);
    expect(j.entries.length, 1);
  });

  test('跨到 55% 段界：全称地名截断为短名', () {
    final JourneyFeelings j = JourneyFeelings(segments: segments());
    j.seed(50000, 100000);
    final JourneyEntry? entry = j.detect(
      walkedMeters: 56000,
      totalMeters: 100000,
      now: t,
    );
    expect(entry, isNotNull);
    expect(entry!.weather, '高寒烈风');
    expect(entry.place, '过拉卡日'); // 「过拉卡日 5060m 垭口」→ 短名
    expect(entry.feeling, '两侧是刀削般的岩壁。');
  });

  test('日志按时间线累积，条目不可外部修改', () {
    final JourneyFeelings j = JourneyFeelings(segments: segments());
    j.seed(0, 100000);
    j.detect(walkedMeters: 26000, totalMeters: 100000, now: t);
    j.detect(walkedMeters: 56000, totalMeters: 100000, now: t);
    expect(j.entries.length, 2);
    expect(j.entries.map((JourneyEntry e) => e.weather).toList(), <String>[
      '圣湖晴朗',
      '高寒烈风',
    ]);
    expect(() => j.entries.add(j.entries.first), throwsUnsupportedError);
  });
}
