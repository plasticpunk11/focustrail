import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/focus_tag.dart';
import '../../../../domain/models/plan_occurrence.dart';
import '../../../../domain/models/schedule_date.dart';
import '../../../../domain/services/occurrence_packing.dart';
import '../../../../domain/services/timeline_layout.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/schedule_view_controller.dart';
import '../schedule_l10n.dart';
import '../theme/schedule_palette.dart';
import 'schedule_block_tile.dart';

/// 时间网格：轴 + 1/3/7 天列 + 折叠空白段 + 现在线 + 就地空档 + 拖拽调时。
class ScheduleGrid extends StatefulWidget {
  const ScheduleGrid({
    super.key,
    required this.dates,
    required this.occurrences,
    required this.tags,
    required this.layout,
    required this.now,
    required this.onTapOccurrence,
    required this.onToggleComplete,
    required this.onExpandSegment,
    required this.onMoveOccurrence,
    required this.onResizeOccurrence,
    required this.onCreateAt,
    required this.onTapCluster,
    this.onOpenFlexibleDate,
    this.isDayMode = false,
  });

  final List<DateTime> dates;
  final List<PlanOccurrence> occurrences;
  final Map<String, FocusTag> tags;
  final TimelineLayout layout;
  final DateTime now;
  final ValueChanged<PlanOccurrence> onTapOccurrence;
  final ValueChanged<PlanOccurrence> onToggleComplete;
  final ValueChanged<TimelineSegment> onExpandSegment;
  final void Function(PlanOccurrence occurrence, DateTime date, int startMinute)
  onMoveOccurrence;
  final void Function(PlanOccurrence occurrence, int durationMinutes)
  onResizeOccurrence;
  final void Function(DateTime date, int startMinute) onCreateAt;
  final ValueChanged<List<PlanOccurrence>> onTapCluster;

  /// 打开某天的弹性待办抽屉（空档卡上的「弹性 N」）。
  final ValueChanged<DateTime>? onOpenFlexibleDate;
  final bool isDayMode;

  @override
  State<ScheduleGrid> createState() => _ScheduleGridState();
}

enum _DragMode { move, resize }

/// 短于该时长的空档不画就地空档卡，避免密集小缝变成噪音。
const int _kGapMinMinutes = 30;

/// 空白格点按产生的 1 小时幽灵槽。
class _GhostSlot {
  const _GhostSlot({required this.date, required this.startMinute});

  final DateTime date;
  final int startMinute;
}

class _Drag {
  const _Drag({
    required this.occurrence,
    required this.mode,
    required this.date,
    required this.startMinute,
    required this.durationMinutes,
    required this.grabOffsetMinutes,
    this.hasMoved = false,
  });

  final PlanOccurrence occurrence;
  final _DragMode mode;
  final DateTime date;
  final int startMinute;
  final int durationMinutes;
  final int grabOffsetMinutes;
  final bool hasMoved;

  _Drag copyWith({
    DateTime? date,
    int? startMinute,
    int? durationMinutes,
    bool? hasMoved,
  }) => _Drag(
    occurrence: occurrence,
    mode: mode,
    date: date ?? this.date,
    startMinute: startMinute ?? this.startMinute,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    grabOffsetMinutes: grabOffsetMinutes,
    hasMoved: hasMoved ?? this.hasMoved,
  );
}

class _ScheduleGridState extends State<ScheduleGrid> {
  final GlobalKey _canvasKey = GlobalKey();
  final ScrollController _vertical = ScrollController();
  _Drag? _drag;
  _GhostSlot? _ghost;
  Offset _dragOrigin = Offset.zero;
  DateTime? _lastDragEndAt;
  bool _didAutoScroll = false;

  bool get _dragging => _drag != null;

  @override
  void didUpdateWidget(ScheduleGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    final _GhostSlot? ghost = _ghost;
    if (ghost != null &&
        !widget.dates.any((DateTime date) => isSameDate(date, ghost.date))) {
      _ghost = null;
    }
    if (oldWidget.dates.isEmpty ||
        !isSameDate(oldWidget.dates.first, widget.dates.first) ||
        oldWidget.dates.length != widget.dates.length) {
      _didAutoScroll = false;
    }
  }

  @override
  void dispose() {
    _vertical.dispose();
    super.dispose();
  }

