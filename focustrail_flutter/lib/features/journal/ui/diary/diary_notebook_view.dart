import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../core/widgets/dashed_rounded_box.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/diary.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/diary_providers.dart';
import 'diary_l10n.dart';

/// 日记时间流：按月 / 按日分组，卡片列表；空态、加载态、失败态。
///
/// 只负责呈现与「打开日记」回调；不直接导航（由上层分区容器或测试 harness
/// 决定打开方式）。底部留白对齐底部导航（118）。
class DiaryNotebookView extends ConsumerWidget {
  const DiaryNotebookView({
    super.key,
    required this.onOpenDiary,
    this.onEmptyCta,
  });

  /// 点击卡片：打开对应日记内页。
  final ValueChanged<DiaryEntry> onOpenDiary;

  /// 空态 CTA「去走一段路」；为空时隐藏按钮（例如测试或只读场景）。
  final VoidCallback? onEmptyCta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool loading = ref.watch(diaryLoadingProvider);
    final Object? error = ref.watch(diaryErrorProvider);
    final DiaryBook book = ref.watch(diaryBookProvider);

    if (loading) {
      return const _DiaryStatus(child: Center(child: AppSpinner(size: 24)));
    }
    if (error != null) {
      return _DiaryStatus(
        child: AppPage(
          errorMessage: l10n.journalLoadFailed,
          onRetry: () => ref.invalidate(sessionsProvider),
          child: const SizedBox.shrink(),
        ),
      );
    }
    if (book.entries.isEmpty) {
      return _DiaryStatus(
        child: _DiaryEmptyState(
          onCta: onEmptyCta,
          scrollKey: const PageStorageKey<String>(
            'journal-diary-timeline-empty',
          ),
        ),
      );
    }

    final List<DiaryMonthGroup> months = groupDiariesByMonth(book.entries);
    return _DiaryStatus(
      child: _TimelineList(
        months: months,
        onOpenDiary: onOpenDiary,
        tokens: tokens,
        l10n: l10n,
      ),
    );
  }
}

/// 统一底色与安全区（页面内分区容器负责标题与分段，视图自己只铺内容）。
class _DiaryStatus extends StatelessWidget {
  const _DiaryStatus({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.tokens.bgCanvas,
      child: SafeArea(bottom: false, child: child),
    );
  }
}

class _TimelineList extends StatelessWidget {
  const _TimelineList({
    required this.months,
    required this.onOpenDiary,
    required this.tokens,
    required this.l10n,
  });

  final List<DiaryMonthGroup> months;
  final ValueChanged<DiaryEntry> onOpenDiary;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    // 实测底部导航占位：用常量 118 与归档页一致；不依赖 BottomNav 运行时状态。
    const double bottomSpace = 118;
    return ListView.builder(
      key: const PageStorageKey<String>('journal-diary-timeline'),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, bottomSpace),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: months.length,
      itemBuilder: (BuildContext context, int index) {
        final DiaryMonthGroup month = months[index];
        return _MonthSection(
          month: month,
          first: index == 0,
          onOpenDiary: onOpenDiary,
          tokens: tokens,
          l10n: l10n,
        );
      },
    );
  }
}

class _MonthSection extends StatelessWidget {
  const _MonthSection({
    required this.month,
    required this.first,
    required this.onOpenDiary,
    required this.tokens,
    required this.l10n,
  });

  final DiaryMonthGroup month;
  final bool first;
  final ValueChanged<DiaryEntry> onOpenDiary;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final DateTime monthDate = DateTime(month.year, month.month, 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(top: first ? 2 : 20),
          child: Semantics(
            header: true,
            label: diaryYearMonthLabel(l10n, monthDate),
            child: Container(
              padding: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: tokens.hairline, width: 1),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      diaryMonthLabel(l10n, month.year, month.month),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 18,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      l10n.journalDiaryMonthCount(month.year, month.entryCount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: AppTextStyles.sans(
                        size: 11.5,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        for (int i = 0; i < month.dates.length; i += 1)
          _DateGroup(
            group: month.dates[i],
            onOpenDiary: onOpenDiary,
            tokens: tokens,
            l10n: l10n,
          ),
      ],
    );
  }
}

class _DateGroup extends StatelessWidget {
  const _DateGroup({
    required this.group,
    required this.onOpenDiary,
    required this.tokens,
    required this.l10n,
  });

