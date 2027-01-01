part of 'schedule_grid.dart';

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
                  KubaiLineIcon(
                    KubaiLineIcons.plus,
                    size: 11,
                    color: tokens.inkSecondary,
                  ),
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
                  color: tokens.textMuted,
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
                        color: tokens.textMuted,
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
      color: tokens.textMuted,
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
                  color: tokens.textMuted,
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
                    color: tokens.textMuted,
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
      style: AppTextStyles.sans(size: 10.5, color: tokens.textMuted),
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
              color: tokens.textMuted,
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
        KubaiLineIcon(KubaiLineIcons.plus, size: 12, color: tokens.inkPrimary),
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