  /// 首帧后把「现在」推到视口上方 42%：一进页面就看到当下与下一件。
  void _scrollToNow() {
    if (!mounted || !_vertical.hasClients) return;
    final int nowMinute = widget.now.hour * 60 + widget.now.minute;
    if (!widget.dates.any((DateTime date) => isSameDate(date, widget.now))) {
      return;
    }
    if (widget.layout.segmentAt(nowMinute)?.isCollapsed ?? true) return;
    final ScrollPosition position = _vertical.position;
    final double target =
        widget.layout.minuteToPx(nowMinute) + (widget.isDayMode ? 0 : 48) + 4;
    final double offset = (target - position.viewportDimension * 0.42).clamp(
      0,
      position.maxScrollExtent,
    );
    if (!offset.isFinite || offset <= 0) return;
    _vertical.jumpTo(offset);
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<DateTime> dates = widget.dates;
    final TimelineLayout layout = widget.layout;
    final DateTime now = widget.now;
    final bool isDayMode = widget.isDayMode;
    final bool showHeader = !isDayMode;
    final double headerHeight = showHeader ? 48 : 0;
    final double axisWidth = isDayMode ? 44 : (dates.length <= 3 ? 40 : 38);
    final double minColumnWidth = isDayMode ? 0 : (dates.length <= 3 ? 0 : 132);
    final int nowMinute = now.hour * 60 + now.minute;

    final Map<String, List<PlanOccurrence>> byDate =
        <String, List<PlanOccurrence>>{
          for (final DateTime date in dates) dateKey(date): <PlanOccurrence>[],
        };
    for (final PlanOccurrence occurrence in widget.occurrences) {
      byDate[dateKey(occurrence.date)]?.add(occurrence);
    }

    final Map<String, int> clusterCounts = <String, int>{};
    for (final DateTime date in dates) {
      for (final OverlapCluster cluster in clusterTimedOccurrences(
        byDate[dateKey(date)] ?? const <PlanOccurrence>[],
      )) {
        if (cluster.count > 1) {
          for (final PlanOccurrence occurrence in cluster.occurrences) {
            clusterCounts[occurrence.occurrenceId] = cluster.count;
          }
        }
      }
    }

    if (!_didAutoScroll) {
      _didAutoScroll = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToNow());
    }

