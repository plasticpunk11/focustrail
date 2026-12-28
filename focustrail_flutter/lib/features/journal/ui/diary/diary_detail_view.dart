import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../core/widgets/view_swap.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/diary.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/overlay/overlay_controller.dart';
import '../../controller/diary_providers.dart';
import 'diary_l10n.dart';

/// 日记内页：摊开的纸页（只读、固定页脚翻页、「关于这页内容」浮层）。
///
/// 由 `DiaryDetailOverlay(diaryId: …)` 驱动。翻页（上一篇 / 下一篇）默认经
/// `overlayControllerProvider.open(DiaryDetailOverlay(...))` 原位替换载荷；
/// 也可通过 [onOpenDiary]、[onClose] 注入回调（独立测试 / 复用场景）。
class DiaryDetailView extends ConsumerStatefulWidget {
  const DiaryDetailView({
    super.key,
    required this.diaryId,
    this.onOpenDiary,
    this.onClose,
  });

  final String diaryId;

  /// 翻页目标回访；为空时经覆盖层控制器原位替换。
  final ValueChanged<String>? onOpenDiary;

  /// 关闭回调；为空时 `overlayControllerProvider.notifier.closeTop()`。
  final VoidCallback? onClose;

  @override
  ConsumerState<DiaryDetailView> createState() => _DiaryDetailViewState();
}

class _DiaryDetailViewState extends ConsumerState<DiaryDetailView> {
  final ScrollController _scroll = ScrollController();
  int _direction = 0;

