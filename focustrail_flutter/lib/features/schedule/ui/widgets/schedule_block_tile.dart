import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/plan_occurrence.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/schedule_view_controller.dart';
import '../theme/schedule_palette.dart';

/// 时间轴上的单个日程块：白卡 + 左侧 3px 分类色条。
///
/// 颜色退回「识别」层，不再填充整块；完成态只改文字色与勾选，不用整体
/// 透明度压暗，保证 12px 小字仍然 AA。
class ScheduleBlockTile extends StatelessWidget {
  const ScheduleBlockTile({
    super.key,
    required this.occurrence,
    required this.tagName,
    required this.colorKey,
    required this.compact,
    required this.onTap,
    required this.onToggleComplete,
    this.overlapCount = 1,
    this.previewDurationMinutes,
    this.isOngoing = false,
    this.remainingMinutes = 0,
    this.showNotes = false,
  });

  final PlanOccurrence occurrence;
  final String tagName;
  final TagColorKey colorKey;

  /// 列宽过窄或块高过小时只显示标题与开始时间。
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;
  final int overlapCount;

  /// 拖动底边时用于实时显示新的结束时间。
  final int? previewDurationMinutes;

  /// 正在进行的安排：描边加深 + 右侧「剩 Nm」。
  final bool isOngoing;
  final int remainingMinutes;

  /// 块足够高时补充备注。
  final bool showNotes;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScheduleTagTheme theme = scheduleTagTheme(context, colorKey);
    final bool skipped = occurrence.isSkipped;
    final bool completed = occurrence.isCompleted;
    final int duration = previewDurationMinutes ?? occurrence.durationMinutes;
    final String timeLabel = _timeLabel(l10n, occurrence, duration);