    return SingleChildScrollView(
      controller: _vertical,
      physics: _dragging
          ? const NeverScrollableScrollPhysics()
          : const ClampingScrollPhysics(),
      padding: EdgeInsets.only(bottom: tokens.isDark ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: axisWidth,
                  child: Column(
                    children: <Widget>[
                      if (showHeader)
                        SizedBox(
                          height: headerHeight,
                          child: Align(
                            alignment: Alignment.center,
                            child: Text(
                              l10n.scheduleGridTimeAxis,
                              style: AppTextStyles.sans(
                                size: 10,
                                weight: FontWeight.w500,
                                color: tokens.inkMuted,
                              ),
                            ),
                          ),
                        ),
                      _Axis(
                        layout: layout,
                        tokens: tokens,
                        nowMinute: nowMinute,
                        isTodayVisible: _isTodayVisible,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final double contentWidth = math.max(
                            constraints.maxWidth,
                            dates.length * minColumnWidth,
                          );
                          final double columnWidth =
                              contentWidth / dates.length;
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: _dragging
                                ? const NeverScrollableScrollPhysics()
                                : const ClampingScrollPhysics(),
                            child: SizedBox(
                              width: contentWidth,
                              child: Column(
                                children: <Widget>[
                                  if (showHeader)
                                    SizedBox(
                                      height: headerHeight,
                                      child: Row(
                                        children: <Widget>[
                                          for (final DateTime date in dates)
                                            SizedBox(
                                              width: columnWidth,
                                              child: _DateHeaderCell(
                                                date: date,
                                                isToday: isSameDate(date, now),
                                                occurrences:
                                                    byDate[dateKey(date)] ??
                                                    const <PlanOccurrence>[],
                                                dense: dates.length >= 3,
                                                tokens: tokens,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  SizedBox(
                                    key: _canvasKey,
                                    height: layout.totalHeight,
                                    child: Stack(
                                      children: <Widget>[
                                        Positioned.fill(
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTapUp: (TapUpDetails details) =>
                                                _onCanvasTap(
                                                  details.localPosition,
                                                ),
                                            child: CustomPaint(
                                              painter: _GridPainter(
                                                layout: layout,
                                                tokens: tokens,
                                                columnCount: dates.length,
                                              ),
                                            ),
                                          ),
                                        ),
                                        for (final TimelineSegment segment
                                            in layout.segments)
                                          if (segment.isCollapsed)
                                            Positioned(
                                              left: 2,
                                              right: 2,
                                              top: segment.top,
                                              height: segment.height,
                                              child: _CollapsedBar(
                                                segment: segment,
                                                tokens: tokens,
                                                alignStart: dates.length > 1,
                                                nowMinute:
                                                    _isTodayVisible &&
                                                        nowMinute >=
                                                            segment
                                                                .startMinute &&
                                                        nowMinute <
                                                            segment.endMinute
                                                    ? nowMinute
                                                    : null,
                                                onTap: () => widget
                                                    .onExpandSegment(segment),
                                              ),
                                            ),
                                        if (isDayMode && dates.isNotEmpty)
                                          ..._gapCards(
                                            byDate[dateKey(dates.first)] ??
                                                const <PlanOccurrence>[],
                                            date: dates.first,
                                            left: 0,
                                            width: columnWidth,
                                          ),
                                        for (
                                          int index = 0;
                                          index < dates.length;
                                          index += 1
                                        )
                                          ..._dayBlocks(
                                            byDate[dateKey(dates[index])] ??
                                                const <PlanOccurrence>[],
                                            left: index * columnWidth,
                                            width: columnWidth,
                                            clusterCounts: clusterCounts,
                                            nowMinute: nowMinute,
                                          ),
                                        if (_isTodayVisible &&
                                            layout
                                                    .segmentAt(nowMinute)
                                                    ?.isCollapsed ==
                                                false)
                                          _NowLine(
                                            top: layout.minuteToPx(nowMinute),
                                          ),
                                        ?_buildGhost(tokens),
                                        ?_buildGhostSlot(tokens),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool get _isTodayVisible =>
      widget.dates.any((DateTime date) => isSameDate(date, widget.now));

  String _tagNameOf(PlanOccurrence occurrence) {
    final FocusTag? tag = widget.tags[occurrence.tagId];
    return occurrence.titleFor(
      tag?.name,
      fallback: AppLocalizations.of(context).scheduleUntitled,
    );
  }

  TagColorKey _colorOf(PlanOccurrence occurrence) =>
      widget.tags[occurrence.tagId]?.colorKey ?? TagColorKey.obsidian;

  /// 就地空档：30 分钟以上、且没被折叠的空白画成可点的虚线卡。
  ///
  /// 空白不再是「没有内容」，而是「可以排一件事」的位置；弹性待办的数量
  /// 挂在空档上，取代原来那张永远滚不到的底部空态卡。
  List<Widget> _gapCards(
    List<PlanOccurrence> dayOccurrences, {
    required DateTime date,
    required double left,
    required double width,
  }) {
    final DesignTokens tokens = context.tokens;
    final List<PlanOccurrence> timed =
        dayOccurrences
            .where(
              (PlanOccurrence occurrence) =>
                  occurrence.hasTime && !occurrence.isSkipped,
            )
            .toList()
          ..sort(
            (PlanOccurrence a, PlanOccurrence b) =>
                a.startMinute!.compareTo(b.startMinute!),
          );
    final int flexCount = dayOccurrences
        .where(
          (PlanOccurrence occurrence) =>
              occurrence.isFlexible &&
              !occurrence.isSkipped &&
              !occurrence.isCompleted,
        )
        .length;

    final List<({int start, int end})> gaps = <({int start, int end})>[];
    int cursor = 0;
    for (final PlanOccurrence occurrence in timed) {
      final int start = occurrence.startMinute!.clamp(0, kMinutesPerDay);
      final int end = (occurrence.startMinute! + occurrence.durationMinutes)
          .clamp(0, kMinutesPerDay);
      if (start - cursor >= _kGapMinMinutes) {
        gaps.add((start: cursor, end: start));
      }
      cursor = math.max(cursor, end);
    }
    if (kMinutesPerDay - cursor >= _kGapMinMinutes) {
      gaps.add((start: cursor, end: kMinutesPerDay));
    }

    final List<Widget> widgets = <Widget>[];
    for (final ({int start, int end}) gap in gaps) {
      if (!_isExpandedRange(gap.start, gap.end)) continue;
      final TimelineBounds bounds = widget.layout.blockBounds(
        gap.start,
        gap.end - gap.start,
      );
      if (bounds.height < 34) continue;
      widgets.add(
        Positioned(
          left: left + 4,
          top: bounds.top + 1,
          width: math.max(24, width - 8),
          height: bounds.height - 2,
          child: _GapCard(
            startMinute: gap.start,
            endMinute: gap.end,
            flexCount: flexCount,
            tokens: tokens,
            onCreate: () => widget.onCreateAt(date, gap.start),
            onOpenFlexible: flexCount == 0 || widget.onOpenFlexibleDate == null
                ? null
                : () => widget.onOpenFlexibleDate!(date),
          ),
        ),
      );
    }
    return widgets;
  }

  /// 空档两端都落在展开的小时段里才画，折叠段自己已经有展开入口。
  bool _isExpandedRange(int start, int end) {
    for (final TimelineSegment segment in widget.layout.segments) {
      if (segment.endMinute <= start || segment.startMinute >= end) continue;
      if (segment.isCollapsed) return false;
    }
    return true;
  }

  bool get _recentlyDragged {
    final DateTime? last = _lastDragEndAt;
    return last != null &&
        DateTime.now().difference(last) < const Duration(milliseconds: 320);
  }

  List<Widget> _dayBlocks(
    List<PlanOccurrence> dayOccurrences, {
    required double left,
    required double width,
    required Map<String, int> clusterCounts,
    required int nowMinute,
  }) {
    if (widget.dates.length == 1) {
      return _blocksFor(
        dayOccurrences,
        left: left,
        width: width,
        clusterCounts: clusterCounts,
        nowMinute: nowMinute,
      );
    }
    // 三日 / 周：窄列放不下并排细条，重叠退化为整宽集群卡 + N。
    final List<Widget> widgets = <Widget>[];
    final DesignTokens tokens = context.tokens;
    for (final OverlapCluster cluster in clusterTimedOccurrences(
      dayOccurrences,
    )) {
      if (!cluster.isOverlap) {
        widgets.addAll(
          _blocksFor(
            <PlanOccurrence>[cluster.primary],
            left: left,
            width: width,
            clusterCounts: clusterCounts,
            nowMinute: nowMinute,
          ),
        );
        continue;
      }
      final int start = cluster.occurrences
          .map((PlanOccurrence occurrence) => occurrence.startMinute ?? 0)
          .reduce(math.min);
      final int end = cluster.occurrences
          .map(
            (PlanOccurrence occurrence) =>
                (occurrence.startMinute ?? 0) + occurrence.durationMinutes,
          )
          .reduce(math.max);
      final TimelineBounds bounds = widget.layout.blockBounds(
        start,
        end - start,
      );
      final String time = minuteRangeLabel(
        AppLocalizations.of(context),
        start,
        end - start,
      );
      widgets.add(
        Positioned(
          left: left + 4,
          top: bounds.top + 1,
          width: math.max(24, width - 8),
          height: math.max(44, bounds.height - 2),
          child: _ClusterCard(
            primary: cluster.primary,
            count: cluster.count,
            tagName: _tagNameOf(cluster.primary),
            colorKey: _colorOf(cluster.primary),
            time: time,
            tokens: tokens,
            onTap: () => widget.onTapCluster(cluster.occurrences),
          ),
        ),
      );
    }
    return widgets;
  }

  List<Widget> _blocksFor(
    List<PlanOccurrence> dayOccurrences, {
    required double left,
    required double width,
    required Map<String, int> clusterCounts,
    required int nowMinute,
  }) {
    final DesignTokens tokens = context.tokens;
    final List<Widget> widgets = <Widget>[];
    final List<PackedOccurrence> packed = packTimedOccurrences(dayOccurrences);
    final _Drag? drag = _drag;

    for (final PackedOccurrence item in packed) {
      final PlanOccurrence occurrence = item.occurrence;
      final bool isSource =
          drag != null &&
          drag.hasMoved &&
          drag.occurrence.occurrenceId == occurrence.occurrenceId;
      final bool hideSource = isSource && drag.mode == _DragMode.move;
      final int start = occurrence.startMinute!;
      final int? previewDuration = isSource && drag.mode == _DragMode.resize
          ? drag.durationMinutes
          : null;
      final TimelineBounds bounds = widget.layout.blockBounds(
        start,
        previewDuration ?? occurrence.durationMinutes,
      );
      final double innerWidth = math.max(4, width - 8);
      final double columnWidth = innerWidth / item.columnCount;
      final double blockLeft = left + 4 + item.column * columnWidth + 1;
      final double blockWidth = math.max(4, columnWidth - 2);
      final double blockHeight = math.max(44, bounds.height - 2);
      final bool compact =
          item.columnCount >= 3 || blockWidth < 92 || blockHeight < 40;
      final int startMinute = occurrence.startMinute!;
      final bool isOngoing =
          !occurrence.isCompleted &&
          isSameDate(occurrence.date, widget.now) &&
          startMinute <= nowMinute &&
          nowMinute < startMinute + occurrence.durationMinutes;
      final int remaining =
          startMinute + occurrence.durationMinutes - nowMinute;

      widgets.add(
        Positioned(
          left: blockLeft,
          top: bounds.top + 1,
          width: blockWidth,
          height: blockHeight,
          child: RepaintBoundary(
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: Opacity(
                    opacity: hideSource ? 0 : 1,
                    child: RawGestureDetector(
                      behavior: HitTestBehavior.opaque,
                      gestures: <Type, GestureRecognizerFactory>{
                        LongPressGestureRecognizer:
                            GestureRecognizerFactoryWithHandlers<
                              LongPressGestureRecognizer
                            >(
                              () => LongPressGestureRecognizer(
                                duration: const Duration(milliseconds: 260),
                              ),
                              (LongPressGestureRecognizer instance) {
                                instance.onLongPressStart =
                                    (LongPressStartDetails details) =>
                                        _startMove(
                                          occurrence,
                                          details.globalPosition,
                                        );
                                instance.onLongPressMoveUpdate =
                                    (LongPressMoveUpdateDetails details) =>
                                        _updateDrag(details.globalPosition);
                                instance.onLongPressEnd =
                                    (LongPressEndDetails _) => _endDrag();
                                instance.onLongPressCancel = _cancelDrag;
                              },
                            ),
                      },
                      child: ScheduleBlockTile(
                        occurrence: occurrence,
                        tagName: _tagNameOf(occurrence),
                        colorKey: _colorOf(occurrence),
                        compact: compact,
                        overlapCount:
                            clusterCounts[occurrence.occurrenceId] ?? 1,
                        previewDurationMinutes: previewDuration,
                        isOngoing: isOngoing,
                        remainingMinutes: remaining,
                        showNotes: blockHeight >= 84,
                        onTap: () {
                          if (_recentlyDragged) return;
                          if (_ghost != null) setState(() => _ghost = null);
                          widget.onTapOccurrence(occurrence);
                        },
                        onToggleComplete: () =>
                            widget.onToggleComplete(occurrence),
                      ),
                    ),
                  ),
                ),
                if (blockHeight >= 56)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 14,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onVerticalDragStart: (DragStartDetails details) =>
                          _startResize(occurrence, details.globalPosition),
                      onVerticalDragUpdate: (DragUpdateDetails details) =>
                          _updateDrag(details.globalPosition),
                      onVerticalDragEnd: (DragEndDetails _) => _endDrag(),
                      onVerticalDragCancel: _cancelDrag,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 26,
                          height: 2.5,
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: tokens.inkMuted.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  Widget? _buildGhost(DesignTokens tokens) {
    final _Drag? drag = _drag;
    if (drag == null || !drag.hasMoved || drag.mode != _DragMode.move) {
      return null;
    }
    final int index = widget.dates.indexWhere(
      (DateTime date) => isSameDate(date, drag.date),
    );
    final double canvasWidth = _canvasWidth;
    if (index < 0 || canvasWidth <= 0) return null;

    final double columnWidth = canvasWidth / widget.dates.length;
    final TimelineBounds bounds = widget.layout.blockBounds(
      drag.startMinute,
      drag.durationMinutes,
    );
    final int end = drag.startMinute + drag.durationMinutes;
    String two(int value) => value.toString().padLeft(2, '0');
    final String time =
        '${two(drag.startMinute ~/ 60)}:${two(drag.startMinute % 60)}–'
        '${two(end ~/ 60)}:${two(end % 60)}';

    return Positioned(
      left: index * columnWidth + 4,
      top: bounds.top,
      width: math.max(24, columnWidth - 8),
      height: math.max(40, bounds.height),
      child: IgnorePointer(
        child: _DragGhost(
          title: _tagNameOf(drag.occurrence),
          time: time,
          tokens: tokens,
        ),
      ),
    );
  }

  Widget? _buildGhostSlot(DesignTokens tokens) {
    final _GhostSlot? ghost = _ghost;
    if (ghost == null) return null;
    final int index = widget.dates.indexWhere(
      (DateTime date) => isSameDate(date, ghost.date),
    );
    final double canvasWidth = _canvasWidth;
    if (index < 0 || canvasWidth <= 0) return null;

    final double columnWidth = canvasWidth / widget.dates.length;
    final TimelineBounds bounds = widget.layout.blockBounds(
      ghost.startMinute,
      60,
    );
    String two(int value) => value.toString().padLeft(2, '0');
    final String time =
        '${two(ghost.startMinute ~/ 60)}:${two(ghost.startMinute % 60)}–'
        '${two((ghost.startMinute + 60) ~/ 60)}:'
        '${two((ghost.startMinute + 60) % 60)}';

    return Positioned(
      left: index * columnWidth + 4,
      top: bounds.top + 1,
      width: math.max(24, columnWidth - 8),
      height: math.max(40, bounds.height),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() => _ghost = null);
          widget.onCreateAt(ghost.date, ghost.startMinute);
        },
        child: _GhostSlotCard(time: time, tokens: tokens),
      ),
    );
  }

  void _onCanvasTap(Offset local) {
    final double canvasWidth = _canvasWidth;
    if (canvasWidth <= 0 || widget.dates.isEmpty) return;
    final int column = (local.dx / (canvasWidth / widget.dates.length))
        .floor()
        .clamp(0, widget.dates.length - 1);
    final int minute = snapMinute(
      widget.layout.pxToMinute(local.dy),
      step: 30,
    ).clamp(0, kMinutesPerDay - 60);
    setState(() {
      _ghost = _GhostSlot(date: widget.dates[column], startMinute: minute);
    });
  }

  double get _canvasWidth {
    final RenderBox? box =
        _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return 0;
    return box.size.width;
  }

  Offset? _toCanvas(Offset global) {
    final RenderBox? box =
        _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.globalToLocal(global);
  }

  void _startMove(PlanOccurrence occurrence, Offset global) {
    final int? start = occurrence.startMinute;
    if (start == null) return;
    final Offset? local = _toCanvas(global);
    final int pointer = local == null
        ? start
        : widget.layout.pxToMinute(local.dy);
    final int grab = (pointer - start).clamp(
      0,
      math.max(0, occurrence.durationMinutes - 15),
    );
    HapticFeedback.selectionClick();
    setState(() {
      _ghost = null;
      _drag = _Drag(
        occurrence: occurrence,
        mode: _DragMode.move,
        date: occurrence.date,
        startMinute: start,
        durationMinutes: occurrence.durationMinutes,
        grabOffsetMinutes: grab,
      );
    });
    _dragOrigin = global;
  }

  void _startResize(PlanOccurrence occurrence, Offset global) {
    final int? start = occurrence.startMinute;
    if (start == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _drag = _Drag(
        occurrence: occurrence,
        mode: _DragMode.resize,
        date: occurrence.date,
        startMinute: start,
        durationMinutes: occurrence.durationMinutes,
        grabOffsetMinutes: 0,
        hasMoved: true,
      );
    });
    _dragOrigin = global;
  }

  void _updateDrag(Offset global) {
    final _Drag? drag = _drag;
    if (drag == null) return;
    final bool moved = drag.hasMoved || (global - _dragOrigin).distance > 4;
    if (!moved) return;
    final Offset? local = _toCanvas(global);
    final double canvasWidth = _canvasWidth;
    if (local == null || canvasWidth <= 0 || widget.dates.isEmpty) return;

    if (drag.mode == _DragMode.resize) {
      // 折叠时间轴下，手柄永远贴着「下一段」边界，用绝对坐标会把
      // 几小时的折叠段压缩成 40px，导致轻微拖动就跨越数小时。
      // 因此缩放按手指位移换算：1 小时 = kHourHeight 像素。
      final double deltaMinutes =
          (global.dy - _dragOrigin.dy) * 60 / kHourHeight;
      int duration = snapMinute(
        drag.occurrence.durationMinutes + deltaMinutes.round(),
      );
      duration = duration.clamp(15, kMinutesPerDay - drag.startMinute);
      if (duration == drag.durationMinutes) return;
      setState(() => _drag = drag.copyWith(durationMinutes: duration));
      return;
    }

    final double columnWidth = canvasWidth / widget.dates.length;
    final int column = (local.dx / columnWidth).floor().clamp(
      0,
      widget.dates.length - 1,
    );
    final int pointer = widget.layout.pxToMinute(local.dy);
    final int start = snapMinute(
      pointer - drag.grabOffsetMinutes,
    ).clamp(0, kMinutesPerDay - drag.durationMinutes);

    if (drag.hasMoved &&
        drag.startMinute == start &&
        isSameDate(drag.date, widget.dates[column])) {
      return;
    }
    setState(
      () => _drag = drag.copyWith(
        hasMoved: true,
        date: widget.dates[column],
        startMinute: start,
      ),
    );
  }

  void _endDrag() {
    final _Drag? drag = _drag;
    if (drag == null) return;
    setState(() => _drag = null);
    _lastDragEndAt = DateTime.now();

    if (!drag.hasMoved) {
      widget.onTapOccurrence(drag.occurrence);
      return;
    }

    if (drag.mode == _DragMode.move) {
      if (drag.startMinute == drag.occurrence.startMinute &&
          isSameDate(drag.date, drag.occurrence.date)) {
        return;
      }
      HapticFeedback.lightImpact();
      widget.onMoveOccurrence(drag.occurrence, drag.date, drag.startMinute);
      return;
    }

    if (drag.durationMinutes == drag.occurrence.durationMinutes) return;
    HapticFeedback.lightImpact();
    widget.onResizeOccurrence(drag.occurrence, drag.durationMinutes);
  }

  void _cancelDrag() {
    if (_drag == null) return;
    setState(() => _drag = null);
  }
}

class _DragGhost extends StatelessWidget {
  const _DragGhost({
    required this.title,
    required this.time,
    required this.tokens,
  });

  final String title;
  final String time;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
      ),
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: tokens.inkSecondary.withValues(alpha: 0.65),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                time,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 10,
                  weight: FontWeight.w500,
                  color: tokens.inkSecondary,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GhostSlotCard extends StatelessWidget {
  const _GhostSlotCard({required this.time, required this.tokens});

  final String time;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.ctaBg.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: tokens.inkSecondary.withValues(alpha: 0.5),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(LucideIcons.plus, size: 11, color: tokens.inkSecondary),
                  const SizedBox(width: 3),
                  Text(
                    AppLocalizations.of(context).scheduleGridCreate,
                    style: AppTextStyles.sans(
                      size: 11,
                      weight: FontWeight.w600,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              Text(
                time,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 10,
                  weight: FontWeight.w500,
                  color: tokens.inkMuted,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClusterCard extends StatelessWidget {
  const _ClusterCard({
    required this.primary,
    required this.count,
    required this.tagName,
    required this.colorKey,
    required this.time,
    required this.tokens,
    required this.onTap,
  });

  final PlanOccurrence primary;
  final int count;
  final String tagName;
  final TagColorKey colorKey;
  final String time;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color dot = scheduleTagTheme(context, colorKey).dot;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tokens.hairline, width: 0.8),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.035),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(width: 3, child: ColoredBox(color: dot)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(5, 4, 4, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            tagName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sans(
                              size: 11.5,
                              weight: FontWeight.w600,
                              color: tokens.inkPrimary,
                              height: 1.2,
                            ),
                          ),
                        ),
                        if (count > 1)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 3,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.inkPrimary.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '+${count - 1}',
                              style: AppTextStyles.mono(
                                size: 8.5,
                                weight: FontWeight.w600,
                                color: tokens.inkSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      time,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.mono(
                        size: 9,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0.6, 0.6, size.width - 1.2, size.height - 1.2),
          const Radius.circular(11),
        ),
      );
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 5), paint);
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _Axis extends StatelessWidget {
  const _Axis({
    required this.layout,
    required this.tokens,
    required this.nowMinute,
    required this.isTodayVisible,
  });

  final TimelineLayout layout;
  final DesignTokens tokens;
  final int nowMinute;
  final bool isTodayVisible;

  @override
  Widget build(BuildContext context) {
    final TimelineSegment? nowSegment = isTodayVisible
        ? layout.segmentAt(nowMinute)
        : null;
    final TextStyle labelStyle = AppTextStyles.mono(
      size: 9.5,
      weight: FontWeight.w500,
      color: tokens.inkMuted,
    );
    return SizedBox(
      height: layout.totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          for (final TimelineSegment segment in layout.segments)
            if (!segment.isCollapsed && segment != nowSegment)
              Positioned(
                top: segment.top + 2,
                right: 7,
                child: Text(
                  '${segment.startHour.toString().padLeft(2, '0')}:00',
                  style: labelStyle,
                ),
              ),
          Positioned(
            top: layout.totalHeight - 14,
            right: 7,
            child: Text('24:00', style: labelStyle),
          ),
          if (nowSegment != null && !nowSegment.isCollapsed)
            Positioned(
              top: layout.minuteToPx(nowMinute) - 8,
              right: 4,
              child: Container(
                height: 16,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.inkPrimary,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  '${(nowMinute ~/ 60).toString().padLeft(2, '0')}:'
                  '${(nowMinute % 60).toString().padLeft(2, '0')}',
                  style: AppTextStyles.mono(
                    size: 8.5,
                    weight: FontWeight.w600,
                    height: 1,
                    color: tokens.ctaInk,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DateHeaderCell extends StatelessWidget {
  const _DateHeaderCell({
    required this.date,
    required this.isToday,
    required this.occurrences,
    required this.dense,
    required this.tokens,
  });

  final DateTime date;
  final bool isToday;
  final List<PlanOccurrence> occurrences;
  final bool dense;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final List<PlanOccurrence> active = occurrences
        .where((PlanOccurrence occurrence) => !occurrence.isSkipped)
        .toList(growable: false);
    final int total = active.length;
    final int done = active
        .where((PlanOccurrence occurrence) => occurrence.isCompleted)
        .length;
    final double ratio = total == 0 ? 0 : done / total;

    return Container(
      padding: EdgeInsets.fromLTRB(dense ? 6 : 8, 7, dense ? 6 : 8, 6),
      decoration: BoxDecoration(
        color: isToday
            ? tokens.inkPrimary.withValues(alpha: 0.03)
            : const Color(0x00000000),
        border: Border(
          right: BorderSide(color: tokens.hairline, width: 0.7),
          bottom: BorderSide(color: tokens.hairline, width: 0.7),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                scheduleWeekdayLabel(
                  AppLocalizations.of(context),
                  date.weekday,
                ),
                style: AppTextStyles.sans(
                  size: dense ? 10 : 10.5,
                  weight: FontWeight.w500,
                  color: tokens.inkMuted,
                ),
              ),
              const SizedBox(width: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: isToday ? tokens.ctaBg : const Color(0x00000000),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  '${date.day}',
                  style: AppTextStyles.sans(
                    size: dense ? 12 : 13,
                    weight: FontWeight.w700,
                    color: isToday ? tokens.ctaInk : tokens.inkPrimary,
                  ),
                ),
              ),
              const Spacer(),
              if (total > 0)
                Text(
                  '$done/$total',
                  style: AppTextStyles.mono(
                    size: 9,
                    weight: FontWeight.w500,
                    color: tokens.inkMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 2,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: ColoredBox(
                      color: tokens.inkPrimary.withValues(alpha: 0.08),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: ratio,
                    heightFactor: 1,
                    child: ColoredBox(
                      color: tokens.inkPrimary.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CollapsedBar extends StatelessWidget {
  const _CollapsedBar({
    required this.segment,
    required this.tokens,
    required this.nowMinute,
    required this.onTap,
    this.alignStart = false,
  });

  final TimelineSegment segment;
  final DesignTokens tokens;
  final int? nowMinute;
  final VoidCallback onTap;

  /// 多日视图内容横向滚动，居中会把文案推出可视区，改为靠左。
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    String two(int value) => value.toString().padLeft(2, '0');
    final int hours = segment.endHour - segment.startHour;
    final String time =
        '${two(segment.startHour)}:00–${two(segment.endHour)}:00';
    final String label = nowMinute == null ? time : l10n.scheduleGridNow(time);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: CustomPaint(
        painter: _DashedBottomPainter(
          color: tokens.inkPrimary.withValues(alpha: 0.12),
        ),
        child: Container(
          color: tokens.inkPrimary.withValues(alpha: 0.025),
          padding: EdgeInsets.only(left: alignStart ? 12 : 14, right: 14),
          alignment: Alignment.centerLeft,
          child: Row(
            children: <Widget>[
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.mono(
                    size: 10,
                    weight: FontWeight.w500,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
              _dot(tokens),
              Flexible(
                child: Text(
                  l10n.scheduleGridIdleHours(hours),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 10.5,
                    weight: FontWeight.w500,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                l10n.scheduleGridExpand,
                style: AppTextStyles.sans(
                  size: 10.5,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(DesignTokens tokens) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 5),
    child: Text(
      '·',
      style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
    ),
  );
}

class _DashedBottomPainter extends CustomPainter {
  const _DashedBottomPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    final double y = size.height - 0.5;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + 5, size.width), y),
        paint,
      );
      x += 9;
    }
  }

  @override
  bool shouldRepaint(_DashedBottomPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _NowLine extends StatelessWidget {
  const _NowLine({required this.top});

  final double top;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Positioned(
      top: top - 0.75,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Row(
          children: <Widget>[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: tokens.inkPrimary,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.bgCanvas, width: 1.5),
              ),
            ),
            Expanded(
              child: Container(
                height: 1.5,
                color: tokens.inkPrimary.withValues(alpha: 0.72),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 就地空档卡：空着多久、有几条弹性待办、点一下就在这里排一件事。
class _GapCard extends StatelessWidget {
  const _GapCard({
    required this.startMinute,
    required this.endMinute,
    required this.flexCount,
    required this.tokens,
    required this.onCreate,
    this.onOpenFlexible,
  });

  final int startMinute;
  final int endMinute;
  final int flexCount;
  final DesignTokens tokens;
  final VoidCallback onCreate;
  final VoidCallback? onOpenFlexible;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int minutes = endMinute - startMinute;
    final bool roomy = minutes >= 50;
    final String range = '${_hhmm(startMinute)}–${_hhmm(endMinute)}';

    return GestureDetector(
      onTap: onCreate,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.bgSurface.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(10),
        ),
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: tokens.inkPrimary.withValues(alpha: 0.18),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: roomy
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _metaLine(l10n, range, minutes, flexCount),
                      const SizedBox(height: 4),
                      _createLine(l10n),
                    ],
                  )
                : Row(
                    children: <Widget>[
                      Expanded(
                        child: _metaLine(l10n, range, minutes, flexCount),
                      ),
                      const SizedBox(width: 8),
                      _createLine(l10n),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _metaLine(
    AppLocalizations l10n,
    String range,
    int minutes,
    int flexCount,
  ) {
    return Row(
      children: <Widget>[
        Flexible(
          child: Text(
            l10n.scheduleGridFreeSlot(range, _durationLabel(minutes)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.mono(
              size: 9.5,
              weight: FontWeight.w500,
              color: tokens.inkMuted,
            ),
          ),
        ),
        if (flexCount > 0) ...<Widget>[
          const SizedBox(width: 5),
          GestureDetector(
            onTap: onOpenFlexible,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: tokens.bgSurface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: tokens.hairline, width: 0.8),
              ),
              child: Text(
                l10n.scheduleGridFlexibleCount(flexCount),
                style: AppTextStyles.mono(
                  size: 8.5,
                  weight: FontWeight.w500,
                  color: tokens.inkSecondary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _createLine(AppLocalizations l10n) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(LucideIcons.plus, size: 12, color: tokens.inkPrimary),
        const SizedBox(width: 4),
        Text(
          l10n.scheduleGridCreateHere,
          maxLines: 1,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
      ],
    );
  }

  static String _hhmm(int minute) {
    final int clamped = minute.clamp(0, kMinutesPerDay);
    return '${(clamped ~/ 60).toString().padLeft(2, '0')}:'
        '${(clamped % 60).toString().padLeft(2, '0')}';
  }

  static String _durationLabel(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final int hours = minutes ~/ 60;
    final int rest = minutes % 60;
    return rest == 0 ? '${hours}h' : '${hours}h${rest}m';
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({
    required this.layout,
    required this.tokens,
    required this.columnCount,
  });

  final TimelineLayout layout;
  final DesignTokens tokens;
  final int columnCount;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = tokens.hairline
      ..strokeWidth = 0.7;
    for (final TimelineSegment segment in layout.segments) {
      if (segment.isCollapsed) continue;
      canvas.drawLine(
        Offset(0, segment.top),
        Offset(size.width, segment.top),
        line,
      );
    }
    final double columnWidth = size.width / columnCount;
    for (int i = 1; i < columnCount; i += 1) {
      final double x = columnWidth * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.tokens != tokens ||
      oldDelegate.columnCount != columnCount;
}