  final DiaryDateGroup group;
  final ValueChanged<DiaryEntry> onOpenDiary;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final DateTime date = group.date;
    final bool multi = group.entries.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 34,
                child: Text(
                  '${date.day}',
                  style: AppTextStyles.sans(
                    size: 26,
                    weight: FontWeight.w600,
                    height: 1,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    diaryWeekdayFull(l10n, date),
                    style: AppTextStyles.sans(
                      size: 12,
                      weight: FontWeight.w600,
                      height: 1.25,
                      color: tokens.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    multi
                        ? l10n.journalDiaryDateCount(group.entries.length)
                        : '',
                    style: AppTextStyles.sans(
                      size: 11.5,
                      height: 1.25,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        for (final DiaryEntry entry in group.entries)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _DiaryCard(
              entry: entry,
              onTap: () => onOpenDiary(entry),
              tokens: tokens,
              l10n: l10n,
            ),
          ),
      ],
    );
  }
}

class _DiaryCard extends StatelessWidget {
  const _DiaryCard({
    required this.entry,
    required this.onTap,
    required this.tokens,
    required this.l10n,
  });

  final DiaryEntry entry;
  final VoidCallback onTap;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final Color hairlineSoft = diaryHairlineSoft(tokens);
    final bool hasImage = entry.coverImage.isNotEmpty;
    final bool hasExcerpt = diaryHasExcerpt(entry);
    final String kindLabel = diaryKindLabel(l10n, entry.kind);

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
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: hairlineSoft, width: 1),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x060B0B0C),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    _KindDot(
                      roam: entry.kind == DiaryKind.roam,
                      tokens: tokens,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      flex: 0,
                      child: Text(
                        kindLabel,
                        style: AppTextStyles.sans(
                          size: 11.5,
                          weight: FontWeight.w600,
                          height: 1.4,
                          letterSpacing: 0.23,
                          color: tokens.warning,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        entry.routeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sans(
                          size: 11.5,
                          height: 1.4,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  entry.title,
                  style: AppTextStyles.sans(
                    size: 16.5,
                    weight: FontWeight.w600,
                    height: 1.45,
                    color: tokens.inkPrimary,
                  ),
                ),
                if (hasExcerpt || hasImage) ...<Widget>[
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (hasExcerpt)
                        Expanded(
                          child: Text(
                            entry.excerpt,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sans(
                              size: 12.5,
                              height: 1.7,
                              color: tokens.inkSecondary,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      if (hasImage) ...<Widget>[
                        const SizedBox(width: 10),
                        _Thumb(
                          assetPath: entry.coverImage,
                          size: 56,
                          radius: 10,
                          tokens: tokens,
                        ),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.only(top: 9),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: hairlineSoft, width: 1),
                    ),
                  ),
                  child: Text(
                    diarySpanFoot(l10n, entry),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sans(
                      size: 11.5,
                      height: 1.5,
                      color: tokens.inkSecondary,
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
}

/// 类型点：徒步为圆形，漫游为旋转 45° 的小方块（对齐原型菱形）。
class _KindDot extends StatelessWidget {
  const _KindDot({required this.roam, required this.tokens});

  final bool roam;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 5,
      height: 5,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.warning,
          borderRadius: BorderRadius.circular(roam ? 1 : 999),
        ),
      ),
    );
  }
}

/// 圆角缩略图：缺图时退回底色，不崩溃。
class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.assetPath,
    required this.size,
    required this.radius,
    required this.tokens,
  });

  final String assetPath;
  final double size;
  final double radius;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: tokens.bgElevated,
          border: Border.all(color: diaryHairlineSoft(tokens), width: 1),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: InvertedImage(
          assetPath: assetPath,
          cacheWidth: (size * 3).round(),
          fallback: ColoredBox(color: tokens.bgElevated),
        ),
      ),
    );
  }
}

class _DiaryEmptyState extends StatelessWidget {
  const _DiaryEmptyState({required this.onCta, required this.scrollKey});

  final VoidCallback? onCta;
  final Key scrollKey;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      key: scrollKey,
      padding: const EdgeInsets.fromLTRB(18, 36 + 10, 18, 118),
      child: DashedRoundedBox(
        radius: 16,
        color: tokens.hairline,
        fill: tokens.bgSurface.withValues(alpha: tokens.isDark ? 0.72 : 0.6),
        padding: const EdgeInsets.fromLTRB(18, 34, 18, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: tokens.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: AppIcon(
                const KubaiLineIcon(KubaiLineIcons.book),
                size: 26,
                color: tokens.warning,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.journalDiaryEmptyTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.sans(
                size: 19,
                weight: FontWeight.w600,
                height: 1.35,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              l10n.journalDiaryEmptyBody,
              textAlign: TextAlign.center,
              style: AppTextStyles.sans(
                size: 12.5,
                height: 1.8,
                color: tokens.inkSecondary,
              ),
            ),
            if (onCta != null) ...<Widget>[
              const SizedBox(height: 18),
              Semantics(
                button: true,
                label: l10n.journalDiaryEmptyCta,
                excludeSemantics: true,
                child: AppPressable(
                  onTap: onCta,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 10,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tokens.ctaBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.journalDiaryEmptyCta,
                      style: AppTextStyles.sans(
                        size: 13,
                        weight: FontWeight.w600,
                        color: tokens.ctaInk,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