  @override
  void didUpdateWidget(covariant DiaryDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.diaryId != widget.diaryId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _close() {
    final VoidCallback? onClose = widget.onClose;
    if (onClose != null) {
      onClose();
      return;
    }
    ref.read(overlayControllerProvider.notifier).closeTop();
  }

  void _open(String diaryId, int direction) {
    if (diaryId == widget.diaryId) return;
    _direction = direction;
    final ValueChanged<String>? onOpenDiary = widget.onOpenDiary;
    if (onOpenDiary != null) {
      onOpenDiary(diaryId);
      return;
    }
    ref
        .read(overlayControllerProvider.notifier)
        .open(DiaryDetailOverlay(diaryId: diaryId));
  }

  void _showInfo(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    showAppSheet<void>(
      context,
      builder: (BuildContext sheetContext) {
        final DesignTokens tokens = sheetContext.tokens;
        final Color paper = diaryPaperColor(tokens);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.journalDiaryInfoTitle,
                        style: AppTextStyles.sans(
                          size: 18,
                          weight: FontWeight.w600,
                          height: 1.4,
                          color: tokens.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.journalDiaryInfoSubtitle,
                        style: AppTextStyles.sans(
                          size: 12,
                          height: 1.6,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AppIconButton(
                  key: const ValueKey<String>('diary-info-close'),
                  icon: const KubaiLineIcon(KubaiLineIcons.x),
                  label: l10n.commonClose,
                  size: 18,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _InfoItem(
              title: l10n.journalDiaryInfoFactsTitle,
              body: l10n.journalDiaryInfoFactsBody,
              tokens: tokens,
              paper: paper,
            ),
            const SizedBox(height: 10),
            _InfoItem(
              title: l10n.journalDiaryInfoTextTitle,
              body: l10n.journalDiaryInfoTextBody,
              tokens: tokens,
              paper: paper,
            ),
            const SizedBox(height: 10),
            _InfoItem(
              title: l10n.journalDiaryInfoImageTitle,
              body: l10n.journalDiaryInfoImageBody,
              tokens: tokens,
              paper: paper,
            ),
            const SizedBox(height: 10),
            _InfoItem(
              title: l10n.journalDiaryInfoReadonlyTitle,
              body: l10n.journalDiaryInfoReadonlyBody,
              tokens: tokens,
              paper: paper,
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool loading = ref.watch(diaryLoadingProvider);
    final Object? error = ref.watch(diaryErrorProvider);
    final DiaryBook book = ref.watch(diaryBookProvider);
    final DiaryEntry? entry = book.entryById(widget.diaryId);

    if (entry == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              _DiaryTopBar(
                title: l10n.tabJournal,
                onBack: _close,
                onInfo: null,
                tokens: tokens,
                l10n: l10n,
              ),
              Expanded(
                child: loading
                    ? const Center(child: AppSpinner(size: 24))
                    : error != null
                    ? AppPage(
                        errorMessage: l10n.journalLoadFailed,
                        onRetry: () => ref.invalidate(sessionsProvider),
                        child: const SizedBox.shrink(),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    final List<DiaryEntry> sorted = book.entries;
    final int idx = sorted.indexWhere((DiaryEntry e) => e.id == entry.id);
    // 列表按 endedAt 倒序：idx+1 是更旧（上一篇），idx-1 是更新（下一篇）。
    final DiaryEntry? older = idx >= 0 && idx + 1 < sorted.length
        ? sorted[idx + 1]
        : null;
    final DiaryEntry? newer = idx > 0 ? sorted[idx - 1] : null;
    final int pageNo = idx >= 0 ? sorted.length - idx : 1;
    final int total = sorted.length;

    return ColoredBox(
      key: const ValueKey<String>('diary-detail'),
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: true,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: Column(
              children: <Widget>[
                _DiaryTopBar(
                  title: diaryYearMonthLabel(l10n, entry.endedAt),
                  onBack: _close,
                  onInfo: () => _showInfo(context),
                  tokens: tokens,
                  l10n: l10n,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 2, 8, 10),
                    child: _Notebook(
                      tokens: tokens,
                      entry: entry,
                      scrollController: _scroll,
                      direction: _direction,
                      footer: _PageBar(
                        pageNo: pageNo,
                        total: total,
                        onPrev: older == null
                            ? null
                            : () => _open(older.id, -1),
                        onNext: newer == null ? null : () => _open(newer.id, 1),
                        tokens: tokens,
                        l10n: l10n,
                      ),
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

class _DiaryTopBar extends StatelessWidget {
  const _DiaryTopBar({
    required this.title,
    required this.onBack,
    required this.onInfo,
    required this.tokens,
    required this.l10n,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback? onInfo;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: <Widget>[
            AppIconButton(
              key: const ValueKey<String>('diary-topbar-back'),
              icon: const KubaiLineIcon(KubaiLineIcons.arrowLeft),
              label: l10n.commonBack,
              size: 20,
              onPressed: onBack,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 16,
                  weight: FontWeight.w600,
                  letterSpacing: -0.16,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (onInfo != null)
              AppIconButton(
                key: const ValueKey<String>('diary-topbar-info'),
                icon: const KubaiLineIcon(KubaiLineIcons.info),
                label: l10n.journalDiaryInfoTitle,
                size: 20,
                onPressed: onInfo,
              )
            else
              const SizedBox(width: 44),
          ],
        ),
      ),
    );
  }
}

/// 摊开的纸页：纸色底 + 左侧纸脊 + 内阴影 + 底部渐隐。
class _Notebook extends StatelessWidget {
  const _Notebook({
    required this.tokens,
    required this.entry,
    required this.scrollController,
    required this.direction,
    required this.footer,
  });

  final DesignTokens tokens;
  final DiaryEntry entry;
  final ScrollController scrollController;
  final int direction;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final Color paper = diaryPaperColor(tokens);
    final Color paperDeep = diaryPaperDeepColor(tokens);
    final Color hairlineSoft = diaryHairlineSoft(tokens);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(2),
          right: Radius.circular(16),
        ),
        boxShadow: <BoxShadow>[
          // 外投影 + 1px 细边（原型 box-shadow: 0 10px 28px + 0 0 0 1px）。
          const BoxShadow(
            color: Color(0x1A111112),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
          BoxShadow(color: hairlineSoft, spreadRadius: 1),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(2),
          right: Radius.circular(16),
        ),
        child: ColoredBox(
          color: paper,
          child: Column(
            children: <Widget>[
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _Spine(paperDeep: paperDeep),
                    Expanded(
                      child: Stack(
                        children: <Widget>[
                          Positioned.fill(
                            child: SingleChildScrollView(
                              controller: scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: DirectionalViewSwap(
                                direction: direction,
                                duration: const Duration(milliseconds: 180),
                                reverseDuration: const Duration(
                                  milliseconds: 180,
                                ),
                                child: _DiaryPageBody(
                                  key: ValueKey<String>(
                                    'diary-page-${entry.id}',
                                  ),
                                  entry: entry,
                                  tokens: tokens,
                                ),
                              ),
                            ),
                          ),
                          // 左侧纸脊投下的内阴影（inset 16px 0 18px -12px）。
                          const Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            width: 18,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: <Color>[
                                      Color(0x33111112),
                                      Color(0x00111112),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // 底部 24px 渐隐（提示还有下文，不拦滚动）。
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: 24,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: <Color>[
                                      paper.withValues(alpha: 0),
                                      paper,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // 固定页脚：品牌 + 翻页（44px 触摸区，始终可见）。
              footer,
            ],
          ),
        ),
      ),
    );
  }
}

class _Spine extends StatelessWidget {
  const _Spine({required this.paperDeep});

  final Color paperDeep;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      color: paperDeep,
      foregroundDecoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: <Color>[
            Color(0x1A111112),
            Color(0x00111112),
            Color(0x00111112),
            Color(0x38111112),
          ],
          stops: <double>[0, 0.28, 0.55, 1],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.title,
    required this.body,
    required this.tokens,
    required this.paper,
  });

  final String title;
  final String body;
  final DesignTokens tokens;
  final Color paper;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: diaryHairlineSoft(tokens), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: AppTextStyles.sans(
              size: 13,
              weight: FontWeight.w600,
              height: 1.5,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: AppTextStyles.sans(
              size: 12,
              height: 1.75,
              color: tokens.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PageBar extends StatelessWidget {
  const _PageBar({
    required this.pageNo,
    required this.total,
    required this.onPrev,
    required this.onNext,
    required this.tokens,
    required this.l10n,
  });

  final int pageNo;
  final int total;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final Color paperDeep = diaryPaperDeepColor(tokens);
    final Color hairlineSoft = diaryHairlineSoft(tokens);
    return Container(
      key: const ValueKey<String>('diary-page-bar'),
      height: 54,
      padding: const EdgeInsets.only(left: 16, right: 6),
      decoration: BoxDecoration(
        color: paperDeep,
        border: Border(top: BorderSide(color: hairlineSoft, width: 1)),
      ),
      child: Row(
        children: <Widget>[
          Text(
            l10n.tabJournal,
            style: AppTextStyles.sans(
              size: 12.5,
              weight: FontWeight.w600,
              height: 1.4,
              color: tokens.inkSecondary,
            ),
          ),
          const Spacer(),
          _PagerButton(
            key: const ValueKey<String>('diary-pager-prev'),
            icon: const KubaiLineIcon(KubaiLineIcons.arrowLeft),
            label: l10n.journalDiaryPrevAria,
            onPressed: onPrev,
            tokens: tokens,
          ),
          SizedBox(
            width: 108,
            child: Text(
              l10n.journalDiaryPageOfTotal(pageNo, total),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sans(
                size: 11.5,
                height: 1.4,
                color: tokens.inkSecondary,
              ),
            ),
          ),
          _PagerButton(
            key: const ValueKey<String>('diary-pager-next'),
            icon: const KubaiLineIcon(KubaiLineIcons.arrowRight),
            label: l10n.journalDiaryNextAria,
            onPressed: onNext,
            tokens: tokens,
          ),
        ],
      ),
    );
  }
}

class _PagerButton extends StatelessWidget {
  const _PagerButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.tokens,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    return Opacity(
      // 原型 .pager-arrow:disabled { opacity: .3 }；AppIconButton 禁用时不降透明度。
      opacity: enabled ? 1 : 0.3,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: label,
        excludeSemantics: true,
        child: AppPressable(
          enabled: enabled,
          onTap: onPressed,
          pressedScale: 0.94,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Align(
              alignment: Alignment.center,
              child: AppIcon(icon, size: 18, color: tokens.inkSecondary),
            ),
          ),
        ),
      ),
    );
  }
}

/// 内页正文：页眉日期 / 印章、标题、元信息、正文（徒步拾光 / 漫游路过）、
/// 那次遇见（hike 的 encounters，当前 composer 不产出但保留条件）、事实行与来源说明。
class _DiaryPageBody extends StatelessWidget {
  const _DiaryPageBody({super.key, required this.entry, required this.tokens});

  final DiaryEntry entry;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color hairlineSoft = diaryHairlineSoft(tokens);

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 20, 20),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      diaryMonthDayWeekdayLabel(l10n, entry.endedAt),
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        height: 1.5,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    diaryStampLabel(l10n, entry),
                    style: AppTextStyles.sans(
                      size: 11.5,
                      height: 1.5,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                entry.title,
                style: AppTextStyles.sans(
                  size: 22,
                  weight: FontWeight.w600,
                  height: 1.4,
                  color: tokens.inkPrimary,
                ),
              ),
              if (diaryMetaLine(entry).isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  diaryMetaLine(entry),
                  style: AppTextStyles.sans(
                    size: 12,
                    height: 1.6,
                    color: tokens.inkSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ..._bodyBlocks(l10n, width),
              if (entry.isFactOnly && entry.coverImage.isNotEmpty) ...<Widget>[
                const SizedBox(height: 14),
                _Photo(
                  assetPath: entry.coverImage,
                  width: _figureWidth(width, 0.84, 268),
                  tokens: tokens,
                  label: entry.routeName,
                ),
              ],
              if (entry.kind == DiaryKind.hike && entry.encounters.isNotEmpty)
                _EncounterExtra(encounters: entry.encounters, tokens: tokens),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: hairlineSoft, width: 1),
                  ),
                ),
                child: Text(
                  diaryFactParts(l10n, entry).join(' · '),
                  style: AppTextStyles.sans(
                    size: 12,
                    height: 1.7,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.journalDiarySourceNote,
                style: AppTextStyles.sans(
                  size: 12,
                  height: 1.65,
                  color: tokens.inkSecondary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _bodyBlocks(AppLocalizations l10n, double width) {
    final TextStyle lineStyle = AppTextStyles.sans(
      size: 15,
      height: 1.8,
      color: tokens.inkPrimary,
    );
    final TextStyle labelStyle = AppTextStyles.sans(
      size: 12,
      weight: FontWeight.w600,
      color: tokens.warning,
    );
    final TextStyle subLabelStyle = AppTextStyles.sans(
      size: 12,
      weight: FontWeight.w600,
      color: tokens.inkSecondary,
    );

    if (entry.kind == DiaryKind.roam) {
      final List<Widget> blocks = <Widget>[];
      final String? opening = entry.opening;
      if (opening != null && opening.trim().isNotEmpty) {
        blocks.add(Text(opening, style: lineStyle));
      }
      if (entry.coverImage.isNotEmpty) {
        blocks.add(const SizedBox(height: 14));
        blocks.add(
          _Photo(
            assetPath: entry.coverImage,
            width: _figureWidth(width, 0.84, 268),
            tokens: tokens,
            label: entry.routeName,
          ),
        );
      }
      for (final DiaryEncounter encounter in entry.encounters) {
        blocks.add(const SizedBox(height: 18));
        blocks.add(
          _EntryLabel(
            primary: l10n.journalDiaryPassBy,
            secondary: encounter.name,
            primaryStyle: labelStyle,
            secondaryStyle: subLabelStyle,
          ),
        );
        blocks.add(const SizedBox(height: 5));
        blocks.add(Text(encounter.line, style: lineStyle));
      }
      final String? closing = entry.closing;
      if (closing != null && closing.trim().isNotEmpty) {
        blocks.add(const SizedBox(height: 18));
        blocks.add(Text(closing, style: lineStyle));
      }
      return blocks;
    }

    // 徒步：每段拾光。
    final List<Widget> blocks = <Widget>[];
    for (int i = 0; i < entry.moments.length; i += 1) {
      final DiaryMoment moment = entry.moments[i];
      if (i > 0) blocks.add(const SizedBox(height: 18));
      blocks.add(
        _EntryLabel(
          primary: moment.timeLabel,
          secondary: moment.placeLabel,
          primaryStyle: labelStyle,
          secondaryStyle: subLabelStyle,
        ),
      );
      if (moment.content.trim().isNotEmpty) {
        blocks.add(const SizedBox(height: 5));
        blocks.add(Text(moment.content, style: lineStyle));
      }
      if (moment.photoUrl.isNotEmpty) {
        blocks.add(const SizedBox(height: 10));
        blocks.add(
          _Photo(
            assetPath: moment.photoUrl,
            width: _figureWidth(width, 0.78, 248),
            tokens: tokens,
            label: moment.placeLabel,
          ),
        );
      }
    }
    return blocks;
  }

  static double _figureWidth(double available, double fraction, double max) {
    final double raw = available * fraction;
    return raw > max ? max : raw;
  }
}

class _EntryLabel extends StatelessWidget {
  const _EntryLabel({
    required this.primary,
    required this.secondary,
    required this.primaryStyle,
    required this.secondaryStyle,
  });

  final String primary;
  final String secondary;
  final TextStyle primaryStyle;
  final TextStyle secondaryStyle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(primary, style: primaryStyle),
        if (secondary.trim().isNotEmpty) Text(secondary, style: secondaryStyle),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({
    required this.assetPath,
    required this.width,
    required this.tokens,
    required this.label,
  });

  final String assetPath;
  final double width;
  final DesignTokens tokens;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: width,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x1F111112),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(
                color: tokens.bgElevated,
                child: InvertedImage(
                  assetPath: assetPath,
                  cacheWidth: (width * 2.5).round(),
                  fallback: ColoredBox(color: tokens.bgElevated),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EncounterExtra extends StatelessWidget {
  const _EncounterExtra({required this.encounters, required this.tokens});

  final List<DiaryEncounter> encounters;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.55),
        border: Border(
          top: BorderSide(color: diaryHairlineSoft(tokens), width: 1),
          bottom: BorderSide(color: diaryHairlineSoft(tokens), width: 1),
          right: BorderSide(color: diaryHairlineSoft(tokens), width: 1),
          left: BorderSide(color: tokens.warning, width: 2),
        ),
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              l10n.journalDiaryEncounterHeading,
              style: AppTextStyles.sans(
                size: 11.5,
                weight: FontWeight.w600,
                color: tokens.inkSecondary,
              ),
            ),
          ),
          for (final DiaryEncounter encounter in encounters)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 2),
              child: Wrap(
                spacing: 6,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    encounter.name,
                    style: AppTextStyles.sans(
                      size: 13,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  if (encounter.line.trim().isNotEmpty)
                    Text(
                      encounter.line,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: tokens.inkSecondary,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
