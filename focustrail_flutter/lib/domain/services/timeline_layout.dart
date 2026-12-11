import '../models/plan_occurrence.dart';

/// 每天一小格（1 小时）的高度。
const double kHourHeight = 64;

/// 折叠空白段的固定高度。
const double kCollapsedHeight = 40;

/// 一天的总分钟数。
const int kMinutesPerDay = 24 * 60;

/// 15 分钟对应的像素高度。
const double kQuarterHourHeight = kHourHeight / 4;

/// 连续空白达到该时长才折叠。
const int kCollapseThresholdMinutes = 120;

enum TimelineSegmentKind { hour, collapsed }

/// 时间轴的一段：普通小时段或折叠空白段。
class TimelineSegment {
  const TimelineSegment({
    required this.kind,
    required this.startMinute,
    required this.endMinute,
    required this.top,
    required this.height,
  });

  final TimelineSegmentKind kind;
  final int startMinute;
  final int endMinute;
  final double top;
  final double height;

  bool get isCollapsed => kind == TimelineSegmentKind.collapsed;

  int get startHour => startMinute ~/ 60;
  int get endHour => endMinute ~/ 60;
}

/// 块在时间轴上的纵向位置（不依赖 Flutter，宽度由调用方决定）。
class TimelineBounds {
  const TimelineBounds({required this.top, required this.height});

  final double top;
  final double height;

  double get bottom => top + height;
}

/// 24 小时分段线性布局与像素换算。
class TimelineLayout {
  const TimelineLayout({required this.segments, required this.totalHeight});

  final List<TimelineSegment> segments;
  final double totalHeight;

  /// 分钟 → 像素（顶部相对时间轴起点）。
  double minuteToPx(int minute) {
    final int clamped = minute.clamp(0, kMinutesPerDay);
    if (clamped >= kMinutesPerDay) return totalHeight;
    for (final TimelineSegment segment in segments) {
      if (clamped < segment.endMinute) {
        final int span = segment.endMinute - segment.startMinute;
        final double ratio = span <= 0
            ? 0
            : (clamped - segment.startMinute) / span;
        return segment.top + ratio * segment.height;
      }
    }
    return totalHeight;
  }

  /// 像素 → 分钟（四舍五入）。
  int pxToMinute(double px) {
    if (px <= 0) return 0;
    if (px >= totalHeight) return kMinutesPerDay;
    for (final TimelineSegment segment in segments) {
      if (px < segment.top + segment.height) {
        final double ratio = segment.height <= 0
            ? 0
            : (px - segment.top) / segment.height;
        final int span = segment.endMinute - segment.startMinute;
        return (segment.startMinute + ratio * span).round().clamp(
          0,
          kMinutesPerDay,
        );
      }
    }
    return kMinutesPerDay;
  }

  /// 时间块的纵向矩形。
  TimelineBounds blockBounds(int startMinute, int durationMinutes) {
    final int start = startMinute.clamp(0, kMinutesPerDay);
    final int end = (startMinute + durationMinutes).clamp(0, kMinutesPerDay);
    final double top = minuteToPx(start);
    return TimelineBounds(top: top, height: minuteToPx(end) - top);
  }

  TimelineSegment? segmentAt(int minute) {
    for (final TimelineSegment segment in segments) {
      if (minute >= segment.startMinute && minute < segment.endMinute) {
        return segment;
      }
    }
    return null;
  }
}

/// 构建折叠布局。
///
/// [collapseEmpty] 为 false 时完整展示 00:00–24:00；
/// [expandedHours] 中的小时即使空白也保持展开。
TimelineLayout buildTimelineLayout({
  required List<PlanOccurrence> occurrences,
  required bool collapseEmpty,
  required Set<int> expandedHours,
}) {
  // 占用按「整条时间轴」求，而不是按列：三日/周视图各列共享同一根纵轴
  // 与滚动位置，若按列折叠，同一小时在 A 列折叠、B 列展开会错位。
  // 这里的「全局占用」是刻意设计（A3-schedule-06 的结论：不加列参数）。
  final List<bool> occupied = List<bool>.filled(kMinutesPerDay, false);
  for (final PlanOccurrence occurrence in occurrences) {
    final int? start = occurrence.startMinute;
    if (start == null) continue;
    final int from = start.clamp(0, kMinutesPerDay);
    final int to = (start + occurrence.durationMinutes).clamp(
      0,
      kMinutesPerDay,
    );
    for (int minute = from; minute < to; minute += 1) {
      occupied[minute] = true;
    }
  }

  final List<bool> emptyHour = List<bool>.generate(24, (int hour) {
    final int from = hour * 60;
    for (int minute = from; minute < from + 60; minute += 1) {
      if (occupied[minute]) return false;
    }
    return true;
  });

  final List<TimelineSegment> segments = <TimelineSegment>[];
  double top = 0;

  void addHour(int hour) {
    segments.add(
      TimelineSegment(
        kind: TimelineSegmentKind.hour,
        startMinute: hour * 60,
        endMinute: (hour + 1) * 60,
        top: top,
        height: kHourHeight,
      ),
    );
    top += kHourHeight;
  }

  void addCollapsed(int startHour, int endHour) {
    segments.add(
      TimelineSegment(
        kind: TimelineSegmentKind.collapsed,
        startMinute: startHour * 60,
        endMinute: endHour * 60,
        top: top,
        height: kCollapsedHeight,
      ),
    );
    top += kCollapsedHeight;
  }

  if (!collapseEmpty) {
    for (int hour = 0; hour < 24; hour += 1) {
      addHour(hour);
    }
    return TimelineLayout(segments: segments, totalHeight: top);
  }

  int hour = 0;
  while (hour < 24) {
    if (!emptyHour[hour] || expandedHours.contains(hour)) {
      addHour(hour);
      hour += 1;
      continue;
    }
    int end = hour;
    while (end < 24 && emptyHour[end] && !expandedHours.contains(end)) {
      end += 1;
    }
    if ((end - hour) * 60 >= kCollapseThresholdMinutes) {
      addCollapsed(hour, end);
    } else {
      for (int h = hour; h < end; h += 1) {
        addHour(h);
      }
    }
    hour = end;
  }

  return TimelineLayout(segments: segments, totalHeight: top);
}