    return Opacity(
      opacity: skipped ? 0.45 : 1,
      child: Semantics(
        button: true,
        label:
            '$tagName $timeLabel'
            '${completed ? l10n.scheduleBlockCompletedSuffix : ''}',
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            decoration: BoxDecoration(
              color: tokens.bgSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isOngoing
                    ? tokens.inkPrimary.withValues(alpha: 0.24)
                    : tokens.hairline,
                width: isOngoing ? 1 : 0.8,
              ),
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
                SizedBox(width: 3, child: ColoredBox(color: theme.dot)),
                Expanded(
                  child: Padding(
                    padding: compact
                        ? const EdgeInsets.fromLTRB(6, 3, 5, 3)
                        : const EdgeInsets.fromLTRB(8, 5, 6, 5),
                    child: compact
                        ? _CompactBody(
                            tagName: tagName,
                            timeLabel: timeLabel,
                            completed: completed,
                            tokens: tokens,
                          )
                        : _FullBody(
                            occurrence: occurrence,
                            tagName: tagName,
                            timeLabel: timeLabel,
                            durationMinutes: duration,
                            completed: completed,
                            overlapCount: overlapCount,
                            isOngoing: isOngoing,
                            remainingMinutes: remainingMinutes,
                            showNotes: showNotes,
                            tokens: tokens,
                            onToggleComplete: onToggleComplete,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _timeLabel(
    AppLocalizations l10n,
    PlanOccurrence occurrence,
    int duration,
  ) {
    final int? start = occurrence.startMinute;
    if (start == null) return l10n.scheduleFlexibleLabel;
    return minuteRangeLabel(l10n, start, duration);
  }
}

class _FullBody extends StatelessWidget {
  const _FullBody({
    required this.occurrence,
    required this.tagName,
    required this.timeLabel,
    required this.durationMinutes,
    required this.completed,
    required this.overlapCount,
    required this.isOngoing,
    required this.remainingMinutes,
    required this.showNotes,
    required this.tokens,
    required this.onToggleComplete,
  });

  final PlanOccurrence occurrence;
  final String tagName;
  final String timeLabel;
  final int durationMinutes;
  final bool completed;
  final int overlapCount;
  final bool isOngoing;
  final int remainingMinutes;
  final bool showNotes;
  final DesignTokens tokens;
  final VoidCallback onToggleComplete;

  @override
  Widget build(BuildContext context) {
    // 矮块（约 44–51px）压缩勾选与字号，保证标题 + 时间两行都放得下。
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool dense = constraints.maxHeight < 52;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: _title(size: 13)),
                if (overlapCount > 1)
                  Container(
                    margin: const EdgeInsets.only(left: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.inkPrimary.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      '+${overlapCount - 1}',
                      style: AppTextStyles.mono(
                        size: 9,
                        weight: FontWeight.w600,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ),
                if (isOngoing && remainingMinutes > 0)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      AppLocalizations.of(
                        context,
                      ).scheduleBlockRemaining(remainingMinutes),
                      style: AppTextStyles.mono(
                        size: dense ? 9.5 : 10,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                _checkBox(height: dense ? 18 : 24),
              ],
            ),
            SizedBox(height: dense ? 1 : 2),
            Row(
              children: <Widget>[
                Flexible(
                  child: Text(
                    '$timeLabel · ${_durationLabel(durationMinutes)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: dense ? 9.5 : 10.5,
                      weight: FontWeight.w500,
                      color: tokens.textMuted,
                    ),
                  ),
                ),
                if (occurrence.item.repeats)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: AppIcon(
                      const KubaiLineIcon(KubaiLineIcons.repeat),
                      size: 10,
                      color: tokens.textMuted,
                    ),
                  ),
              ],
            ),
            if (!dense &&
                showNotes &&
                (occurrence.notes ?? '').isNotEmpty) ...<Widget>[
              const SizedBox(height: 3),
              Text(
                occurrence.notes!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(size: 10.5, color: tokens.textMuted),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _title({required double size}) => Text(
    tagName,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTextStyles.sans(
      size: size,
      weight: FontWeight.w600,
      height: 1.2,
      letterSpacing: -0.1,
      color: completed ? tokens.textMuted : tokens.inkPrimary,
      decoration: completed ? TextDecoration.lineThrough : null,
    ),
  );

  Widget _checkBox({required double height}) => GestureDetector(
    onTap: onToggleComplete,
    behavior: HitTestBehavior.opaque,
    child: SizedBox(
      width: 26,
      height: height,
      child: Center(
        child: _RoundCheck(completed: completed, tokens: tokens),
      ),
    ),
  );

  static String _durationLabel(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final int hours = minutes ~/ 60;
    final int rest = minutes % 60;
    return rest == 0 ? '${hours}h' : '${hours}h${rest}m';
  }
}

class _CompactBody extends StatelessWidget {
  const _CompactBody({
    required this.tagName,
    required this.timeLabel,
    required this.completed,
    required this.tokens,
  });

  final String tagName;
  final String timeLabel;
  final bool completed;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          tagName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w600,
            height: 1.2,
            color: completed ? tokens.textMuted : tokens.inkPrimary,
            decoration: completed ? TextDecoration.lineThrough : null,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          timeLabel.split('–').first,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.mono(
            size: 9.5,
            weight: FontWeight.w500,
            color: tokens.textMuted,
          ),
        ),
      ],
    );
  }
}

/// 圆形勾选：未完成为细描边圆环，完成为实心填充 + 对勾。
class _RoundCheck extends StatelessWidget {
  const _RoundCheck({required this.completed, required this.tokens});

  final bool completed;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 17,
      height: 17,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: completed ? tokens.ctaBg : const Color(0x00000000),
        shape: BoxShape.circle,
        border: completed
            ? null
            : Border.all(
                color: tokens.inkPrimary.withValues(alpha: 0.2),
                width: 1.4,
              ),
      ),
      child: completed
          ? KubaiLineIcon(KubaiLineIcons.check, size: 10, color: tokens.ctaInk)
          : null,
    );
  }
}
