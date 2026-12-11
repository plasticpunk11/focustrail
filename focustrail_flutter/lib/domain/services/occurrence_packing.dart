import '../models/plan_occurrence.dart';

/// 吸附到 [step] 分钟网格（四舍五入）。
int snapMinute(int minute, {int step = 15}) {
  if (step <= 0) return minute;
  final int snapped = (minute / step).round() * step;
  return snapped.clamp(0, _minutesPerDay);
}

const int _minutesPerDay = 24 * 60;

/// 日程块在列中的落位。
class PackedOccurrence {
  const PackedOccurrence({
    required this.occurrence,
    required this.column,
    required this.columnCount,
  });

  final PlanOccurrence occurrence;
  final int column;
  final int columnCount;
}

/// 同一连通簇内的重叠集合。
class OverlapCluster {
  const OverlapCluster({required this.occurrences});

  final List<PlanOccurrence> occurrences;

  int get count => occurrences.length;
  bool get isOverlap => occurrences.length > 1;

  /// 主条目优先选未完成项，保证「待做」优先可见。
  PlanOccurrence get primary {
    for (final PlanOccurrence occurrence in occurrences) {
      if (!occurrence.isCompleted && !occurrence.isSkipped) return occurrence;
    }
    return occurrences.first;
  }
}

/// 空闲档期。
class FreeSlot {
  const FreeSlot({required this.startMinute, required this.endMinute});

  final int startMinute;
  final int endMinute;

  int get durationMinutes => endMinute - startMinute;
}

int _start(PlanOccurrence occurrence) => occurrence.startMinute ?? _minutesPerDay;

int _end(PlanOccurrence occurrence) =>
    (_start(occurrence) + occurrence.durationMinutes).clamp(0, _minutesPerDay);

bool _hasTime(PlanOccurrence occurrence) => occurrence.startMinute != null;

/// 区间图贪心分列：落在同一连通簇内的重叠块并排展示。
List<PackedOccurrence> packTimedOccurrences(
  List<PlanOccurrence> dayOccurrences,
) {
  final List<PlanOccurrence> timed = dayOccurrences
      .where(_hasTime)
      .toList(growable: false)
    ..sort(_compareIntervals);

  final List<PackedOccurrence> result = <PackedOccurrence>[];
  int index = 0;
  while (index < timed.length) {
    int clusterEnd = _end(timed[index]);
    int cursor = index + 1;
    while (cursor < timed.length && _start(timed[cursor]) < clusterEnd) {
      final int end = _end(timed[cursor]);
      if (end > clusterEnd) clusterEnd = end;
      cursor += 1;
    }
    final List<PlanOccurrence> cluster = timed.sublist(index, cursor);
    result.addAll(_packCluster(cluster));
    index = cursor;
  }
  return result;
}

/// 只返回重叠簇（按开始时间排序）。
List<OverlapCluster> clusterTimedOccurrences(
  List<PlanOccurrence> dayOccurrences,
) {
  final List<PlanOccurrence> timed = dayOccurrences
      .where(_hasTime)
      .toList(growable: false)
    ..sort(_compareIntervals);

  final List<OverlapCluster> clusters = <OverlapCluster>[];
  int index = 0;
  while (index < timed.length) {
    int clusterEnd = _end(timed[index]);
    int cursor = index + 1;
    while (cursor < timed.length && _start(timed[cursor]) < clusterEnd) {
      final int end = _end(timed[cursor]);
      if (end > clusterEnd) clusterEnd = end;
      cursor += 1;
    }
    clusters.add(OverlapCluster(occurrences: timed.sublist(index, cursor)));
    index = cursor;
  }
  return clusters;
}

List<PackedOccurrence> _packCluster(List<PlanOccurrence> cluster) {
  final List<int> columnEnds = <int>[];
  final List<int> columns = <int>[];
  for (final PlanOccurrence occurrence in cluster) {
    final int start = _start(occurrence);
    final int end = _end(occurrence);
    int column = columnEnds.indexWhere((int lastEnd) => lastEnd <= start);
    if (column == -1) {
      column = columnEnds.length;
      columnEnds.add(end);
    } else {
      columnEnds[column] = end;
    }
    columns.add(column);
  }
  final int columnCount = columnEnds.length;
  return <PackedOccurrence>[
    for (int i = 0; i < cluster.length; i += 1)
      PackedOccurrence(
        occurrence: cluster[i],
        column: columns[i],
        columnCount: columnCount,
      ),
  ];
}

int _compareIntervals(PlanOccurrence a, PlanOccurrence b) {
  final int byStart = _start(a).compareTo(_start(b));
  if (byStart != 0) return byStart;
  final int byEnd = _end(b).compareTo(_end(a));
  if (byEnd != 0) return byEnd;
  return a.occurrenceId.compareTo(b.occurrenceId);
}

/// 在 [minStartMinute, maxEndMinute] 内寻找可容纳 [desiredDurationMinutes] 的空档。
///
/// 传入今天的 [now] 时，从「当前时间向上取整到 15 分钟」与 [minStartMinute]
/// 的较大者开始寻找。
List<FreeSlot> findAvailableSlots({
  required List<PlanOccurrence> dayOccurrences,
  required int desiredDurationMinutes,
  int minStartMinute = 8 * 60,
  int maxEndMinute = 22 * 60 + 30,
  int limit = 6,
  DateTime? now,
}) {
  if (desiredDurationMinutes <= 0 || limit <= 0) return const <FreeSlot>[];

  int lowerBound = minStartMinute.clamp(0, _minutesPerDay);
  if (now != null) {
    final int nowMinute = now.hour * 60 + now.minute;
    final int roundedUp = ((nowMinute + 14) ~/ 15) * 15;
    if (roundedUp > lowerBound) lowerBound = roundedUp;
  }
  final int upperBound = maxEndMinute.clamp(0, _minutesPerDay);
  if (upperBound - lowerBound < desiredDurationMinutes) {
    return const <FreeSlot>[];
  }

  final List<(int, int)> busy = <(int, int)>[
    for (final PlanOccurrence occurrence in dayOccurrences)
      if (_hasTime(occurrence) && !occurrence.isSkipped)
        (_start(occurrence).clamp(0, _minutesPerDay), _end(occurrence)),
  ]..sort(((int, int) a, (int, int) b) => a.$1.compareTo(b.$1));

  final List<FreeSlot> slots = <FreeSlot>[];
  int cursor = lowerBound;
  for (final (int, int) interval in busy) {
    if (interval.$2 <= cursor) continue;
    if (interval.$1 >= upperBound) break;
    if (interval.$1 > cursor) {
      final int gapEnd = interval.$1.clamp(cursor, upperBound);
      if (gapEnd - cursor >= desiredDurationMinutes) {
        slots.add(FreeSlot(startMinute: cursor, endMinute: gapEnd));
        if (slots.length >= limit) return slots;
      }
    }
    if (interval.$2 > cursor) cursor = interval.$2;
    if (cursor >= upperBound) break;
  }
  if (upperBound - cursor >= desiredDurationMinutes) {
    slots.add(FreeSlot(startMinute: cursor, endMinute: upperBound));
  }
  return slots.length > limit ? slots.sublist(0, limit) : slots;
}
