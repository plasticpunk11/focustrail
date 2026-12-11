import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/plan_occurrence.dart';
import 'package:focustrail_flutter/domain/services/timeline_layout.dart';

PlanOccurrence occurrence(int startMinute, int durationMinutes) =>
    PlanOccurrence(
      item: PlanItem(
        id: 'i$startMinute',
        startDate: '2026-12-08',
        startMinute: startMinute,
        durationMinutes: durationMinutes,
        createdAt: '2026-12-01T00:00:00.000Z',
      ),
      originalDate: DateTime(2026, 12, 8),
      date: DateTime(2026, 12, 8),
    );

void main() {
  test('完整模式展示 24 个小时段，总高 24 × 64', () {
    final TimelineLayout layout = buildTimelineLayout(
      occurrences: const <PlanOccurrence>[],
      collapseEmpty: false,
      expandedHours: const <int>{},
    );
    expect(layout.segments, hasLength(24));
    expect(layout.totalHeight, 24 * kHourHeight);
    expect(layout.segments.first.startMinute, 0);
    expect(layout.segments.last.endMinute, 1440);
  });

  test('连续空白 ≥2 小时折叠为 40px 条，有安排的时段始终展开', () {
    final TimelineLayout layout = buildTimelineLayout(
      occurrences: <PlanOccurrence>[occurrence(10 * 60, 60)],
      collapseEmpty: true,
      expandedHours: const <int>{},
    );
    final List<TimelineSegment> segments = layout.segments;
    expect(segments, hasLength(3));
    expect(segments[0].kind, TimelineSegmentKind.collapsed);
    expect(segments[0].startMinute, 0);
    expect(segments[0].endMinute, 10 * 60);
    expect(segments[0].height, kCollapsedHeight);
    expect(segments[1].kind, TimelineSegmentKind.hour);
    expect(segments[1].startMinute, 10 * 60);
    expect(segments[2].kind, TimelineSegmentKind.collapsed);
    expect(segments[2].startMinute, 11 * 60);
    expect(segments[2].endMinute, 24 * 60);
    expect(
      layout.totalHeight,
      kCollapsedHeight + kHourHeight + kCollapsedHeight,
    );
  });

  test('不足 2 小时的空白不折叠', () {
    final TimelineLayout layout = buildTimelineLayout(
      occurrences: <PlanOccurrence>[
        occurrence(9 * 60, 60),
        occurrence(11 * 60, 60),
      ],
      collapseEmpty: true,
      expandedHours: const <int>{},
    );
    final TimelineSegment hour10 = layout.segments
        .where((TimelineSegment s) => s.startMinute == 10 * 60)
        .single;
    expect(hour10.kind, TimelineSegmentKind.hour);
    expect(hour10.height, kHourHeight);
  });

  test('minute → px → minute 往返稳定', () {
    final TimelineLayout layout = buildTimelineLayout(
      occurrences: <PlanOccurrence>[occurrence(10 * 60, 60)],
      collapseEmpty: true,
      expandedHours: const <int>{},
    );
    for (final int minute in <int>[0, 8 * 60, 10 * 60, 10 * 60 + 30, 23 * 60]) {
      final double px = layout.minuteToPx(minute);
      expect(layout.pxToMinute(px), minute, reason: 'minute=$minute');
    }
  });

  test('块边界在 00:00 与 24:00 不被裁剪', () {
    final TimelineLayout layout = buildTimelineLayout(
      occurrences: const <PlanOccurrence>[],
      collapseEmpty: false,
      expandedHours: const <int>{},
    );
    final TimelineBounds first = layout.blockBounds(0, 60);
    final TimelineBounds last = layout.blockBounds(23 * 60, 60);
    expect(first.top, 0);
    expect(first.height, kHourHeight);
    expect(last.bottom, layout.totalHeight);
  });
}
