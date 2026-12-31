import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../domain/models/diary.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'diary_l10n.dart';

/// 日志行：完整日期 + 右侧模式图标、模式文案与结束时刻。
///
/// 列表卡片与详情页共用，保证两处信息口径一致。
class DiaryLogHead extends StatelessWidget {
  const DiaryLogHead({super.key, required this.entry});

  final DiaryEntry entry;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool roam = entry.kind == DiaryKind.roam;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Text(
            diaryFullDateLabel(l10n, entry.endedAt),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              height: 1.4,
              letterSpacing: 0.06,
              color: tokens.inkPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(
              roam
                  ? const KubaiLineIcon(KubaiLineIcons.compass)
                  : const KubaiLineIcon(KubaiLineIcons.mountainSnow),
              size: 13,
              color: tokens.inkSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              diaryKindLabel(l10n, entry.kind),
              maxLines: 1,
              style: AppTextStyles.sans(
                size: 11.5,
                weight: FontWeight.w600,
                height: 1.4,
                color: tokens.inkSecondary,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              entry.endHm,
              maxLines: 1,
              style: AppTextStyles.mono(
                size: 11,
                weight: FontWeight.w500,
                height: 1.2,
                color: tokens.inkSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 专注行：色点 + 专注事项 + 等宽专注时长 +（徒步重访时）「第 N 次来」印章。
class DiaryFocusRow extends StatelessWidget {
  const DiaryFocusRow({super.key, required this.entry, this.large = false});

  final DiaryEntry entry;

  /// 详情页使用略大字号。
  final bool large;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DiaryFocusTag? tag = entry.focusTag;
    final String? stamp = diaryVisitStampLabel(l10n, entry);
    final Color dotColor = tag == null
        ? tokens.hairline
        : diaryTagColor(tokens, tag.colorKey);
    final TextStyle tagStyle = AppTextStyles.sans(
      size: large ? 13 : 12,
      weight: FontWeight.w600,
      height: 1.4,
      color: tokens.inkPrimary,
    );
    final TextStyle minutesStyle = AppTextStyles.mono(
      size: large ? 11 : 10,
      weight: FontWeight.w500,
      height: 1.4,
      color: tokens.inkSecondary,
    );
    final String minutesLabel = diaryFocusMinutesLabel(
      l10n,
      entry.durationMinutes,
    );
    return Row(
      children: <Widget>[
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
            boxShadow: tag == null
                ? null
                : <BoxShadow>[
                    BoxShadow(
                      color: dotColor.withValues(alpha: 0.13),
                      spreadRadius: 2.5,
                    ),
                  ],
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Row(
            children: <Widget>[
              if (tag != null) ...<Widget>[
                Flexible(
                  child: Text(
                    tag.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tagStyle,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  minutesLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: minutesStyle,
                ),
              ),
            ],
          ),
        ),
        if (stamp != null) ...<Widget>[
          const SizedBox(width: 8),
          DiaryVisitStamp(text: stamp),
        ],
      ],
    );
  }
}

/// 重访印章：warning 描边小标。
class DiaryVisitStamp extends StatelessWidget {
  const DiaryVisitStamp({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: tokens.warning.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: tokens.warning.withValues(alpha: 0.46),
          width: 1,
        ),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: AppTextStyles.mono(
          size: 9.5,
          weight: FontWeight.w700,
          height: 1.2,
          letterSpacing: 0.29,
          color: tokens.warning,
        ),
      ),
    );
  }
}
