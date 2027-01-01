import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../domain/models/diary.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'diary_entry_parts.dart';
import 'diary_l10n.dart';
import 'diary_photo_print.dart';

/// 行山记录卡：日志行 → 衬线标题 → 摘录 + 白边照片印 → 专注行 → 地点与里程。
///
/// 只读展示，不提供点赞、评论或编辑入口；不显示路迹条。
class DiaryLogCard extends StatelessWidget {
  const DiaryLogCard({
    super.key,
    required this.entry,
    required this.onTap,
    this.highlighted = false,
  });

  final DiaryEntry entry;
  final VoidCallback onTap;

  /// 选日定位后短暂高亮（描边 + 外圈）。
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color hairlineSoft = diaryHairlineSoft(tokens);
    final bool hasImages = entry.imageUrls.isNotEmpty;
    final String excerptText = entry.isFactOnly
        ? l10n.journalDiaryShortTripNote
        : entry.excerpt.trim();
    final bool hasExcerpt = excerptText.isNotEmpty;
    final String location = diaryLocationLabel(entry);
    final String distance = diaryDistanceLabel(l10n, entry.distanceM);

    return Semantics(
      button: true,
      label: l10n.journalDiaryOpenAria(entry.title),
      excludeSemantics: true,
      child: AppPressable(
        onTap: onTap,
        pressedScale: 0.985,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: highlighted ? tokens.inkPrimary : tokens.hairline,
              width: 1,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: tokens.isDark
                    ? const Color(0x40000000)
                    : const Color(0x09111112),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
              if (highlighted)
                BoxShadow(
                  color: tokens.inkPrimary.withValues(alpha: 0.13),
                  spreadRadius: 2,
                ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                DiaryLogHead(entry: entry),
                Padding(
                  padding: const EdgeInsets.only(top: 7, bottom: 5),
                  child: Text(
                    entry.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 19,
                      weight: FontWeight.w600,
                      height: 1.42,
                      letterSpacing: 0.1,
                      color: tokens.inkPrimary,
                    ),
                  ),
                ),
                if (hasExcerpt || hasImages)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (hasExcerpt)
                        Expanded(
                          child: Text(
                            excerptText,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sans(
                              size: 12.5,
                              height: 1.74,
                              color: entry.isFactOnly
                                  ? tokens.textMuted
                                  : tokens.inkSecondary,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      if (hasImages) ...<Widget>[
                        if (hasExcerpt) const SizedBox(width: 11),
                        DiaryPhotoPrint(entry: entry),
                      ],
                    ],
                  ),
                const SizedBox(height: 9),
                DiaryFocusRow(entry: entry),
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: hairlineSoft, width: 1),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Row(
                          children: <Widget>[
                            AppIcon(
                              const KubaiLineIcon(KubaiLineIcons.mapPin),
                              size: 12,
                              color: tokens.inkSecondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.sans(
                                  size: 11,
                                  height: 1.5,
                                  color: tokens.inkSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        distance,
                        maxLines: 1,
                        style: AppTextStyles.mono(
                          size: 10,
                          weight: FontWeight.w500,
                          height: 1.5,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
